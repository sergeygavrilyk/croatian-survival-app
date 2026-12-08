#!/usr/bin/env python3
"""Вправи переказу: ясно, хто пише (говорить) і кому · 2026-12-08.

Що виправляє (лише українські поля; хорватський текст і зразки — без змін):
  * питання (question_text = task.situation_ua) — «друг / він» там, де друг у зразку — жінка
    (moja prijateljica, njezin…, «я вдячна», «я зрізала»), → «подруга / вона»;
  * репліка друга (task.friend_ua) — названо, хто написав чи сказав і кому
    («Що вона пише?» без того, хто «вона»), і до кого звернутися («Спитай, …» без адресата).

Вихід: supabase/data_fixes/20261208_mediation_who_to_whom.sql
Тест:  supabase/tests/mediation_who_to_whom.test.sql (пишеться вручну, перевіряє й загальні правила для всіх вправ).
Запуск: python3 scripts/gen_mediation_who_fix.py  (повторний запуск дає той самий файл).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'supabase' / 'data_fixes' / '20261208_mediation_who_to_whom.sql'
NOTE = 'mediation_who_to_whom 2026-12-08: ясно, хто пише і кому'

Q_HR_UA_F = 'Подруга не знає хорватської. Перекажіть їй українською головне.'
Q_UA_HR_F_A1 = 'Подруга не знає хорватської. Передайте хорватською те, що вона просить.'
Q_UA_HR_F_A2 = 'Ваша подруга не говорить хорватською. Передайте її слова хорватською.'

# id → (нове питання або None, нова репліка друга або None, чому)
FIXES: dict[str, tuple[str | None, str | None, str]] = {
    # ---------------------------------------------------------------- A0, хорватська → українська
    '949a8887-0330-5c95-be3a-7413680dd0e1': (None, 'Олена переслала мені повідомлення від Даші. Що пише Даша? Як у неї справи?',
                                             'повідомлення адресоване Олені, а хто його написав — невідомо'),
    '06a9df00-9e96-5102-9e3c-f762099763e4': (None, 'Даша тобі пише? Що вона хоче?', 'не сказано, кому пише Даша'),
    '26caf34d-a6c3-5eb3-9889-15cf23c6a70e': (None, 'Колега тобі щось розповідає. Що в неї завтра?', '«в неї» — невідомо хто'),
    '46074d2f-6bb7-5f59-af22-2a9ae1f152ad': (None, 'Даша показує тобі фото. Що вона розповідає?', '«вона» — невідомо хто'),
    'a5dfea66-55f7-5b31-a312-a55bd236e7e9': (None, 'Що Даша каже тобі про соус?', '«вона» — невідомо хто'),
    'a7612467-eae7-5b3b-9819-b675d14976b0': (None, 'Ми звернулися до продавчині англійською. Що вона каже?', '«вона» — невідомо хто'),
    'e2042a49-a7d2-5045-a4da-21e80d5e1e41': (None, 'Твоя нова колега розповідає про себе. Звідки вона?', '«вона» — невідомо хто'),
    'b3df27fc-f720-535d-afa7-b2e9e5e9f771': (None, 'Даша переслала мені повідомлення від своєї подруги. Що та пише?',
                                             'повідомлення адресоване Даші — незрозуміло, чому його читаємо ми'),
    'c46cf143-ced3-5282-b33a-5031e20e860f': (None, 'Що тобі пише сусідка по квартирі?', 'не сказано, кому пише сусідка'),
    'ab37609d-cf38-5368-8f60-83bd29321c0a': (None, 'Хто ці люди біля дверей?', '«вони» — невідомо хто'),
    # ---------------------------------------------------------------- A1, хорватська → українська
    '8452572a-0cbf-55bc-9e26-9d409b81a2b5': (None, 'Моя колега прокоментувала моє фото. Що вона пише?', '«вона» — невідомо хто'),
    '9306b2ec-b99b-5e5c-aa8f-694b5891376b': (None, 'Даша відповіла на мій коментар про фільм. Що вона пише?', '«вона» — невідомо хто'),
    'c9db7dd1-ee0c-5235-b098-8a9d09daa7fa': (None, 'Даша тобі пише? Коли вона буде?', '«вона» — невідомо хто'),
    '30998a4e-b71c-59bc-94dc-5adc29871f54': (None, 'Що пишуть у нашому чаті про Марка?', 'не сказано, хто й де це пише'),
    '3d98721e-44fe-5cd9-90c8-728e26c9bbc7': (None, 'Що мені написала сусідка по квартирі?', 'не сказано, кому пише сусідка'),
    '50bcad89-1636-535e-9f5f-d5f9d34c8fb7': (None, 'Що відповідають у лікаря? Ти ж туди телефонуєш.',
                                             '«Ти дзвонила» — друг звертався до учня як до жінки'),
    'a8c4e4fa-ab3f-5fe8-9fcc-d46ff425a688': (None, 'Що написали з автосервісу? Скільки коштує?', '«вони» — невідомо хто'),
    '17bb2967-0ed6-5b3d-b14f-4be3981369fa': (None, 'Що мені написав новий колега?', '«він» — невідомо хто'),
    '0b580f49-e5b5-5f22-9a9d-adb4ba6c9625': (None, 'Що мені написали з фірми після співбесіди?', '«вони» — невідомо хто'),
    '7f1128e9-0200-5063-9fab-cfb5eb9c2fb6': (Q_HR_UA_F, None, 'друг каже «Я ж доглядальниця» — це подруга'),
    '862f0c61-eb82-5c99-bc0e-26a26689186b': (Q_HR_UA_F, None, 'друг каже «Я вже зрізала бирку» — це подруга'),
    # ---------------------------------------------------------------- A1, українська → хорватська
    '059fbc55-cec5-5148-acad-ee58af2a9acd': (None, 'Скажи Марку, що я планую відкрити своє кафе і хочу з ним порадитися.',
                                             '«Скажи йому» — невідомо кому'),
    'd4afa5d4-dc7c-5eb2-90ef-5003e649fb81': (None, 'Спитай у поліцейського, о котрій починається хода і де краще стати, щоб усе бачити.',
                                             'не сказано, у кого спитати'),
    '75a8ee13-0847-5452-b4c3-9ae37c167ed1': (Q_UA_HR_F_A1, 'Спитай на курсах, чи є вечірні заняття — я вдень працюю.',
                                             'у зразку moja prijateljica; не сказано, у кого спитати'),
    '9d0bca8b-a509-5ec3-83dd-f6d43a893db4': (Q_UA_HR_F_A1, 'Познайом мене зі своєю колегою: скажи, що я з Одеси, працюю медсестрою і тут уже рік.',
                                             'у зразку moja prijateljica; «з нею» — невідомо з ким'),
    'd51dedb4-bd4e-51ba-b8d9-a7457dd0ab75': (Q_UA_HR_F_A1, None, 'у зразку moja prijateljica'),
    '241f187b-a24c-57f2-a845-e6bab1c6a569': (Q_UA_HR_F_A1, None, 'у зразку moja prijateljica'),
    '86dc17ed-640f-5309-85db-38fe87ec69b6': (Q_UA_HR_F_A1, None, 'у зразку moja prijateljica'),
    '45087d73-b58d-5058-80bc-6081d9c34102': (Q_UA_HR_F_A1, None, 'у зразку moja prijateljica'),
    '4580690a-c144-5cca-962d-036e6bf4cbf4': (Q_UA_HR_F_A1, None, 'у зразку moja prijateljica'),
    '4a2d2d44-5974-53a2-87f4-5bb99c3ba06c': (Q_UA_HR_F_A1, None, 'у зразку njezin sin'),
    '9ce9fd3a-0873-5033-b7e4-d8fe6d86cd22': (Q_UA_HR_F_A1, None, 'у зразку moja prijateljica'),
    # ---------------------------------------------------------------- A2, українська → хорватська
    '146c51be-b748-5f0e-bb1b-0f4ade15435e': (None, 'Спитай у службовиці, чи потрібен апостиль на дипломі і чи можна подати заяву онлайн.',
                                             'не сказано, у кого спитати'),
    '1a44f4b3-4b2a-5a6e-b32a-3a26a68bb069': (None, 'Спитай у податковій, чи може мій бухгалтер отримати доступ до моєї е-Порезної.',
                                             'не сказано, у кого спитати'),
    '35667583-1a15-5994-ba39-4cd2bfdf0155': (None, 'Спитай у службі зайнятості, чи можна отримати грант на самозайнятість, якщо я іноземець з тимчасовим захистом.',
                                             'не сказано, у кого спитати'),
    '3c53bd90-30fa-55de-a3f5-12f6800c7777': (None, 'Спитай у секретарки школи, які документи потрібні для переходу дитини в іншу школу.',
                                             'не сказано, у кого спитати'),
    '9210a5ff-f74f-5d0e-8ede-57203ae80d46': (None, 'Спитай у сусіда, куди здати стару пральну машину й фарби.', 'не сказано, у кого спитати'),
    'c90569df-2a46-57f8-bf14-7af10a320d49': (None, 'Спитай на факультеті, чи можна вчитися заочно й одночасно працювати.', 'не сказано, у кого спитати'),
    '03333f71-e37f-5388-8b1b-59d1829c75a5': (Q_UA_HR_F_A2, None, 'у зразку moja kolegica'),
    '1ca861b8-f822-53b0-9d10-8fd0b4d502a3': (Q_UA_HR_F_A2, None, 'у зразку moja kolegica'),
    '26102497-87b7-5bad-83fc-a765587ff085': (Q_UA_HR_F_A2, None, 'у зразку njezina kći'),
    '2af5c20f-5f7c-5e0a-9a50-cd7ae6f24815': (Q_UA_HR_F_A2, None, 'у зразку moja prijateljica'),
    '2db0d7cf-56b8-550d-9e72-9ffe929bccd3': (Q_UA_HR_F_A2, None, 'у зразку osim ako je šef ne zadrži (je — її)'),
    '34b7a720-5d68-5285-83ea-d484e99050c3': (Q_UA_HR_F_A2, None, 'у зразку njezin sin'),
    '39786143-e03e-5ebe-9c59-6e0dad9e1784': (Q_UA_HR_F_A2, None, 'у зразку njezinoj kćeri'),
    '39f951e9-597d-56fe-af55-e6864c32b277': (Q_UA_HR_F_A2, None, 'подруга: «я дуже вдячна», у зразку je zahvalna'),
    '4855fc97-e51d-5c0d-a963-7d628db21f3a': (Q_UA_HR_F_A2, None, 'подруга: «я була відмінницею»'),
    '5035b0fd-194f-5736-92ce-6f7f00e2a9ab': (Q_UA_HR_F_A2, None, 'подруга: «я б теж хотіла», у зразку ona'),
    '60bd05ff-7132-5bd2-8dc4-d7173c0f3734': (Q_UA_HR_F_A2, None, 'у зразку njezina baka'),
    '8ae6f3d8-b813-56b9-b8c2-c2114c0a3752': (Q_UA_HR_F_A2, None, 'подруга: «я замкнулася»'),
    '91477bd3-c470-50a1-b62c-d064d85d274a': (Q_UA_HR_F_A2, None, 'у зразку ona'),
    '998bf6ce-b2fa-58b6-95b1-a450c1521b35': (Q_UA_HR_F_A2, None, 'подруга: «я прийшла»'),
    '9b1bd2df-2306-54f3-8016-c47aab67c670': (Q_UA_HR_F_A2, None, 'подруга: «мій чоловік», у зразку njezin muž'),
    'b40e5d2c-602c-585b-809b-1a116ea44d37': (Q_UA_HR_F_A2, None, 'у зразку njezin sin'),
    'ba7f788c-804e-5319-8a5a-5142154116d5': (Q_UA_HR_F_A2, None, 'у зразку njezina kći'),
    'e19054d3-dfcd-55d6-8425-360548025e42': (Q_UA_HR_F_A2, None, 'подруга: «я вдячна»'),
    'ea60f5db-5783-56ec-ac0d-5600a3840aa7': (Q_UA_HR_F_A2, None, 'у зразку ona'),
    'eb4ffa89-62f4-52d8-8496-538aaaf55a11': (Q_UA_HR_F_A2, None, 'подруга: «хотіла б», у зразку moja prijateljica'),
    'f240a6ad-11ef-5170-8685-b541b9607795': (Q_UA_HR_F_A2, None, 'у зразку je boli (її)'),
    'f4e50df2-5a70-5880-851e-56324cb215cb': (Q_UA_HR_F_A2, None, 'у зразку moja prijateljica'),
}

UUID = re.compile(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
CYR = re.compile(r'[а-яіїєґА-ЯІЇЄҐ]')
RUS = re.compile(r'[ыэъёЫЭЪЁ]')
LAT_IN_UA = re.compile(r'[a-zA-ZčćđšžČĆĐŠŽ]{2,}')
PLACEHOLDER = re.compile(r'todo|xxx|переклад|заглушк', re.I)


def check() -> list[str]:
    errs = []
    for eid, (q, f, why) in FIXES.items():
        if not UUID.match(eid):
            errs.append(f'{eid}: не UUID')
        if q is None and f is None:
            errs.append(f'{eid}: нічого не змінюється')
        for name, text in (('питання', q), ('репліка', f)):
            if text is None:
                continue
            if not CYR.search(text):
                errs.append(f'{eid}: {name} без кирилиці')
            if RUS.search(text):
                errs.append(f'{eid}: {name} з російськими літерами')
            # латиниця в українському тексті — лише назви на кшталт «е-Порезна» записано кирилицею
            if LAT_IN_UA.search(text):
                errs.append(f'{eid}: {name} з латиницею: {text}')
            if PLACEHOLDER.search(text):
                errs.append(f'{eid}: {name} схоже на заглушку')
            if text != text.strip() or '  ' in text:
                errs.append(f'{eid}: {name} — зайві пробіли')
        if not why:
            errs.append(f'{eid}: без причини')
    return errs


def build() -> str:
    rows = [{'id': eid, 'q': q, 'f': f, 'why': why} for eid, (q, f, why) in sorted(FIXES.items())]
    data = json.dumps(rows, ensure_ascii=False, indent=0).replace('\n', '\n    ')
    n = len(rows)
    n_q = sum(1 for r in rows if r['q'])
    n_f = sum(1 for r in rows if r['f'])
    return f"""-- =====================================================================
