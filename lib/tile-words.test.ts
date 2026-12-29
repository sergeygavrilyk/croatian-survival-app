import test from 'node:test';
import assert from 'node:assert/strict';
import { sameTiles } from './sentence.ts';
import { tileWords } from './tile-words.ts';

const tiles = (sentence: string) => tileWords(sentence.split(' ')).join(' ');

test('плитки: початок речення з малої, без розділових знаків, скільки б речень не було', () => {
  assert.equal(tiles('Imate li popust za studente?'), 'imate li popust za studente');
  assert.equal(tiles('Dobro, hvala. A ti?'), 'dobro hvala a ti');
  assert.equal(tiles('Hrvatski je težak.'), 'hrvatski je težak');
});

test('плитки: порядок слів у списку не важить', () => {
  assert.deepEqual(tileWords(['Zagrebu.', 'u', 'Živim']), ['Zagrebu', 'u', 'živim']);
});

test('плитки: власні назви, ввічливе Vi, скорочення й дати лишаються як є', () => {
  assert.equal(tiles('Vukovar leži na Dunavu.'), 'Vukovar leži na Dunavu');
  assert.equal(tiles('Hrvatska je u Europi.'), 'Hrvatska je u Europi');
  assert.equal(tiles('Šaljem Vam ponudu.'), 'šaljem Vam ponudu');
  assert.equal(tiles('Unesite PIN i OIB!'), 'unesite PIN i OIB');
  assert.equal(tiles('Vrijedi do 2030. godine.'), 'vrijedi do 2030. godine');
  assert.equal(tiles('Darja Petrenko. Možemo li doći u subotu?'), 'Darja Petrenko možemo li doći u subotu');
});

test('плитки: незнайому назву не псуємо — тоді лишаються всі великі літери', () => {
  assert.equal(tiles('Idem u Gospić.'), 'idem u Gospić');
  assert.equal(tiles('Živim u Glini.'), 'Živim u Glini');
});

test('плитки: слова ті самі — перевірка відповіді не змінюється', () => {
  for (const s of ['Jesi li vidjela kip Grgura Ninskog?', '„Draga Olena“, piše Marko.', 'Zadnje slovo je L, a ne R.']) assert.ok(sameTiles(tiles(s), s), s);
  assert.deepEqual(tileWords([]), []);
  assert.deepEqual(tileWords(['!']), ['!']);
});
