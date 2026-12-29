'use client';

import React, { useEffect, useState, useCallback, useRef } from 'react';
import { BookmarkPlus, Check, CircleCheck, CloudOff, Hourglass, Loader2, Search, SlidersHorizontal, X } from 'lucide-react';
import { createClient } from '@/utils/supabase/client';
import { saveDictionaryWord } from '@/app/actions/dictionary';
import { currentUserId, failedForNetwork, isBrowserOffline, queuedQuietly, queueProgress } from '@/lib/offline-client';
import { browserStorage } from '@/lib/offline-copy';
import { collectOfflineWords, searchOfflineWords } from '@/lib/dictionary-offline';
import DictionaryFilters from '@/components/DictionaryFilters';
import PracticeHeader from '@/components/PracticeHeader';
import { countUk, dictionarySearchTerm, posLabelUk } from '@/lib/format';
import { LEVEL_CODES, levelStyle } from '@/lib/levels';
import {
  WORD_CATEGORIES, categoryFilter, emptyCategoryText, labelChips, readLabels, type LexemeLabels, type WordCategory,
} from '@/lib/lexeme-labels';
import { useWide } from '@/components/useWide';
import { MASCOT_SCENES } from '@/lib/mascot';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';
import { readAdultContent } from '@/lib/adult-content';
import { WORD_THEME_SELECT, wordThemes, type WordTheme } from '@/lib/word-theme';
import { wordExamples } from '@/lib/word-save';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import Hr from '@/components/ui/Hr';
import IconButton from '@/components/ui/IconButton';
import ReportButton from '@/components/report/ReportButton';
import { wordLabel } from '@/lib/report-about';
import LevelBadge from '@/components/ui/LevelBadge';
import MascotScene from '@/components/ui/MascotScene';
import Skeleton from '@/components/ui/Skeleton';
import WordLabels from '@/components/ui/WordLabels';
import WordTile from '@/components/ui/WordTile';

const PAGE_SIZE = 30; // Розмір однієї порції слів
type Level = 'ALL' | (typeof LEVEL_CODES)[number];

interface Word {
  id: string;
  lemma: string;
  translation: string;
  pos: string | null;
  level: string | null;
  explanation: string | null;
  examples: string[];
  /** Мітки живої лексики (M24 / M25): регістр, регіон, ознаки */
  labels: LexemeLabels;
  /** Стандартний відповідник (`standard_lexeme_id`), якщо слово розмовне / регіональне */
  standardId: string | null;
}

/** Порція слів: з бази або (без мережі) з телефона; `learningIds` — слова з колоди тренажера («Вчу»). */
type PageResult = { words: Word[]; offline: boolean; learningIds: string[] };

/** Стан кнопки «Додати в повторення» в картці слова: текст — помилка. */
/** `queued` — мережі немає, слово в черзі на телефоні (офлайн без втрат), відправиться саме */
type SaveState = 'idle' | 'saving' | 'saved' | 'queued' | string;

/**
 * Словник (розділ «Практика»): пошук по всьому словнику, фільтри за рівнем і категорією (розмовне, сленг, регіональне…).
 * Біля слова — бейдж рівня, частина мови, «Вчу», позначка категорії; емодзі теми — лише в картці слова. Рівень і категорія —
 * у панелі «Фільтри», обрані видно під пошуком (UI-008, рішення власника 2026-12-23, DESIGN_SYSTEM §3.4).
 * Натиск на слово — картка знизу: переклад, позначка категорії й «стандартно: …», пояснення, приклади й «Додати в повторення».
 * Комп'ютер (UI-009): картка слова — поруч зі списком, а не поверх нього; нічого не вибрано — перше слово списку.
 * Слова `vulgar` (модуль «18+») — лише тим, хто ввімкнув «Показувати контент 18+» у профілі (`profiles.adult_content`, M26).
 * Без мережі (§76, рішення 2026-11-16) — пошук серед слів на телефоні: колода тренажера й відкриті уроки (`lib/dictionary-offline.ts`).
 */