-- Вправи переказу: ясно, хто пише (говорить) і кому · 2026-12-08
-- Генератор: scripts/gen_mediation_who_fix.py (файл не правити вручну).
--
-- {n} опублікованих вправ «Перекажіть другу» (exercise_type = 'mediation'):
--   * питання ({n_q}): «друг / він» → «подруга / вона», де друг у зразку — жінка;
--   * репліка друга ({n_f}): названо, хто написав чи сказав і кому, або до кого звернутися.
-- Хорватський текст (source_hr), зразки (models), пункти й ключі перевірки — без змін.
-- Стара версія кожної вправи — content_versions, запис — content_reviews.
-- Повторний запуск нічого не змінює.
-- Тест: supabase/tests/mediation_who_to_whom.test.sql → «ALL TESTS PASSED».
-- =====================================================================
do $mwho$
declare
  c_note constant text := '{NOTE}';
  r record;
  v_q text;
  v_f text;
  v_changed int := 0;
  v_missing int := 0;
begin
  for r in select * from jsonb_to_recordset($json$
    {data}
  $json$::jsonb) as x(id uuid, q text, f text, why text)
  loop
    select e.question_text, e.task ->> 'friend_ua' into v_q, v_f
      from public.exercises e where e.id = r.id and e.exercise_type = 'mediation' and e.status = 'PUBLISHED';
    if not found then
      v_missing := v_missing + 1;
      raise notice 'немає опублікованої вправи переказу %', r.id;
      continue;
    end if;
    if (r.q is null or v_q = r.q) and (r.f is null or v_f is not distinct from r.f) then
      continue;  -- уже виправлено
    end if;

    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'exercise', e.id, coalesce((select max(version) from public.content_versions where entity_type = 'exercise' and entity_id = e.id), 0) + 1,
           to_jsonb(e), c_note || ' — стара версія'
    from public.exercises e where e.id = r.id;

    update public.exercises e set
      question_text = coalesce(r.q, e.question_text),
      task = case when r.q is null then e.task else jsonb_set(e.task, '{{situation_ua}}', to_jsonb(r.q)) end
             || case when r.f is null then '{{}}'::jsonb else jsonb_build_object('friend_ua', r.f) end
    where e.id = r.id;

    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('exercise', r.id, 'PUBLISHED', 'PUBLISHED', 'approved', 'ai',
            jsonb_build_array(jsonb_strip_nulls(jsonb_build_object(
              'reason', r.why,
              'question_old', case when r.q is not null and v_q <> r.q then v_q end,
              'question_new', case when r.q is not null and v_q <> r.q then r.q end,
              'friend_old', case when r.f is not null and v_f is distinct from r.f then v_f end,
              'friend_new', case when r.f is not null and v_f is distinct from r.f then r.f end))),
            c_note);
    v_changed := v_changed + 1;
  end loop;
  raise notice 'mediation_who_to_whom: змінено вправ — %, не знайдено — %', v_changed, v_missing;
