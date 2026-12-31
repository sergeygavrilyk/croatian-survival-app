#!/usr/bin/env python3
"""
Форми слів і дублі в словнику · 2026-12-22.

  python3 -B scripts/gen_lexeme_forms_cleanup_20261222.py [--check]
    →  supabase/data_fixes/20261222_lexeme_forms_cleanup.sql
    →  scripts/dev/seed/seed_lexeme_forms_cleanup_20261222.sql  (стан робочої бази до виправлення — лише для локальної / CI бази)

1. DEPRECATED (приховати, не видаляти) — 23 рядки: форми слів, які вже є в словнику (restoranu → restoran), і дублі.
2. Виправити лему (id той самий, стара версія — у content_versions) — 7.
3. sam — новий переклад.
SQL уже в main — не перезаписується (лише перевірка).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from full_lessons import q, qj  # noqa: E402
from lexeme_checks import DEFAULT_LABELS, check_generated, merged_in_main, normalize  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'supabase' / 'data_fixes' / '20261222_lexeme_forms_cleanup.sql'
SEED = ROOT / 'scripts' / 'dev' / 'seed' / 'seed_lexeme_forms_cleanup_20261222.sql'
TAG = 'lexeme_forms_cleanup 2026-12-22'

# (id, лема, правильне слово, частина мови, рівень, переклад, forms, приклад) — стан робочої бази 2026-12-22
DEPRECATE = [
    ('5b539118-07e8-4366-a0ec-72960fed3e93', 'restoranu', 'restoran', 'noun', 'B1', 'ресторан', {'gender': 'm'}, None),
    ('be08a26d-4121-4f8a-9118-299a53ee2e77', 'stvari', 'stvar', 'noun', 'B1', 'речі', {'gender': 'f_pl'}, 'Spakiraj svoje stvari.'),
    ('3b7f5e2a-a10e-4891-b4ce-7eefd94a622b', 'novom', 'nov', 'adjective', 'B1', 'новий', {}, None),
    ('0f3ea456-7d3a-422e-9fd0-1607b3aac167', 'prometna', 'prometan', 'adjective', 'B1', 'трафік', {}, None),
    ('64578fd2-55c7-4da0-a0bc-6ab96fb41f3b', 'onom', 'onaj', 'pronoun', 'B1', 'той', {}, None),
    ('a45f9092-d4e8-4a43-9d1f-4fc05747ad80', 'ga', 'on', 'pronoun', 'B1', 'його', {}, 'Vidiš li ga?'),
    ('92efb512-020c-4bb3-aac7-c3056e1889af', 'hoćemo', 'htjeti', 'verb', 'B1', 'ми будемо', {'aspect': 'ipfv'}, 'Hoćemo li na kavu?'),
    ('33dcb354-a4f5-4fd3-95af-63c6ccf34c9b', 'je', 'biti', 'verb', 'B1', 'є', {'aspect': 'ipfv'}, 'Gdje je pošta?'),
    ('ea924157-e547-4630-ada5-8741875858ef', 'jesi', 'biti', 'verb', 'B1', 'ти є', {'aspect': 'ipfv'}, 'Jesi li gladan?'),
    ('4ced4374-3395-48e4-ac10-66686514d822', 'moram', 'morati', 'verb', 'B1', 'я повинен', {'aspect': 'ipfv'}, 'Moram ići, kasnim.'),
    ('6384231e-8e8c-426a-a660-aff78ba945d2', 'trebam', 'trebati', 'verb', 'B1', 'мені потрібно', {'aspect': 'ipfv'}, 'Trebam tvoju pomoć.'),
    ('8563e795-db26-47b1-b7a4-321b5ef7e2be', 'vidimo', 'vidjeti', 'verb', 'B1', 'ми бачимо', {'aspect': 'biasp'}, 'Vidimo se sutra!'),
    ('a643e120-8296-4044-9386-d36a00f6afa3', 'vidio', 'vidjeti', 'verb', 'B1', 'бачив (минулий час від vidjeti)', {'aspect': 'biasp'}, 'Jesi li vidio moje ključeve?'),
    ('e893e434-c240-40e5-a0d8-1c93ab109291', 'volim', 'voljeti', 'verb', 'B1', 'я люблю', {'aspect': 'ipfv'}, 'Volim te.'),
    ('0ef33549-561b-4b7b-a62a-d379b2d52684', 'želim', 'željeti', 'verb', 'B1', 'я хочу', {'aspect': 'ipfv'}, 'Želim kavu, molim.'),
    ('ecba931d-b5b9-44c0-b418-eefd9d100091', 'želiš', 'željeti', 'verb', 'B1', 'ти хочеш', {'aspect': 'ipfv'}, 'Što želiš za večeru?'),
    ('1eb2af15-31cd-4a9b-8894-cdd25f8577cf', 'znam', 'znati', 'verb', 'B1', 'я знаю', {'aspect': 'ipfv'}, 'Ne znam, pitaj Dašu.'),
    ('ff18c363-ef2f-4623-b7f2-6f979350ea34', 'znaš', 'znati', 'verb', 'B1', 'ти знаєш', {'aspect': 'ipfv'}, 'Znaš li gdje je pošta?'),
    ('7d6b0779-d985-4e4b-a525-735c18ea9131', 'glatak', 'gladak', 'adjective', 'B1', 'гладкий', {'degree': 'positive'}, 'Kamen je gladak od mora.'),
    ('97a6b4aa-897a-4d56-bed3-380497602600', 'suvremeni', 'suvremen', 'adjective', 'B1', 'сучасний', {}, 'Zanima me suvremeni ples.'),
    ('05442b02-edef-4076-884c-807cd6373320', 'prava', 'pravo', 'noun', 'B1', 'права', {'gender': 'n_pl'}, 'Svi imamo jednaka prava.'),
    ('4975e5f4-f960-4a11-a294-1b927d49203a', 'budilika', 'budilica', 'noun', 'A1', 'будильник', {'gender': 'f'}, 'Glasna budilika zvoni ujutro.'),
    ('e49b0db4-9c5a-4f79-9db7-8b79b95d09f9', 'glasanje', 'glasovanje', 'noun', 'B1', 'голосування', {'gender': 'n'}, 'Glasanje traje do sedam navečer.'),
]
# (рядок «як є» — id, лема, частина мови, рівень, переклад, forms, приклад) → нове
FIX = [
    (('128bcf70-135e-49f3-9bd2-86c33eeb5edc', 'neke', 'pronoun', 'B1', 'деякі', {}, 'Neke trgovine rade nedjeljom.'),
     dict(lemma='neki', pos='pronoun', vt='core', ua='якийсь; деякий', forms={'f': 'neka', 'n': 'neko'},
          expl='Змінюється за родом і числом: neki čovjek, neka žena, neko mjesto; neke trgovine — «деякі магазини».',
          ex=['Zvao te neki čovjek.', 'Neke trgovine rade nedjeljom.'])),
    (('75205b4f-4835-4ea0-b033-77f803770813', 'daleki', 'adjective', 'A2', 'далекий', {}, 'To je bilo u dalekoj prošlosti.'),
     dict(lemma='dalek', pos='adjective', vt='core', ua='далекий', forms={'f': 'daleka', 'n': 'daleko'}, expl=None,
          ex=['To je bilo u dalekoj prošlosti.'])),
    (('7acad162-56e0-4a02-8d5a-4af06f113333', 'formalni', 'adjective', 'A2', 'формальний', {}, 'Za razgovor za posao trebam formalnu odjeću.'),
     dict(lemma='formalan', pos='adjective', vt='core', ua='формальний', forms={'f': 'formalna', 'n': 'formalno'}, expl=None,
          ex=['Za razgovor za posao trebam formalnu odjeću.'])),
    (('fc396990-998e-48dd-916c-0f603daaa638', 'diplomata', 'noun', 'B1', 'дипломат', {'gender': 'm'}, 'Njezin otac je diplomata.'),
     dict(lemma='diplomat', pos='noun', vt='core', ua='дипломат', forms={'gender': 'm', 'gen': 'diplomata'},
          expl='Хорватською — diplomat. Diplomata в називному відмінку — сербська форма.', ex=['Njezin otac je diplomat.'])),
    (('8ddd8b35-92cb-43b5-9f59-fc6fbc672922', 'taoc', 'noun', 'B1', 'заручник', {'gender': 'm'}, 'Svi taoci su oslobođeni.'),
     dict(lemma='talac', pos='noun', vt='core', ua='заручник', forms={'gender': 'm', 'gen': 'taoca', 'plural': 'taoci'},
          expl='Чергування l / o: talac, але taoca, taoci.', ex=['Svi taoci su oslobođeni.'])),
    (('09cd7d6b-4531-47e9-a5b6-9da12c9fe680', 'spisi', 'noun', 'B1', 'документи, справи', {'gender': 'm_pl'}, 'Svi spisi su u arhivi suda.'),
     dict(lemma='spis', pos='noun', vt='core', ua='документ; справа (судова, службова)', forms={'gender': 'm', 'plural': 'spisi'},
          expl=None, ex=['Svi spisi su u arhivi suda.'])),
    (('a411abb1-2f9c-4cd2-b920-6505ec542584', 'java', 'noun', 'B1', 'ява, дійсність', {'gender': 'f'}, 'To se dogodilo na javi, a ne u snu.'),
     dict(lemma='na javi', pos='phrase', vt='chunk', ua='наяву; насправді', forms={},
          expl='Сталий вираз. Протилежне — u snu («уві сні»).', ex=['To se dogodilo na javi, a ne u snu.'])),
    (('2f1c60e6-44f9-43b5-a045-ab3fc18491e1', 'sam', 'pronoun', 'B1', 'поодинці', {}, 'Večeras sam sam kod kuće.'),
     dict(lemma='sam', pos='pronoun', vt='core', ua='сам; один', forms={'f': 'sama', 'n': 'samo'},
          expl='Змінюється за родом: sam, sama, samo. Так само пишеться форма дієслова biti: ja sam — «я є».',
          ex=['Večeras sam sam kod kuće.'])),
]
# Правильні слова, яких немає в локальній / CI базі (у робочій — є)
BASE_SEED = [
    ('87acbf91-bc9e-482e-8308-54897f9260b2', 'gladak', 'adjective', 'B1', 'гладкий', {}, 'Pod je gladak i sjajan.'),
    ('a53896a7-9088-49aa-818d-694686589bec', 'suvremen', 'adjective', 'B1', 'сучасний', {}, 'Stan je opremljen suvremenim uređajima.'),
    ('1f956f95-0a49-47ec-be03-eaf7fd060a9f', 'pravo', 'noun', 'A1', 'право / правда', {'gender': 'n'}, 'Imate pravo na besplatnu informaciju.'),
    ('200958c8-e52f-4130-95b8-38d75b342958', 'glasovanje', 'noun', 'B1', 'голосування', {'gender': 'n'}, 'Glasovanje je tajno.'),
]


def validate() -> None:
    assert len(DEPRECATE) == 23 and len(FIX) == 8, (len(DEPRECATE), len(FIX))
    ids = [d[0] for d in DEPRECATE] + [o[0] for o, _ in FIX]
    assert len(set(ids)) == 31
    rows = [dict(lemma=n['lemma'], normalized=normalize(n['lemma']), ukrainian_translation=n['ua'], part_of_speech=n['pos'], cefr=o[3],
                 vocabulary_type=n['vt'], forms=n['forms'], examples=n['ex'], **DEFAULT_LABELS) for o, n in FIX]
    errors, warnings = check_generated(rows, merged_in_main(OUT))
    print(*[f'  попередження: {w}' for w in warnings], sep='\n')
    if errors:
        sys.exit('Перевірка не пройдена:\n  ' + '\n  '.join(errors))


def seed_sql() -> str:
    rows = [(i, l, p, c, ua, f, ex) for i, l, _s, p, c, ua, f, ex in DEPRECATE] + [o for o, _ in FIX] + BASE_SEED
    head = ('-- Форми слів і дублі у стані робочої бази до виправлення (2026-12-22). Лише для локальної / CI бази.\n'
            '-- Згенеровано: python3 -B scripts/gen_lexeme_forms_cleanup_20261222.py. Наявні слова не змінює (on conflict do nothing).\n')
    return head + '\n'.join(
        'insert into public.lexemes (id, lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, register, regionality, '
        f"usage_tags, vocabulary_type, forms, examples, status) values ({q(i)}, {q(l)}, {q(normalize(l))}, 'hr', {q(p)}, {q(c)}, {q(ua)}, "
        f"'standard', 'general', '{{}}', 'core', {qj(f)}, {qj([ex] if ex else [])}, 'PUBLISHED') on conflict do nothing;"
        for i, l, p, c, ua, f, ex in rows) + '\n'


def sql() -> str:
    dep = [dict(id=d[0], old=d[1], std=d[2]) for d in DEPRECATE]
    fix = [dict(id=o[0], old=o[1], lemma=n['lemma'], norm=normalize(n['lemma']), pos=n['pos'], vt=n['vt'], tr=n['ua'],
                forms=n['forms'], expl=n['expl'], ex=n['ex']) for o, n in FIX]
    return f"""-- =====================================================================