export default function DictionaryPage() {
  const supabase = createClient();

  const [words, setWords] = useState<Word[]>([]);
  const [loading, setLoading] = useState(true);
  const [loadingMore, setLoadingMore] = useState(false);
  const [loadError, setLoadError] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  // Пошук іде в базі по всьому словнику, із затримкою 300 мс
  const [term, setTerm] = useState<string | null>(null);
  const [level, setLevel] = useState<Level>('ALL');
  const [category, setCategory] = useState<WordCategory>('all');
  const requestRef = useRef(0); // відповідь старішого запиту (попередній пошук) не перезаписує новішу
  const [page, setPage] = useState(0);
  const [hasMore, setHasMore] = useState(true);
  // Без мережі: шукаємо серед слів на телефоні (null — звичайний пошук у базі)
  const [offlineMode, setOfflineMode] = useState(false);
  // Доповнення до слів (не критичні: без них — літера замість емодзі й без позначки «Вчу»)
  const [themes, setThemes] = useState<Map<string, WordTheme>>(new Map());
  const [learning, setLearning] = useState<Set<string>>(new Set());
  // Слова, для яких уже відомо, чи людина їх вчить (запит «Вчу» завершився — успішно чи ні).
  // Поки не відомо, у картці не показуємо «Додати в повторення»: інакше кнопка зникає під пальцем, коли приходить «Вчу».
  const [checked, setChecked] = useState<Set<string>>(new Set());
  const [standardLemmas, setStandardLemmas] = useState<Map<string, string>>(new Map()); // id відповідника → лема
  const userIdRef = useRef<string | null | undefined>(undefined);
  // «Показувати контент 18+» з профілю: читаємо раз перед першим запитом; немає входу / колонки / збій — вимкнено
  const adultRef = useRef<Promise<boolean> | null>(null);
  const adultContent = useCallback(() => {
    adultRef.current ??= (async () => {
      try {
        const { data: { user } } = await supabase.auth.getUser();
        return await readAdultContent(supabase, user?.id);
      } catch {
        return false;
      }
    })();
    return adultRef.current;
  }, [supabase]);
  // Картка слова (натиск на слово) і стан кнопки «Додати в повторення»
  const [selected, setSelected] = useState<Word | null>(null);
  const [saveState, setSaveState] = useState<SaveState>('idle');
  const wide = useWide();
  // Поруч зі списком — вибране слово, якщо воно в ньому ще є, інакше перше (після нового пошуку)
  const shown = wide ? (words.find((w) => w.id === selected?.id) ?? words[0] ?? null) : selected;

  /** Тема (емодзі модуля), «Вчу» і стандартні відповідники для нової порції слів. */
  const enrich = useCallback(async (batch: Word[]) => {
    if (batch.length === 0) return;
    const ids = batch.map(w => w.id);
    const standardIds = [...new Set(batch.map(w => w.standardId).filter((id): id is string => !!id))];
    try {
      if (userIdRef.current === undefined) {
        const { data: { user } } = await supabase.auth.getUser();
        userIdRef.current = user?.id ?? null;
      }
      const userId = userIdRef.current;
      const [links, progress, standards] = await Promise.all([
        supabase
          .from('lesson_items')
          .select(WORD_THEME_SELECT)
          .eq('item_type', 'lexeme')
          .eq('lessons.status', 'PUBLISHED')
          .in('item_id', ids),
        userId
          ? supabase.from('user_progress').select('lexeme_id').eq('user_id', userId).in('lexeme_id', ids)
          : Promise.resolve({ data: [], error: null }),
        standardIds.length
          ? supabase.from('lexemes').select('id, lemma').eq('status', 'PUBLISHED').in('id', standardIds)
          : Promise.resolve({ data: [], error: null }),
      ]);
      if (!links.error) {
        const found = wordThemes(links.data);
        setThemes(prev => new Map([...prev, ...found]));
      }
      if (!progress.error && progress.data) {
        const mine = (progress.data as { lexeme_id: string }[]).map(p => p.lexeme_id);
        setLearning(prev => new Set([...prev, ...mine]));
      }
      if (!standards.error && standards.data && standards.data.length > 0) {
        const found = (standards.data as { id: string; lemma: string }[]).map(r => [r.id, r.lemma] as const);
        setStandardLemmas(prev => new Map([...prev, ...found]));
      }
    } catch (err) {
      console.warn('Тема слів / «Вчу» / стандартні відповідники не завантажились:', err);
    }
    // і після збою: кнопку «Додати» показуємо (сервер сам скаже «вже вчите»), а не вічне «Перевіряємо…»
    setChecked(prev => new Set([...prev, ...ids]));
  }, [supabase]);

  /** Початок завантаження: індикатори й номер сторінки. Викликають обробники (зміна пошуку / рівня, «Ще»),
   *  а не ефект — щоб не було синхронного setState в ефекті (react-hooks/set-state-in-effect). */
  const beginLoad = useCallback((pageIndex: number, isReset: boolean) => {
    if (isReset) setLoading(true);
    else setLoadingMore(true);
    setLoadError(false);
    setPage(pageIndex);
  }, []);

  /** Запит однієї порції слів (лише читання з бази, стан не змінює). Помилка бази — виняток. */
  const queryOnline = useCallback(async (pageIndex: number, search: string | null, lvl: Level, cat: WordCategory): Promise<Word[]> => {
    const from = pageIndex * PAGE_SIZE;
    const to = from + PAGE_SIZE - 1;
    const adult = await adultContent();
    let request = supabase
      .from('lexemes')
      .select('id, lemma, ukrainian_translation, part_of_speech, cefr, ukrainian_explanation, examples, register, regionality, usage_tags, standard_lexeme_id')
      .eq('status', 'PUBLISHED')
      .not('lemma', 'like', '%:%'); // без реплік діалогів («Konobar: …»)
    if (!adult) request = request.neq('register', 'vulgar'); // контент 18+ — лише з перемикачем у профілі
    if (search) {
      // лема, лема без діакритики (macka → mačka) або переклад
      request = request.or(`lemma.ilike.%${search}%,normalized.ilike.%${search}%,ukrainian_translation.ilike.%${search}%`);
    }
    if (lvl !== 'ALL') request = request.eq('cefr', lvl);
    const filter = categoryFilter(cat);
    if (filter) {
      if (filter.method === 'or') request = request.or(filter.value);
      else if (filter.method === 'eq') request = request.eq(filter.column, filter.value);
      else if (filter.method === 'neq') request = request.neq(filter.column, filter.value);
      else if (filter.method === 'overlaps') request = request.overlaps(filter.column, filter.value);
      else request = request.contains(filter.column, filter.value);
    }
    const { data, error } = await request
      .order('cefr', { ascending: true, nullsFirst: false }) // спершу A0, потім A1…
      .order('frequency_rank', { ascending: true, nullsFirst: false })
      .order('lemma', { ascending: true })
      .range(from, to); // Пагінація на рівні БД
    if (error) throw error;
    return (data ?? []).map((lex) => ({
      id: lex.id,
      lemma: lex.lemma,
      translation: lex.ukrainian_translation,
      pos: posLabelUk(lex.part_of_speech),
      level: lex.cefr,
      explanation: lex.ukrainian_explanation ?? null,
      examples: wordExamples(lex.examples),
      labels: readLabels(lex),
      standardId: typeof lex.standard_lexeme_id === 'string' ? lex.standard_lexeme_id : null,
    }));
  }, [supabase, adultContent]);

  /** Без мережі: слова з телефона (колода тренажера, відкриті уроки) за тими самими умовами пошуку. */
  const queryOffline = useCallback(async (search: string | null, lvl: Level, cat: WordCategory): Promise<PageResult> => {
    const adult = await adultContent();
    const found = searchOfflineWords(collectOfflineWords(browserStorage(), currentUserId()), { term: search, level: lvl, category: cat, adultContent: adult });
    return {
      offline: true,
      learningIds: found.filter((w) => w.learning).map((w) => w.id),
      words: found.map((w) => ({
        id: w.id, lemma: w.lemma, translation: w.translation, pos: null, level: w.level, explanation: null,
        examples: w.example ? [w.example] : [], labels: w.labels, standardId: null,
      })),
    };
  }, [adultContent]);

  /** Порція слів: з бази, а без мережі — з телефона. Помилка бази (не мережі) — виняток. */
  const queryWords = useCallback(async (pageIndex: number, search: string | null, lvl: Level, cat: WordCategory): Promise<PageResult> => {
    if (isBrowserOffline()) return queryOffline(search, lvl, cat);
    try {
      return { offline: false, learningIds: [], words: await queryOnline(pageIndex, search, lvl, cat) };
    } catch (error) {
      // помилка Supabase — звичайний об'єкт, тож дивимось і на текст
      if (failedForNetwork(error) || failedForNetwork((error as { message?: unknown } | null)?.message)) return queryOffline(search, lvl, cat);
      throw error;
    }
  }, [queryOffline, queryOnline]);

  /** Відповідь бази → стан. Відповідь старішого запиту (попередній пошук) ігноруємо. */
  const applyPage = useCallback((requestId: number, isReset: boolean, result: PageResult | { error: unknown }) => {
    if (requestId !== requestRef.current) return;
    if ('error' in result) {
      console.error('Помилка завантаження словника:', result.error);
      if (isReset) setWords([]); // старі результати іншого пошуку не показуємо
      setLoadError(true);
    } else if (result.offline) {
      // без мережі — усі знайдені слова одразу, без «Ще»; доповнень з бази немає (кнопка «Додати» — одразу)
      setOfflineMode(true);
      setHasMore(false);
      setWords(result.words);
      setLearning(prev => new Set([...prev, ...result.learningIds]));
      setChecked(prev => new Set([...prev, ...result.words.map(w => w.id)]));
    } else {
      const mapped = result.words;
      setOfflineMode(false);
      setHasMore(mapped.length === PAGE_SIZE); // менше за порцію — кінець словника чи результатів
      setWords(prev => (isReset ? mapped : [...prev, ...mapped]));
      void enrich(mapped);
    }
    setLoading(false);
    setLoadingMore(false);
  }, [enrich]);

  /** Порція слів для обробників («Ще», «Спробувати ще раз»): індикатор → запит → стан у колбеці. */
  const loadPage = (pageIndex: number, isReset: boolean) => {
    beginLoad(pageIndex, isReset);
    const requestId = ++requestRef.current;
    queryWords(pageIndex, term, level, category).then(
      (found) => applyPage(requestId, isReset, found),
      (error: unknown) => applyPage(requestId, isReset, { error }),
    );
  };

  // Мережа повернулась — знову шукаємо в усьому словнику (не перезавантажуючи сторінку)
  const [netTick, setNetTick] = useState(0);
  useEffect(() => {
    const onOnline = () => {
      beginLoad(0, true);
      setNetTick((t) => t + 1);
    };
    window.addEventListener('online', onOnline);
    return () => window.removeEventListener('online', onOnline);
  }, [beginLoad]);

  // Затримка: шукаємо, коли користувач перестав друкувати
  useEffect(() => {
    const timer = setTimeout(() => {
      const next = dictionarySearchTerm(searchQuery);
      if (next === term) return;
      beginLoad(0, true);
      setTerm(next);
    }, 300);
    return () => clearTimeout(timer);
  }, [searchQuery, term, beginLoad]);

  // Новий пошук або рівень → перша порція. Індикатор уже ввімкнено в обробнику (на старті loading = true),
  // стан змінюємо лише в колбеці відповіді — як радить React для синхронізації із зовнішньою системою.
  useEffect(() => {
    const requestId = ++requestRef.current;
    queryWords(0, term, level, category).then(
      (found) => applyPage(requestId, true, found),
      (error: unknown) => applyPage(requestId, true, { error }),
    );
  }, [queryWords, applyPage, term, level, category, netTick]);

  const selectLevel = (lvl: Level) => {
    if (lvl === level) return;
    beginLoad(0, true);
    setLevel(lvl);
  };

  const selectCategory = (cat: WordCategory) => {
    if (cat === category) return;
    beginLoad(0, true);
    setCategory(cat);
  };

  const filterCount = Number(level !== 'ALL') + Number(category !== 'all');
  const [filtersOpen, setFiltersOpen] = useState(false);
  // Рівні для панелі: де слів хоча б на одну порцію (B2 поки майже порожній). null — ще не знаємо
  const [filterLevels, setFilterLevels] = useState<readonly string[] | null>(null);
  const openFilters = () => {
    setFiltersOpen(true);
    if (filterLevels !== null) return;
    void Promise.all(
      LEVEL_CODES.map((l) => supabase.from('lexemes').select('id', { count: 'exact', head: true }).eq('status', 'PUBLISHED').eq('cefr', l)),
    ).then(
      // без мережі чи після збою — усі рівні
      (found) => setFilterLevels(found.some((r) => r.error) ? LEVEL_CODES : LEVEL_CODES.filter((_, i) => (found[i].count ?? 0) >= PAGE_SIZE)),
      () => setFilterLevels(LEVEL_CODES),
    );
  };
  const applyFilters = (nextLevel: string, nextCategory: WordCategory) => {
    setFiltersOpen(false);
    selectLevel(nextLevel as Level);
    selectCategory(nextCategory);
  };

  const loadMore = () => {
    if (loadingMore || !hasMore) return;
    loadPage(page + 1, false);
  };

  const openWord = (word: Word) => {
    setSelected(word);
    setSaveState('idle');
  };

  const closeWord = () => setSelected(null);

  // Escape закриває картку слова (на комп'ютері вона завжди поруч — закривати нічого)
  useEffect(() => {
    if (!selected || wide) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setSelected(null);
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [selected, wide]);

  const saveWord = async (word: Word) => {
    setSelected(word); // показане поруч перше слово теж стає вибраним: стан кнопки — його
    setSaveState('saving');
    // Без мережі чи коли сервер дав збій (офлайн без втрат) — у чергу на телефоні; відправиться саме
    const at = new Date();
    const queue = () => queueProgress('word_saved', { source: 'dictionary', lexeme_id: word.id, category }, at);
    if (isBrowserOffline() && queue()) {
      setSaveState('queued');
      return;
    }
    try {
      const res = await saveDictionaryWord(word.id, category);
      if (res.ok || (res.retry && queue())) {
        setSaveState('saved');
        setLearning(prev => new Set(prev).add(word.id));
      } else {
        setSaveState(res.error);
      }
    } catch (error) {
      if (queue()) setSaveState(queuedQuietly(error) ? 'saved' : 'queued');
      else setSaveState('Не вдалося додати слово. Перевірте інтернет.');
    }
  };

  const retry = () => {
    if (words.length > 0) loadPage(page, false);
    else loadPage(0, true);
  };

  const card = shown && (
    <WordCard
      word={shown}
      theme={themes.get(shown.id)}
      standardLemma={shown.standardId ? standardLemmas.get(shown.standardId) ?? null : null}
      isLearning={learning.has(shown.id)}
      learningKnown={checked.has(shown.id)}
      saveState={shown.id === selected?.id ? saveState : 'idle'}
      onSave={() => void saveWord(shown)}
      onClose={wide ? undefined : closeWord}
    />
  );

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <PracticeHeader className="pb-0" />

      {/* Пошук і фільтри — лишаються вгорі під час гортання */}
      <div className="sticky top-0 z-20 border-b border-line bg-canvas px-5 pt-4 pb-3 wide:px-0">
        <div className={cn('mx-auto flex max-w-2xl gap-2 lg:px-5', WIDE_CONTAINER, 'wide:pr-96 xl:pr-[27.5rem]')}>
          <div className="relative min-w-0 flex-1">
            <label htmlFor="dictionary-search" className="sr-only">
              Пошук слова
            </label>
            <Search className="pointer-events-none absolute top-1/2 left-3.5 size-5 -translate-y-1/2 text-ink-subtle" aria-hidden="true" />
            <input
              id="dictionary-search"
              type="search"
              placeholder="Знайти слово…"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              autoComplete="off"
              className={cn(
                'min-h-12 w-full rounded-control border border-field bg-surface pl-11 text-body placeholder:text-ink-subtle focus:border-primary [&::-webkit-search-cancel-button]:hidden',
                searchQuery ? 'pr-12' : 'pr-2',
              )}
            />
            {searchQuery && (
              <IconButton label="Очистити пошук" onClick={() => setSearchQuery('')} className="absolute top-1/2 right-1 -translate-y-1/2">
                <X className="size-5" aria-hidden="true" />
              </IconButton>
            )}
          </div>
          <button
            type="button"
            aria-haspopup="dialog"
            aria-expanded={filtersOpen}
            onClick={openFilters}
            className={cn(
              'flex min-h-12 shrink-0 items-center gap-2 rounded-control border px-3 text-label transition-colors duration-150 sm:px-4',
              filterCount > 0 ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line bg-surface text-ink hover:bg-surface-muted',
            )}
          >
            <SlidersHorizontal className="size-5" aria-hidden="true" />
            Фільтри{filterCount > 0 && ` · ${filterCount}`}
          </button>
        </div>
      </div>

      <main className={cn('mx-auto max-w-2xl px-5 pt-4 wide:grid wide:grid-cols-[minmax(0,1fr)_21.25rem] wide:items-start wide:gap-5 xl:grid-cols-[minmax(0,1fr)_23.75rem]', WIDE_CONTAINER)}>
        <div className="min-w-0">
          {/* Обрані фільтри — видно без панелі, прибираються дотиком */}
          {filterCount > 0 && (
            <div role="group" aria-label="Обрані фільтри" className="mb-4 flex flex-wrap gap-2">
              {level !== 'ALL' && (
                <ActiveFilter className={cn(levelStyle(level).soft, levelStyle(level).ink)} onRemove={() => selectLevel('ALL')}>
                  {level}
                </ActiveFilter>
              )}
              {category !== 'all' && (
                <ActiveFilter className="bg-primary-soft text-primary-ink" onRemove={() => selectCategory('all')}>
                  {categoryName(category)}
                </ActiveFilter>
              )}
            </div>
          )}

          <div className="mb-3 flex items-baseline justify-between gap-3">
            <h2 className="font-heading text-h3">
              {term ? 'Результати пошуку' : level === 'ALL' ? 'Усі слова' : category === 'all' ? `${level} · ${levelStyle(level).name}` : level}
              {category !== 'all' && <span className="text-ink-muted"> · {categoryName(category)}</span>}
            </h2>
            {/* Лише коли завантажено все: розмір порції («30») нічого не каже про словник */}
            {!loading && !hasMore && words.length > 0 && (
              <p className="shrink-0 text-caption text-ink-subtle">{countUk(words.length, ['слово', 'слова', 'слів'])}</p>
            )}
          </div>

          {offlineMode && !loading && (
            <p role="status" data-testid="dictionary-offline" className="mb-3 flex items-start gap-2 rounded-card border border-line bg-surface-muted px-4 py-3 text-label font-normal text-ink-muted">
              <CloudOff className="mt-0.5 size-4 shrink-0" aria-hidden="true" />
              Без інтернету шукаємо серед слів на телефоні — з тренажера й уроків, які ви відкривали. Увесь словник — з інтернетом.
            </p>
          )}

          {loading ? (
            <div className="grid gap-3 sm:grid-cols-2 wide:grid-cols-1 wide:gap-2" aria-busy="true" aria-label="Завантаження словника">
              {Array.from({ length: 6 }, (_, i) => (
                <Skeleton key={i} className="h-20" />
              ))}
            </div>
          ) : loadError && words.length === 0 ? (
            <ErrorState onRetry={retry} />
          ) : words.length > 0 ? (
            <>
              <ul className="grid gap-3 sm:grid-cols-2 wide:grid-cols-1 wide:gap-2">
                {words.map((word) => (
                  <WordRow key={word.id} word={word} isLearning={learning.has(word.id)} isCurrent={wide && word.id === shown?.id} onOpen={openWord} />
                ))}
              </ul>

              {loadError && (
                <p role="alert" className="mt-4 rounded-card border border-danger-line bg-danger-soft px-4 py-3 text-label font-normal text-danger-ink">
                  Не вдалося завантажити ще слова. Перевірте інтернет і натисніть «Показати ще».
                </p>
              )}

              {hasMore ? (
                <Button variant="secondary" block className="mt-4" onClick={loadError ? retry : loadMore} loading={loadingMore}>
                  {loadingMore ? 'Завантаження…' : `Показати ще ${PAGE_SIZE} слів`}
                </Button>
              ) : (
                <p className="mt-6 text-center text-label font-normal text-ink-muted">
                  {offlineMode
                    ? 'Це всі слова на телефоні за вашим пошуком.'
                    : term
                    ? 'Це всі слова за вашим пошуком.'
                    : category !== 'all'
                      ? `Це всі слова категорії «${categoryName(category)}» 🎉`
                      : level === 'ALL' ? 'Ви переглянули весь словник 🎉' : `Це всі слова рівня ${level} 🎉`}
                </p>
              )}
            </>
          ) : (
            <EmptyState
              icon={<Search className="size-6" aria-hidden="true" />}
              // Сцена — лише коли шукали слово: у порожній категорії репліка «Такого слова немає» була б не про те. Без мережі 🔊 мовчить
              art={term ? <MascotScene compact scene="no-word" audio={offlineMode ? undefined : <AudioButton text={MASCOT_SCENES['no-word'].hr} />} /> : undefined}
              className={term ? 'pt-2' : undefined}
              title="Слів не знайдено"
              text={
                offlineMode
                  ? 'Без інтернету шукаємо лише серед слів на телефоні (тренажер і уроки, які ви відкривали). Увесь словник — з інтернетом.'
                  : category !== 'all'
                  ? emptyCategoryText(category)
                  : level !== 'ALL'
                    ? `На рівні ${level} такого слова немає. Спробуйте «Усі» рівні.`
                    : 'Спробуйте інше написання — можна без хорватських літер (macka → mačka) або українською.'
              }
              action={
                category !== 'all' ? (
                  <Button variant="secondary" onClick={() => selectCategory('all')}>
                    Показати всі категорії
                  </Button>
                ) : level !== 'ALL' ? (
                  <Button variant="secondary" onClick={() => selectLevel('ALL')}>
                    Шукати на всіх рівнях
                  </Button>
                ) : undefined
              }
            />
          )}
        </div>
        {card && wide && !loading && (
          <section aria-labelledby={WORD_TITLE_ID} className="rounded-hero border border-line bg-surface p-6 shadow-sm wide:sticky wide:top-24 wide:max-h-[calc(100dvh-7.5rem)] wide:overflow-y-auto">
            {card}
          </section>
        )}
      </main>

      {filtersOpen && (
        <DictionaryFilters level={level} category={category} levels={filterLevels} onApply={applyFilters} onClose={() => setFiltersOpen(false)} />
      )}

      {card && !wide && <WordSheet onClose={closeWord}>{card}</WordSheet>}
    </div>
  );
}

