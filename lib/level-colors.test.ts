/**
 * Кольори рівнів, успіху, помилки й AI (docs/DESIGN_SYSTEM.md §3.4): текст читається (контраст ≥ 4.5:1, §98),
 * а жоден рівень не має кольору помилки. До 2026-12-15 A0 і помилка були одного кольору.
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { LEVEL_CODES } from './levels.ts';

const ROOT = join(import.meta.dirname, '..');
const read = (path: string) => readFileSync(join(ROOT, path), 'utf8');
const globals = read('app/globals.css');
const palette = read('node_modules/tailwindcss/theme.css');

type Lab = [l: number, a: number, b: number];

/** Токен застосунку → колір палітри Tailwind (oklch) → OKLab. */
function token(name: string): Lab {
  const ref = globals.match(new RegExp(`--color-${name}:\\s*var\\(--color-([a-z]+-\\d+)\\)`))?.[1];
  assert.ok(ref, `немає токена --color-${name}`);
  const m = palette.match(new RegExp(`--color-${ref}:\\s*oklch\\(([\\d.]+)%\\s+([\\d.]+)\\s+([\\d.]+)\\)`));
  assert.ok(m, `немає кольору ${ref} у палітрі Tailwind`);
  const [l, c, h] = [Number(m[1]) / 100, Number(m[2]), (Number(m[3]) * Math.PI) / 180];
  return [l, c * Math.cos(h), c * Math.sin(h)];
}

/** Відносна яскравість (WCAG) з OKLab. */
function luminance([l, a, b]: Lab): number {
  const L = (l + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const M = (l - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const S = (l - 0.0894841775 * a - 1.291485548 * b) ** 3;
  const clamp = (x: number) => Math.min(1, Math.max(0, x));
  const red = clamp(4.0767416621 * L - 3.3077115913 * M + 0.2309699292 * S);
  const green = clamp(-1.2684380046 * L + 2.6097574011 * M - 0.3413193965 * S);
  const blue = clamp(-0.0041960863 * L - 0.7034186147 * M + 1.707614701 * S);
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
}

function contrast(x: Lab, y: Lab): number {
  const [hi, lo] = [luminance(x), luminance(y)].sort((p, q) => q - p);
  return (hi + 0.05) / (lo + 0.05);
}

const WHITE: Lab = [1, 0, 0];
const TEXT_MIN = 4.5;
const CONTROL_MIN = 3;
const LEVEL_TOKENS = LEVEL_CODES.map((code) => `level-${code.toLowerCase()}`);

test('рівні, успіх, помилка й AI: білий текст на кольорі та темний на світлому — контраст ≥ 4.5', () => {
  for (const name of [...LEVEL_TOKENS, 'success', 'danger', 'ai']) {
    const solid = contrast(token(name), WHITE);
    const soft = contrast(token(`${name}-ink`), token(`${name}-soft`));
    assert.ok(solid >= TEXT_MIN, `${name}: білий текст — ${solid.toFixed(2)}`);
    assert.ok(soft >= TEXT_MIN, `${name}: текст на світлому — ${soft.toFixed(2)}`);
  }
});

test('рамку поля вводу видно: контраст ≥ 3 до білого й до фону сторінки', () => {
  for (const [ground, lab] of [['surface', WHITE], ['canvas', token('canvas')]] as const) {
    const ratio = contrast(token('field'), lab);
    assert.ok(ratio >= CONTROL_MIN, `рамка поля на ${ground} — ${ratio.toFixed(2)}`);
  }
});

test('колір рівня не збігається з кольором помилки', () => {
  const danger = token('danger');
  for (const name of LEVEL_TOKENS) {
    const distance = Math.hypot(...token(name).map((v, i) => v - danger[i]));
    assert.ok(distance >= 0.05, `${name} майже як danger (відстань OKLab ${distance.toFixed(3)})`);
  }
});

test('чип AI не фарбується кольором рівня A1 (індиго)', () => {
  assert.doesNotMatch(read('components/ui/AiBadge.tsx'), /-(ai|level)-/);
});
