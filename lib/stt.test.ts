import { test } from 'node:test';
import assert from 'node:assert/strict';
import { STT_CONSENT_VERSION, STT_MAX_BYTES, checkSttRequest, checkSttSize, cleanTranscript, parseFallback, parseInteraction, retrySameModel, sttAllowed, sttAudioType, wavDurationMs } from './stt.ts';
import { encodeWav } from './voice-clip.ts';

const base = { userId: 'u1', isAdmin: false, hasKey: true };

test('доступ: типово закрито; адміністратор або людина зі списку; без ключа й з STT_MODE=off — нікому', () => {
  assert.equal(sttAllowed(base), false);
  assert.equal(sttAllowed({ ...base, userIds: '' }), false);
  assert.equal(sttAllowed({ ...base, userIds: 'u10, u2' }), false, 'збіг — лише повний');
  assert.equal(sttAllowed({ ...base, userIds: 'u2, u1' }), true);
  assert.equal(sttAllowed({ ...base, isAdmin: true }), true);
  assert.equal(sttAllowed({ ...base, isAdmin: true, hasKey: false }), false);
  assert.equal(sttAllowed({ ...base, isAdmin: true, mode: ' OFF ' }), false);
  assert.equal(sttAllowed({ ...base, userId: '', userIds: ',' }), false);
});

test('запит: без згоди — 403, навіть якщо решта правильна; мова, формат і розмір — лише дозволені', () => {
  const ok = { lang: 'hr-HR', contentType: 'audio/wav', contentLength: '480044', consent: STT_CONSENT_VERSION };
  assert.deepEqual(checkSttRequest(ok), { ok: true, lang: 'hr-HR', mime: 'audio/wav' });
  const status = (patch: object) => {
    const r = checkSttRequest({ ...ok, ...patch });
    return r.ok ? 200 : r.status;
  };
  assert.equal(status({ consent: null }), 403);
  assert.equal(status({ consent: '0' }), 403);
  assert.equal(status({ lang: 'ru-RU' }), 400);
  assert.equal(status({ lang: null }), 400);
  assert.equal(status({ contentType: 'text/html' }), 415);
  assert.equal(status({ contentLength: String(STT_MAX_BYTES + 1) }), 413);
  assert.equal(status({ contentLength: null }), 200, 'розмір перевіримо після читання');
});

test('розмір прочитаного тіла', () => {
  assert.equal(checkSttSize(480_044).ok, true);
  assert.equal(checkSttSize(10).ok, false);
  assert.equal(checkSttSize(STT_MAX_BYTES + 1).ok, false);
});

test('формат запису: MP4 з iPhone для розпізнавача — m4a', () => {
  assert.equal(sttAudioType('audio/mp4; codecs=mp4a.40.2'), 'audio/m4a');
  assert.equal(sttAudioType('audio/webm;codecs=opus'), 'audio/webm');
  assert.equal(sttAudioType('video/mp4'), null);
  assert.equal(sttAudioType(null), null);
});

test('відповідь розпізнавача: текст зі steps; тиша — порожньо; незнайома форма — збій, а не «нічого не почули»', () => {
  const body = { status: 'completed', steps: [{ type: 'model_output', content: [{ type: 'text', text: 'Dobar dan', annotations: [] }] }] };
  assert.equal(parseInteraction(body), 'Dobar dan');
  assert.equal(parseInteraction({ status: 'completed', steps: [{ type: 'model_output', content: [] }] }), '');
  assert.equal(parseInteraction({ status: 'completed' }), '');
  assert.equal(parseInteraction({ status: 'failed', steps: [] }), null);
  assert.equal(parseInteraction({ candidates: [] }), null);
  assert.equal(parseInteraction(null), null);
});

test('запасна модель: лише JSON з text', () => {
  assert.equal(parseFallback('{"text":"Hvala"}'), 'Hvala');
  assert.equal(parseFallback('{"text":""}'), '');
  assert.equal(parseFallback('Hvala'), null);
  assert.equal(parseFallback('null'), null);
  assert.equal(parseFallback('{"answer":"Hvala"}'), null);
});

test('текст для показу: помилки людини лишаються, кирилиця в хорватській — ні', () => {
  assert.equal(cleanTranscript(' „Ja sam  učiti\nhrvatski.” ', 'hr-HR'), 'Ja sam učiti hrvatski.');
  assert.equal(cleanTranscript('Добар дан', 'hr-HR'), '');
  assert.equal(cleanTranscript('Добрий день', 'uk-UA'), 'Добрий день');
  assert.equal(cleanTranscript('...', 'hr-HR'), '');
  assert.equal(cleanTranscript('a'.repeat(900), 'hr-HR').length, 500);
  assert.equal(cleanTranscript(undefined, 'hr-HR'), '');
});

test('тривалість WAV — із заголовка; не WAV — null', () => {
  assert.equal(wavDurationMs(new Uint8Array(encodeWav(new Float32Array(24_000), 16_000))), 1500);
  assert.equal(wavDurationMs(new Uint8Array(100)), null);
  assert.equal(wavDurationMs(new Uint8Array(3)), null);
});

test('повторна спроба тієї самої моделі — лише коли вона швидко відповіла «перевантажена»', () => {
  assert.equal(retrySameModel('http_503', 507), true);
  assert.equal(retrySameModel('http_503', 7066), false, 'людина вже довго чекає');
  assert.equal(retrySameModel('timeout', 100), false);
  assert.equal(retrySameModel('http_429', 100), false, 'ліміт повторна спроба лише витрачає');
  assert.equal(retrySameModel('http_400', 100), false);
});
