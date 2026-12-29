/**
 * Лист зі зразків: кожен крок приймає різні природні відповіді, а не лише свій приклад, і далі бачить, коли головного немає.
 * Знайшлася правильна відповідь, яку крок не приймає, — додати її сюди й ключ у lib/exercise-samples.ts.
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { EXERCISE_SAMPLES } from './exercise-samples.ts';
import { checkStep, parseLetterTask } from './letter.ts';

const TASK = parseLetterTask(EXERCISE_SAMPLES.find((s) => s.id === 'sample-letter')!.task)!;

/** Відповіді, у яких є все головне, — по черзі кроків */
const GOOD: string[][] = [
  [
    'Dobar dan. Kako si ti?', 'Dobro jutro, Ana! Kako si?', 'Dobra večer, kako si?', 'Hej Ana, kako ide?', 'Ćao, Ana! Što ima novo?',
    'Bok, kako ti ide?', 'Zdravo, Ana! Jesi li dobro?', 'Draga Ana, nadam se da si dobro.', 'Bok, Ana! Što je novo?', 'Draga moja Ana, kako ste ti i obitelj?',
  ],
  [
    'Za vikend smo putovali u Split s djecom.', 'Ostala sam kod kuće s mužem.', 'Ostao sam kod kuće sa sinom.', 'Posjetila sam Zadar s prijateljicom.',
    'Išle smo na more zajedno.', 'Proveli smo vikend u Ninu s obitelji.', 'Bila sam sama na moru.', 'Bio sam sam u Zagrebu.',
    'Muž i ja bili smo u Šibeniku.', 'U subotu smo se odmarali na plaži s prijateljima.',
  ],
  [
    'Šetali smo i plivali.', 'Jela sam sladoled.', 'Kupao sam se u moru.', 'Nismo radili ništa posebno.', 'Djeca su se igrala na plaži.',
    'Razgledale smo grad i popile kavu.',
  ],
  [
    'Svidjela mi se plaža jer je bila mirna.', 'Najviše volim more jer je toplo.', 'Najviše sam uživala u šetnji zato što je grad lijep.',
    'Bilo je super zato što je bilo toplo.', 'Bilo je jako lijepo zbog mora.', 'Najdraža mi je bila večera jer smo jeli ribu.',
    'Plaža je bila prekrasna jer nije bilo ljudi.', 'Oduševio me stari grad jer je miran.',
  ],
  [
    'Dođi nam u goste! Bok, Olena', 'Dođi! Pusa, Olena', 'Pozivam te k nama. Doviđenja, Olena', 'Čekam te u Zadru! Vidimo se!',
    'Možeš li doći na ljeto? Tvoja Olena', 'Nadam se da ćeš nas posjetiti. Čujemo se!', 'Javi se kad dođeš u Zadar. Lijep pozdrav, Olena',
    'Svrati na kavu! Do skorog viđenja, Olena',
  ],
];

/** Головного немає: [відповідь, чого бракує] */
const GAPS: Array<Array<[string, string]>> = [
  [['Kako si, Ana?', 'привітання'], ['Draga Ana, pišem ti iz Zadra.', 'запитання, як справи'], ['Dobar dan, Ana!', 'запитання, як справи']],
  [['Bila sam na moru.', 'з ким'], ['Vikend s prijateljicom.', 'де ви були']],
  [['Plaža i stari grad.', 'що ви робили']],
  [['Najviše mi se svidjelo more.', 'причина'], ['Jer je bilo toplo.', 'що сподобалося']],
  [['Dođi k nama na ljeto!', 'прощання'], ['Puno pozdrava, Olena', 'запрошення'], ['Čekam tvoj odgovor. Pozdrav, Olena', 'запрошення']],
];

const missing = (step: number, answer: string) => checkStep(TASK.steps[step], answer).points.filter((p) => !p.done).map((p) => p.ua);

test('лист зі зразків: природні відповіді зараховано в кожному кроці', () => {
  assert.equal(GOOD.length, TASK.steps.length);
  GOOD.forEach((answers, i) => {
    assert.ok(answers.length >= 5, `крок ${i + 1}: щонайменше 5 різних відповідей`);
    for (const a of answers) assert.deepEqual(missing(i, a), [], `крок ${i + 1}: ${a}`);
  });
});

test('лист зі зразків: коли головного немає — видно, чого саме', () => {
  assert.equal(GAPS.length, TASK.steps.length);
  GAPS.forEach((answers, i) => answers.forEach(([a, gap]) => assert.deepEqual(missing(i, a), [gap], `крок ${i + 1}: ${a}`)));
});

test('лист зі зразків: офіційне привітання подрузі — зараховано з порадою, звичайне — без неї', () => {
  const advice = (a: string) => checkStep(TASK.steps[0], a).points[0].advice_ua;
  for (const a of ['Dobar dan. Kako si ti?', 'Dobro jutro, kako si?', 'Dobra večer, kako si?']) assert.match(advice(a) ?? '', /частіше пишуть «Draga Ana» або «Bok»/, a);
  for (const a of ['Draga Ana, kako si?', 'Bok, Ana! Kako si?', 'Hej, kako si?']) assert.equal(advice(a), undefined, a);
});
