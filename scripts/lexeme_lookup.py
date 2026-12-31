#!/usr/bin/env python3
"""
Пошук слова в словнику (lexemes) — спільний для всіх генераторів SQL · з 2026-12-31 (після M42).

У словнику можуть бути однакові леми з різною частиною мови: kod — «код» (noun) і kod — «у, біля» (preposition).
Тому «перше слово з такою лемою» брати не можна: у базу мовчки лягло б не те слово.

Слово в даних генератора записуємо так:
  kod              — у словнику одне слово з такою лемою (так майже завжди);
  kod|preposition  — однакових лем кілька або додаємо другу: після «|» — part_of_speech.
Без позначки пакет зупиняється з поясненням, а не вибирає сам — і під час пошуку, і під час додавання слова.

SQL пакета: LOOKUP_SQL — на початку файлу (є в HELPERS_SQL і в HELPERS зразків), далі — lexeme_id(), lexeme_ids(), is_new_word().

  python3 -B scripts/lexeme_lookup.py --selftest
Стереже lib/generator-lookup-guard.test.ts, у базі перевіряє scripts/dev/homonyms_trial.sh.
"""
from __future__ import annotations

import sys
from pathlib import Path

LOOKUP_SQL = """-- Слово за лемою; однакових лем кілька — «лема|частина мови» (scripts/lexeme_lookup.py)
create or replace function pg_temp.lexeme(p_word text) returns uuid language plpgsql as $f$
declare
  v_lemma constant text := split_part(p_word, '|', 1);
  v_pos constant text := nullif(split_part(p_word, '|', 2), '');
  v_ids uuid[]; v_found text;
begin
  select array_agg(id), string_agg(coalesce(part_of_speech, '?') || ' «' || ukrainian_translation || '»', ', ' order by part_of_speech)
    into v_ids, v_found from public.lexemes
   where lower(lemma) = lower(v_lemma) and status = 'PUBLISHED' and (v_pos is null or part_of_speech = v_pos);
  if v_ids is null then raise exception 'Немає опублікованого слова «%»', p_word; end if;
  if cardinality(v_ids) > 1 then
    raise exception 'Слів «%» у словнику кілька: %. Допишіть частину мови: «%|…»', v_lemma, v_found, v_lemma;
  end if;
  return v_ids[1];
end $f$;

-- Чи додавати слово: такого (лема + частина мови) ще немає. Та сама лема з іншою частиною мови — лише з позначкою «лема|частина мови»
create or replace function pg_temp.is_new_word(p_word text, p_pos text) returns boolean language plpgsql as $f$
declare v_lemma constant text := split_part(p_word, '|', 1); v_found text;
begin
  if exists (select 1 from public.lexemes where lower(lemma) = lower(v_lemma) and part_of_speech is not distinct from p_pos) then return false; end if;
  if position('|' in p_word) > 0 then return true; end if;
  select string_agg(coalesce(part_of_speech, '?') || ' «' || ukrainian_translation || '»', ', ') into v_found
    from public.lexemes where lower(lemma) = lower(v_lemma);
  if v_found is not null then
    raise exception 'Слово «%» (%) уже є в словнику як %. Це інше слово — «%|%»; те саме — заберіть з нових', v_lemma, p_pos, v_found, v_lemma, p_pos;
  end if;
  return true;
end $f$;
"""


def _q(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"


def lemma_of(word: str) -> str:
    """Лема без позначки: «kod|preposition» → «kod» (для показу, прикладів і перевірок)."""
    return word.split('|', 1)[0]


def word_key(row: dict) -> str:
    """Як слово записано в уроках і вправах: «kod|preposition» або просто лема."""
    return row.get('key') or row['lemma']


def with_keys(rows: list[dict], normalize=None) -> list[dict]:
    """Нові слова з даних: лему «kod|preposition» ділить на lemma «kod» і key; частина мови має збігатися з part_of_speech."""
    for r in rows:
        if '|' in r['lemma']:
            key, (lemma, pos) = r['lemma'], r['lemma'].split('|', 1)
            if pos != r['part_of_speech']:
                raise SystemExit(f'«{key}»: у позначці {pos}, а частина мови слова — {r["part_of_speech"]}')
            r.update(key=key, lemma=lemma)
            if normalize:
                r['normalized'] = normalize(lemma)
    return rows


def lexeme_id(word: str) -> str:
    """SQL-вираз: id опублікованого слова; немає або однакових кілька — пакет зупиняється."""
    return f'pg_temp.lexeme({_q(word)})'


def lexeme_ids(words) -> str:
    """SQL-підзапит для «id in (…)»: слова списку."""
    return f"select pg_temp.lexeme(w) from unnest(array[{', '.join(_q(w) for w in words)}]::text[]) w"


def is_new_word(row: dict) -> str:
    """SQL-умова для insert … select … where: слова ще немає."""
    return f"pg_temp.is_new_word({_q(word_key(row))}, {_q(row['part_of_speech'])})"


def write_sql(path: Path, text: str) -> bool:
    """Записати SQL пакета. Файл, який уже в main, не перезаписується: запущений SQL не змінюють (лише --force)."""
    from lexeme_checks import merged_in_main
    if merged_in_main(path) and '--force' not in sys.argv:
        print(f'{Path(path).name}: уже в main — не перезаписую (зміни — новим пакетом)')
        return False
    Path(path).write_text(text, encoding='utf-8')
    return True


def _selftest():
    assert (lemma_of('kod'), lemma_of('kod|preposition')) == ('kod', 'kod')
    rows = with_keys([dict(lemma='kod|preposition', normalized='?', part_of_speech='preposition'), dict(lemma='kuća', part_of_speech='noun')], str.lower)
    assert rows[0] == dict(lemma='kod', normalized='kod', part_of_speech='preposition', key='kod|preposition') and 'key' not in rows[1]
    assert [word_key(r) for r in rows] == ['kod|preposition', 'kuća']
    try:
        with_keys([dict(lemma='kod|noun', part_of_speech='preposition')])
    except SystemExit as e:
        assert 'частина мови' in str(e)
    else:
        raise AssertionError('позначка, що не збігається з частиною мови, має зупиняти')
    assert lexeme_id("d'accord") == "pg_temp.lexeme('d''accord')"
    assert is_new_word(rows[0]) == "pg_temp.is_new_word('kod|preposition', 'preposition')"
    assert lexeme_ids([]) == 'select pg_temp.lexeme(w) from unnest(array[]::text[]) w'
    print('selftest OK')


if __name__ == '__main__':
    if '--selftest' not in sys.argv:
        raise SystemExit(__doc__)
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    _selftest()