function categoryName(category: WordCategory): string {
  return WORD_CATEGORIES.find((c) => c.id === category)?.label ?? '';
}

function WordRow({
  word,
  isLearning,
  isCurrent,
  onOpen,
}: {
  word: Word;
  isLearning: boolean;
  /** Комп'ютер: картка цього слова — поруч */
  isCurrent: boolean;
  onOpen: (word: Word) => void;
}) {
  // aria-label кнопки замінює її вміст для читача з екрана — тож категорію називаємо в ньому
  const labelsText = labelChips(word.labels).map((c) => c.text).join(', ');
  return (
    <li
      className={cn(
        'flex items-center gap-1 rounded-card border shadow-sm transition-colors duration-150 hover:border-primary',
        isCurrent ? 'border-primary bg-primary-soft' : 'border-line bg-surface',
      )}
    >
      <button
        type="button"
        onClick={() => onOpen(word)}
        aria-current={isCurrent || undefined}
        aria-label={`${word.lemma} — ${word.translation}${labelsText ? `, ${labelsText}` : ''}${isLearning ? ', вчу' : ''}. Відкрити картку слова`}
        className="flex min-w-0 flex-1 items-center gap-3 rounded-card py-3 pl-4 text-left"
      >
        <span className="block min-w-0 flex-1">
          <span className="flex flex-wrap items-baseline gap-x-2">
            <Hr className="font-heading text-h3 break-words text-ink">{word.lemma}</Hr>
            <span className="min-w-0 text-body break-words text-ink-muted">{word.translation}</span>
          </span>
          <span className="mt-1 flex flex-wrap items-center gap-x-2 gap-y-1">
            {word.level && <LevelBadge level={word.level} />}
            {word.pos && <span className="text-caption text-ink-subtle">{word.pos}</span>}
            {isLearning && <LearningBadge />}
          </span>
          <WordLabels labels={word.labels} className="mt-1.5" />
        </span>
      </button>
      <AudioButton text={word.lemma} label={`Прослухати: ${word.lemma}`} className="mr-3" />
    </li>
  );
}

