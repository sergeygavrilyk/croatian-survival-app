import { test } from 'node:test';
import assert from 'node:assert/strict';
import { exerciseReady } from './exercise-ready.ts';
import { EXERCISE_SAMPLES } from './exercise-samples.ts';
import { checkForm, parseFormTask } from './change-form.ts';
import { checkFix, parseFixTask } from './fix-error.ts';
import { checkLetter, parseLetterTask } from './letter.ts';
import { isExerciseType } from './lesson-flow.ts';
import { checkShortAnswer, parseListeningTask } from './listening.ts';

test('вправи із завданням без коректних даних пропускаємо, прості — завжди показуємо', () => {
  const ex = (exercise_type: string, task: unknown = null) => ({ exercise_type, question_text: 'x', correct_answer: 'x', task });
  for (const t of ['write_message', 'mediation', 'listening_dialogue', 'letter', 'fix_error', 'change_form']) assert.equal(exerciseReady(ex(t)), false, t);
  for (const t of ['multiple_choice', 'type_answer', 'listening', 'speaking']) assert.equal(exerciseReady(ex(t)), true, t);
});

test('зразки: справжній формат, а відповіді-приклади проходять власну перевірку', () => {
  for (const s of EXERCISE_SAMPLES) {
    assert.ok(isExerciseType(s.exercise_type) && exerciseReady(s), s.id);
    if (s.exercise_type === 'fix_error') {
      const t = parseFixTask(s.question_text, s.correct_answer, s.task)!;
      assert.equal(checkFix(t, t.right), 'exact', s.id);
      assert.equal(checkFix(t, t.wrong), 'wrong', s.id);
    }
    if (s.exercise_type === 'change_form') {
      const t = parseFormTask(s.question_text, s.correct_answer, s.task)!;
      assert.deepEqual([checkForm(t, t.right), checkForm(t, t.base)], ['exact', 'wrong'], s.id);
    }
    if (s.exercise_type === 'letter') {
      const t = parseLetterTask(s.task)!;
      const check = checkLetter(t, t.steps.map((x) => x.example));
      assert.deepEqual([check.correct, check.diacritics], [true, []], s.id);
    }
    if (s.exercise_type === 'listening_dialogue')
      for (const q of parseListeningTask(s.task)!.questions) {
        assert.ok(q.answer_turn !== undefined && q.answer_hr, `${s.id}: місце відповіді — ${q.q_ua}`);
        if (q.kind === 'short') assert.ok(checkShortAnswer(q.answer_text, q) && checkShortAnswer(q.answer_hr, q), q.q_ua);
      }
  }
});