end $mwho$;

-- ---------------------------------------------------------------- самоперевірка
do $check$
declare n int;
begin
  -- 1. жодна опублікована вправа переказу не питає «Що вона пише?» без того, хто «вона»
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED'
      and task ->> 'friend_ua' ~ '^(Що|Звідки|Хто)\\s+(вона|він|вони)\\M';
  if n <> 0 then raise exception 'Репліка друга з «вона / він / вони» без того, хто це: %', n; end if;
  -- 2. прохання передати — з адресатом
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ->> 'direction' = 'ua_hr'
      and (task ->> 'friend_ua' ~ '^Спитай,\\s*(чи|які|який|яка|куди|коли|скільки|де|що|як|о котрій)\\M' or task ->> 'friend_ua' ~ '(Скажи|Спитай|Передай) (йому|їй|їм)\\M'
           or task ->> 'friend_ua' ~ '^Познайом мене з (ним|нею)\\M');
  if n <> 0 then raise exception 'Прохання друга без адресата: %', n; end if;
  -- 3. «друг / він» у питанні, а у зразку — жінка
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and question_text ~ '\\m[Дд]руг\\M'
      and task -> 'models' ->> 0 ~* '(moja (prijateljica|kolegica)|\\mnjezin|\\mona (će|bi|želi)\\M|\\mje boli\\M|osim ako je\\M|\\m(bila|došla|zaključala|zahvalna)\\M)';
  if n <> 0 then raise exception 'У питанні «друг», а у зразку — подруга: %', n; end if;
  -- 4. питання й ситуація однакові
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and question_text is distinct from task ->> 'situation_ua';
  if n <> 0 then raise exception 'question_text ≠ task.situation_ua: %', n; end if;
  select count(*) into n from public.content_reviews where notes = '{NOTE}';
  raise notice 'Готово: 20261208_mediation_who_to_whom.sql — у вправах переказу ясно, хто пише і кому (записів перевірки — %)', n;
end $check$;
"""


def main() -> int:
    errs = check()
    if errs:
        print('\n'.join(errs), file=sys.stderr)
        return 1
    sql = build()
    OUT.write_text(sql, encoding='utf-8')
    print(f'{OUT.relative_to(ROOT)}: {len(FIXES)} вправ, {len(sql.encode())} байт')
    return 0


if __name__ == '__main__':
    sys.exit(main())