/** Обраний фільтр під пошуком: дотик прибирає його. */
function ActiveFilter({ className, onRemove, children }: { className: string; onRemove: () => void; children: string }) {
  return (
    <button
      type="button"
      aria-label={`Прибрати фільтр: ${children}`}
      onClick={onRemove}
      className={cn('flex min-h-11 items-center gap-1.5 rounded-full pr-3 pl-4 text-label', className)}
    >
      {children}
      <X className="size-4" aria-hidden="true" />
    </button>
  );
}

function LearningBadge() {
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-success-soft px-2 py-0.5 text-caption font-semibold text-success-ink">
      <Check className="size-3.5" strokeWidth={3} aria-hidden="true" />
      Вчу
    </span>
  );
}

const WORD_TITLE_ID = 'word-sheet-title';

/** Телефон і планшет: картка слова знизу, поверх списку. */
function WordSheet({ onClose, children }: { onClose: () => void; children: React.ReactNode }) {
  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center">
      <button type="button" aria-label="Закрити картку слова" onClick={onClose} className="absolute inset-0 cursor-default bg-ink/40" />
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby={WORD_TITLE_ID}
        className="relative max-h-[85dvh] w-full max-w-2xl overflow-y-auto rounded-t-hero border border-line bg-surface p-5 pb-[calc(1.25rem+env(safe-area-inset-bottom))] shadow-md animate-fade-in-up"
      >
        {children}
      </div>
    </div>
  );
}

