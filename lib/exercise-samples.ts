/**
 * Зразки нових вправ для перегляду (/samples): завдання справжнього формату `exercises`, але не з бази.
 * Відкривають лише адміністратор і тестовий акаунт (lib/samples-access-repo-supabase.ts); прогрес не зберігається.
 */
import type { LessonExerciseRow } from './lesson-content.ts';

export type SampleExercise = LessonExerciseRow & { id: string; task: unknown };

export const EXERCISE_SAMPLES: readonly SampleExercise[] = [
  {
    id: 'sample-fix-1',
    exercise_type: 'fix_error',
    question_text: 'Čestitam te na novom poslu!',
    correct_answer: 'Čestitam ti na novom poslu!',
    options: null,
    task: {
      why_ua: 'Українською вітаємо кого, а хорватською «čestitati» — кому: «čestitam ti». Так само «pomoći ti», «zahvaliti ti».',
    },
  },
  {
    id: 'sample-fix-2',
    exercise_type: 'fix_error',
    question_text: 'Sutra ću idem kod liječnika.',
    correct_answer: 'Sutra ću ići kod liječnika.',
    options: null,
    task: { why_ua: 'Після «ću, ćeš, će…» — інфінітив, як після «буду»: «ću ići», а не «ću idem».' },
  },
  {
    id: 'sample-fix-3',
    exercise_type: 'fix_error',
    question_text: 'Cijeli život živim u istom gradom.',
    correct_answer: 'Cijeli život živim u istom gradu.',
    options: null,
    task: { why_ua: '«U» + де? — місцевий відмінок: «u gradu». Форма «gradom» — орудний: «pred gradom» (перед містом).' },
  },
  {
    id: 'sample-listening',
    exercise_type: 'listening_dialogue',
    question_text: 'У місті — новий автобус',
    correct_answer: 'kolodvor, bolnicu i sveučilište',
    options: null,
    task: {
      kind: 'news',
      long: true,
      situation_ua: 'Ви снідаєте й слухаєте місцеве радіо. Дізнайтеся, куди й коли їздить новий автобус.',
      script: [
        { hr: 'Dobro jutro, slušate lokalne vijesti.', ua: 'Доброго ранку, ви слухаєте місцеві новини.' },
        { hr: 'Od ponedjeljka u našem gradu vozi nova autobusna linija broj deset.', ua: 'Від понеділка в нашому місті їздить новий автобусний маршрут номер десять.' },
        { hr: 'Povezuje kolodvor, bolnicu i sveučilište.', ua: 'Він з’єднує вокзал, лікарню й університет.' },
        { hr: 'Radnim danom autobus polazi svakih dvadeset minuta, od pet ujutro do jedanaest navečer.', ua: 'У будні автобус відправляється кожні двадцять хвилин, від п’ятої ранку до одинадцятої вечора.' },
        { hr: 'Vikendom vozi rjeđe, jednom na sat.', ua: 'У вихідні він їздить рідше, щогодини.' },
        { hr: 'Prvih sedam dana vožnja je besplatna za sve putnike.', ua: 'Перші сім днів проїзд безкоштовний для всіх пасажирів.' },
        { hr: 'Nakon toga vrijedi obična karta, koju možete kupiti na kiosku ili u mobilnoj aplikaciji.', ua: 'Потім діє звичайний квиток, який можна купити в кіоску або в мобільному застосунку.' },
        { hr: 'Razgovarali smo i s ljudima na stanici.', ua: 'Ми поговорили й з людьми на зупинці.' },
        { hr: 'Kažu da su ovu liniju dugo čekali jer su do bolnice morali presjedati dva puta.', ua: 'Вони кажуть, що довго чекали на цей маршрут, бо до лікарні доводилося двічі робити пересадку.' },
        { hr: 'Više informacija potražite na stranici gradskog prijevoza. Ugodan dan!', ua: 'Більше інформації шукайте на сайті міського транспорту. Гарного дня!' },
      ],
      questions: [
        {
          q_ua: 'Які місця з’єднує новий автобус?',
          options: ['Вокзал, лікарню й університет', 'Порт, ринок і аеропорт', 'Школу, пляж і вокзал'],
          correct: 0,
          answer_turn: 2,
          answer_hr: 'kolodvor, bolnicu i sveučilište',
        },
        {
          q_ua: 'Як часто він ходить у будні?',
          answer_text: 'кожні 20 хвилин (svakih dvadeset minuta)',
          accept: ['20'],
          keys: [['20='], ['dvadeset='], ['двадцять=']],
          answer_turn: 3,
          answer_hr: 'svakih dvadeset minuta',
        },
        {
          q_ua: 'Скільки часу проїзд безкоштовний?',
          answer_text: '7 днів (sedam dana)',
          accept: ['7'],
          keys: [['7='], ['sedam='], ['сім='], ['tjedan'], ['тиждень']],
          answer_turn: 5,
          answer_hr: 'sedam dana',
        },
        {
          q_ua: 'Що кажуть люди на зупинці?',
          options: ['Довго чекали на цей маршрут', 'Квиток надто дорогий', 'До лікарні ближче пішки'],
          correct: 0,
          answer_turn: 8,
          answer_hr: 'ovu liniju dugo čekali',
        },
      ],
    },
  },
  {
    id: 'sample-letter',
    exercise_type: 'letter',
    question_text: 'Напишіть подрузі про вихідні',
    correct_answer: 'Draga Ana, kako si?',
    options: null,
    task: {
      intro_ua: 'Застосунок веде вас по одному кроку. З ваших речень складеться лист.',
      reread_ua: 'Перечитайте вголос: чи всюди минулий час?',
      steps: [
        {
          title_ua: 'Привітання',
          q_ua: 'Привітайтеся й запитайте, як справи',
          starters: ['Draga Ana,', 'Bok, Ana!'],
          hints: ['kako si', 'dugo ti nisam pisala', 'dugo ti nisam pisao'],
          points: [
            {
              ua: 'привітання',
              keys: [['drag'], ['bok='], ['zdravo='], ['pozdrav'], ['hej='], ['cao=']],
              tip_ua: 'Почніть так: «Draga Ana»',
              advice: {
                keys: [['dobar dan='], ['dobro jutro='], ['dobra vecer=']],
                ua: 'Подрузі частіше пишуть «Draga Ana» або «Bok».',
              },
            },
            {
              ua: 'запитання, як справи',
              keys: [['kako', 'si='], ['kako', 'ste='], ['kako ide='], ['kako ti ide='], ['kako je kod'], ['sto ima='], ['sta ima='], ['sto je nov'], ['ima li', 'nov'], ['sto radis='], ['jesi li dobro='], ['jesi dobro='], ['nadam se', 'dobro=']],
              tip_ua: 'Додайте «kako si?»',
            },
          ],
          example: 'Draga Ana, kako si? Dugo ti nisam pisala.',
        },
        {
          title_ua: 'Де ви були',
          q_ua: 'Де ви були на вихідних і з ким?',
          note_ua: '1–2 речення в минулому часі',
          starters: ['Prošli vikend bila sam…', 'Prošli vikend bio sam…'],
          hints: ['s prijateljicom', 's obitelji', 'na moru'],
          points: [
            {
              ua: 'де ви були',
              keys: [['bila='], ['bio='], ['bili='], ['bile='], ['isla='], ['isao='], ['isli='], ['isle='], ['otis'], ['putoval'], ['putova'], ['posjeti'], ['ostal'], ['ostao='], ['prove'], ['stigl'], ['stigao='], ['vozil'], ['setal'], ['setao='], ['odmaral'], ['odmarao=']],
              tip_ua: 'Скажіть у минулому часі: «bila sam u…» або «bio sam u…»',
            },
            {
              ua: 'з ким',
              keys: [['s='], ['sa='], ['sam sam='], ['sama='], ['sami='], ['same='], ['i ja='], ['ja i='], ['zajedno='], ['u drustvu='], ['cijela obitelj=']],
              tip_ua: 'Додайте «s prijateljicom» або «sam», «sama»',
            },
          ],
          example: 'Prošli vikend bila sam u Ninu s prijateljicom.',
        },
        {
          title_ua: 'Що робили',
          q_ua: 'Що ви там робили?',
          note_ua: '1–2 речення в минулому часі',
          starters: ['Šetale smo…', 'Kupali smo se…', 'Jeli smo…'],
          hints: ['stari grad', 'pješčana plaža'],
          points: [
            {
              ua: 'що ви робили',
              keys: [['smo='], ['sam='], ['su='], ['nismo='], ['nisam='], ['nisu=']],
              tip_ua: 'Скажіть у минулому часі: «šetali smo», «jela sam»',
            },
          ],
          example: 'Šetale smo po starom gradu i kupale se na pješčanoj plaži.',
        },
        {
          title_ua: 'Що сподобалося',
          q_ua: 'Що сподобалося найбільше і чому?',
          starters: ['Najviše mi se svidjelo…', 'Najviše mi se svidio…', 'Najviše mi se svidjela…'],
          hints: ['jer', 'more', 'toplo i mirno'],
          points: [
            {
              ua: 'що сподобалося',
              keys: [['svid'], ['dopa'], ['najljeps'], ['najbolj'], ['najdraz'], ['najvise='], ['uziva'], ['odusev'], ['volim='], ['volimo='], ['bilo=', 'lijep'], ['super='], ['odlicn'], ['prekrasn'], ['predivn'], ['savrsen']],
              tip_ua: 'Почніть так: «Najviše mi se svidjelo»',
            },
            {
              ua: 'причина',
              keys: [['jer='], ['zato='], ['zbog='], ['buduci da=']],
              tip_ua: 'Додайте слово «jer» (бо)',
            },
          ],
          example: 'Najviše mi se svidjelo more jer je bilo toplo i mirno.',
        },
        {
          title_ua: 'Запрошення й підпис',
          q_ua: 'Запросіть подругу до себе й попрощайтеся',
          starters: ['Dođi k nama…', 'Puno pozdrava,'],
          hints: ['na ljeto', 'vidimo se'],
          points: [
            {
              ua: 'запрошення',
              keys: [['dodi='], ['dodite='], ['dodes='], ['doci='], ['dolazis='], ['pozivam'], ['pozva'], ['posjeti'], ['navrati'], ['svrati'], ['pridruzi'], ['cekam te='], ['cekamo te=']],
              tip_ua: 'Додайте «Dođi k nama»',
            },
            {
              ua: 'прощання',
              keys: [['pozdrav'], ['vidimo se='], ['cujemo se='], ['ljubim'], ['grlim'], ['zagrljaj'], ['pusa='], ['puse='], ['do skor'], ['dovidenja='], ['bok='], ['cao='], ['tvoja='], ['tvoj='], ['javi se=']],
              tip_ua: 'Додайте «Puno pozdrava» і своє ім’я',
            },
          ],
          example: 'Dođi k nama na ljeto! Puno pozdrava, Olena',
        },
      ],
    },
  },
  {
    id: 'sample-form-1',
    exercise_type: 'change_form',
    question_text: 'Trebam ___ za Zadar.',
    correct_answer: 'kartu',
    options: null,
    task: {
      base: 'karta',
      ua: 'Мені потрібен квиток до Задара.',
      rule_ua: '«Trebam» — кого? що? Це знахідний відмінок. Жіночий рід на «-a» отримує «-u».',
    },
  },
];
