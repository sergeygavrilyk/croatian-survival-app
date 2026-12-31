import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

// У словнику можуть бути однакові леми з різною частиною мови (kod — «код» і kod — «у, біля»). Генератор, який шукає слово лише
// за написанням, мовчки взяв би не те. Пошук і додавання слова — тільки через scripts/lexeme_lookup.py.
const SCRIPTS = join(import.meta.dirname, '..', 'scripts');
const LEMMA = String.raw`lower\((?:\w+\.)?lemma\)`;
const RULES: [string, RegExp][] = [
  ['перше слово з такою лемою (limit 1)', new RegExp(String.raw`public\.lexemes\b.*${LEMMA}.*\blimit 1\b`)],
  ['одне слово за лемою (select … into)', new RegExp(String.raw`\binto (?:strict )?[\w, ]+ from public\.lexemes where ${LEMMA} = (?!.*part_of_speech)`)],
  ['зміна всіх слів з такою лемою', new RegExp(String.raw`for \w+ in select .*public\.lexemes where ${LEMMA} (?:in|=)(?!.*(?:ukrainian_translation|source) = )`)],
  ['нове слово не додається через іншу частину мови', /lower\(x\.lemma\) = lower\(t\.lemma\)/],
];

// Разові пакети, чий SQL давно запущено: удруге їх не генерують. Перелік лише коротшає.
const DONE = [
  'gen_core_words_grammar_20261104.py',
  'gen_curriculum_a0.py',
  'gen_lexeme_labels_20261113.py',
  'gen_lexeme_register_20261112.py',
  'gen_lexeme_standard_links_20261113.py',
  'gen_vocab_a2_fix_20261112.py',
  'gen_vocab_cleanup_20261104.py',
];

function broken(source: string): string[] {
  return source.split('\n').flatMap((line) => RULES.filter(([, re]) => re.test(line)).map(([name]) => name));
}

const files = readdirSync(SCRIPTS).filter((f) => f.endsWith('.py'));
const read = (f: string) => readFileSync(join(SCRIPTS, f), 'utf8');

test('запобіжник впізнає пошук слова лише за написанням', () => {
  for (const bad of [
    "select id into v_id from public.lexemes where lower(lemma) = lower(p_lemma) and status = 'PUBLISHED' order by created_at limit 1;",
    "(select x.id from public.lexemes x where lower(x.lemma) = lower('kod') order by x.created_at limit 1)",
    "select id into strict v_word from public.lexemes where lower(lemma) = 'kod' and status = 'PUBLISHED';",
    "for r in select * from public.lexemes where lower(lemma) in ({lemmas}) and status = 'PUBLISHED' loop",
    ' where not exists (select 1 from public.lexemes x where lower(x.lemma) = lower(t.lemma))',
  ]) {
    assert.notDeepEqual(broken(bad), [], bad);
  }
  for (const good of [
    'v_id := pg_temp.lexeme(p_lemma);',
    ' where pg_temp.is_new_word(t.key, t.pos)',
    "select id into v_id from public.lexemes where lower(lemma) = 'kod' and part_of_speech = 'noun';",
    'select id into v_gid from public.grammar_topics where title_ua = {q(title)} order by created_at limit 1;',
  ]) {
    assert.deepEqual(broken(good), [], good);
  }
});

test('генератори шукають і додають слова лише через lexeme_lookup.py', () => {
  assert.ok(files.includes('lexeme_lookup.py') && files.includes('gen_vocab_a1_to20.py'), 'запобіжник читає scripts/');
  const found = files.filter((f) => !DONE.includes(f)).flatMap((f) => broken(read(f)).map((name) => `${f}: ${name}`));
  assert.deepEqual(found, [], 'слово — через lexeme_id() / lexeme_ids() / is_new_word() з scripts/lexeme_lookup.py');
});

test('у переліку разових пакетів немає зайвих', () => {
  assert.deepEqual(DONE.filter((f) => !files.includes(f) || broken(read(f)).length === 0), []);
});