-- Форми слів і дублі в словнику · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_lexeme_forms_cleanup_20261222.py (не редагуйте вручну).
--   1. DEPRECATED (приховати, НЕ видалити) — 23: форми слів, які вже є в словнику (restoranu, volim…), і дублі.
--      Слово вже стоїть в уроці, вправі чи повтореннях користувача — файл зупиниться, у базі нічого не зміниться.
--   2. Виправити лему — 7: neke → neki, daleki → dalek, formalni → formalan, diplomata → diplomat, taoc → talac,
--      spisi → spis, java → na javi. id той самий.
--   3. sam — переклад «сам; один» (було «поодинці»).
--   Стара версія — у content_versions, запис — у content_reviews. Повторний запуск нічого не змінює.
-- Тест: supabase/tests/lexeme_forms_cleanup.test.sql.
-- Очікуване повідомлення: «Готово: приховано 23, виправлено 8».
-- =====================================================================

begin;

do $fix$
declare
  w record;
  x public.lexemes%rowtype;
  v_dep int := 0;
  v_fix int := 0;
  v_busy text;
  c_dep constant jsonb := {qj(dep)};
  c_fix constant jsonb := {qj(fix)};
begin
  -- 0. Слова, які ховаємо, ніде не використано
  select string_agg(l.lemma, ', ') into v_busy
    from jsonb_to_recordset(c_dep) as d(id uuid, old text) join public.lexemes l on l.id = d.id and l.status = 'PUBLISHED'
   where exists (select 1 from public.lesson_items i where i.item_type = 'lexeme' and i.item_id = l.id)
      or exists (select 1 from public.exercises e where e.lexeme_id = l.id and e.status = 'PUBLISHED')
      or exists (select 1 from public.user_progress p where p.lexeme_id = l.id)
      or exists (select 1 from public.srs_reviews r where r.lexeme_id = l.id)
      or exists (select 1 from public.lexemes s where s.standard_lexeme_id = l.id);
  if v_busy is not null then
    raise exception 'Слово стоїть в уроці, вправі, повтореннях або є чиїмось відповідником: %', v_busy;
  end if;

  -- 1. DEPRECATED
  for w in select * from jsonb_to_recordset(c_dep) as d(id uuid, old text, std text) loop
    select * into x from public.lexemes where id = w.id;
    if x.id is null then raise exception 'Немає слова % (%)', w.old, w.id; end if;
    continue when x.status = 'DEPRECATED';
    if x.lemma <> w.old then raise exception 'Під id % — «%», а не «%»', w.id, x.lemma, w.old; end if;
    if not exists (select 1 from public.lexemes where lower(lemma) = w.std and status = 'PUBLISHED') then
      raise exception 'Немає опублікованого слова % (для %)', w.std, w.old;
    end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', x.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = x.id), 0) + 1,
            to_jsonb(x), '{TAG}: форма слова або дубль — у словнику вже є ' || w.std);
    update public.lexemes set status = 'DEPRECATED', version = coalesce(version, 1) + 1, updated_at = now() where id = x.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', x.id, x.status, 'DEPRECATED', 'approved', 'human', '[]'::jsonb,
            '{TAG}: форма слова або дубль — у словнику вже є ' || w.std);
    v_dep := v_dep + 1;
  end loop;

  -- 2–3. Лема, переклад, форми
  for w in select * from jsonb_to_recordset(c_fix)
             as f(id uuid, old text, lemma text, norm text, pos text, vt text, tr text, forms jsonb, expl text, ex jsonb) loop
    select * into x from public.lexemes where id = w.id;
    if x.id is null then raise exception 'Немає слова % (%)', w.old, w.id; end if;
    continue when x.lemma = w.lemma and x.ukrainian_translation = w.tr;
    if x.lemma <> w.old then raise exception 'Під id % — «%», а не «%»', w.id, x.lemma, w.old; end if;
    if exists (select 1 from public.lexemes where lower(lemma) = w.lemma and id <> w.id) then
      raise exception 'Лема % уже є в словнику — % не перейменовую', w.lemma, w.old;
    end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', x.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = x.id), 0) + 1,
            to_jsonb(x), '{TAG}: виправлено лему або переклад');
    update public.lexemes
       set lemma = w.lemma, normalized = w.norm, part_of_speech = w.pos, vocabulary_type = w.vt, ukrainian_translation = w.tr,
           forms = w.forms, ukrainian_explanation = w.expl, examples = w.ex, version = coalesce(version, 1) + 1, updated_at = now()
     where id = x.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', x.id, x.status, x.status, 'approved', 'human', '[]'::jsonb,
            '{TAG}: було «' || x.lemma || ' — ' || x.ukrainian_translation || '»');
    v_fix := v_fix + 1;
  end loop;

  -- Самоперевірка
  if exists (select 1 from jsonb_to_recordset(c_dep) as d(id uuid) join public.lexemes l on l.id = d.id where l.status <> 'DEPRECATED') then
    raise exception 'Не всі форми й дублі приховано';
  end if;
  if (select count(*) from jsonb_to_recordset(c_fix) as f(id uuid, lemma text) join public.lexemes l on l.id = f.id and l.lemma = f.lemma) <> {len(fix)} then
    raise exception 'Не всі леми виправлено';
  end if;
  raise notice 'Готово: приховано %, виправлено %', v_dep, v_fix;
end $fix$;

commit;
"""


if __name__ == '__main__':
    validate()
    if '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
        sys.exit(0)
    OUT.write_text(sql(), encoding='utf-8')
    SEED.write_text(seed_sql(), encoding='utf-8')
    print(OUT.relative_to(ROOT), SEED.relative_to(ROOT))