/** Вміст картки слова: переклад, пояснення, приклади, «Додати в повторення». */
function WordCard({
  word,
  theme,
  standardLemma,
  isLearning,
  learningKnown,
  saveState,
  onSave,
  onClose,
}: {
  word: Word;
  theme?: WordTheme;
  standardLemma: string | null;
  isLearning: boolean;
  /** false — ще не відомо, чи слово вже в повтореннях (запит «Вчу» не завершився) */
  learningKnown: boolean;
  saveState: SaveState;
  onSave: () => void;
  /** Немає — картка поруч зі списком, закривати нічого */
  onClose?: () => void;
}) {
  const error = saveState !== 'idle' && saveState !== 'saving' && saveState !== 'saved' && saveState !== 'queued' ? saveState : null;
  return (
    <>
      <div className="flex items-start gap-3">
        <WordTile lemma={word.lemma} level={word.level} theme={theme} />
        <div className="min-w-0 flex-1">
          <Hr as="h2" id={WORD_TITLE_ID} className="font-heading text-word break-words">
            {word.lemma}
          </Hr>
          <div className="mt-0.5 flex flex-wrap items-center gap-x-2 gap-y-1">
            {word.level && <LevelBadge level={word.level} />}
            {word.pos && <span className="text-caption text-ink-muted">{word.pos}</span>}
            {isLearning && <LearningBadge />}
          </div>
        </div>
        <AudioButton text={word.lemma} label={`Прослухати: ${word.lemma}`} />
        {onClose && (
          <IconButton label="Закрити картку слова" onClick={onClose}>
            <X className="size-5" aria-hidden="true" />
          </IconButton>
        )}
      </div>

      <WordLabels labels={word.labels} standardLemma={standardLemma} className="mt-3" />
      <p className="mt-3 text-body-lg break-words">{word.translation}</p>
      {word.explanation && <p className="mt-1 text-label font-normal break-words text-ink-muted">{word.explanation}</p>}

      {word.examples.length > 0 && (
        <ul className="mt-3 flex flex-col gap-1.5" aria-label="Приклади">
          {word.examples.map((ex) => (
            <li key={ex} className="flex items-center gap-2 rounded-control bg-surface-muted py-1 pr-1 pl-3">
              <Hr className="min-w-0 flex-1 text-body">{ex}</Hr>
              <AudioButton text={ex} label={`Прослухати приклад: ${ex}`} />
            </li>
          ))}
        </ul>
      )}

      <div className="mt-4">
        {saveState === 'saved' ? (
          <p className="flex items-center gap-2 text-label text-success-ink" role="status">
            <CircleCheck className="size-5" aria-hidden="true" />
            Додано в повторення — слово з’явиться в «Тренажері» сьогодні
          </p>
        ) : saveState === 'queued' ? (
          <p className="flex items-center gap-2 text-label text-warning-ink" role="status">
            <Hourglass className="size-5" aria-hidden="true" />
            Слово додамо в повторення, щойно з’явиться інтернет
          </p>
        ) : isLearning ? (
          <p className="flex items-center gap-2 text-label text-success-ink" role="status">
            <CircleCheck className="size-5" aria-hidden="true" />
            Ви вже вчите це слово — воно в «Тренажері»
          </p>
        ) : !learningKnown ? (
          <p className="flex min-h-12 items-center justify-center gap-2 text-label font-normal text-ink-muted">
            <Loader2 className="size-5 animate-spin" aria-hidden="true" />
            Перевіряємо, чи ви вже вчите це слово…
          </p>
        ) : (
          <>
            <Button block onClick={onSave} loading={saveState === 'saving'}>
              <BookmarkPlus className="size-5" aria-hidden="true" />
              Додати в повторення
            </Button>
            {error && (
              <p className="mt-2 text-label text-danger-ink" role="alert">
                {error}
              </p>
            )}
          </>
        )}
      </div>
      <ReportButton
        key={word.id}
        about={{ target: 'word', id: word.id, context: { shown: wordLabel(word.lemma, word.translation) } }}
        text="Повідомити про помилку"
        className="mt-2 -ml-3 text-ink-muted"
      />
    </>
  );
}
