/**
 * Слова для плиток («Прослухайте і складіть», «Складіть» у перевірках рівня, «Помилки»): велика літера й крапка видавали
 * перше й останнє слово. Сервер готує плитки до показу; відповідь порівнюємо без регістру й розділових знаків, тож перевірка
 * не змінюється. В уроках «Складіть» плитки приходять готовими з бази (lib/sentence.ts). Тести — tile-words.test.ts.
 */

/** Власні назви, які в наших реченнях пишуться з великої й посередині. Відмінки — закінченням; прикметники (*hrvatski*) — ні. */
const COUNTRY = '(?:Hrvat|Njemač|Polj|Češ|Slovač|Francu|Španjol|Engle|Mađar|Šved|Švicar|Fin|Norveš|Dan|Nizozem|Ir|Tur|Grč|Rumunj|Bugar)(?:s?k)(?:a|e|u|oj|om)';
const PLACE =
  '(?:Zagreb|Split|Zadar|Zadr|Osijek|Dubrovnik|Šibenik|Vukovar|Motovun|Varaždin|Karlov[ac]*|Kijev|Lviv|Lavov|Hark[io]v|Odes|Dnipr|Beč|Berlin|London|Pariz|Rim|Varšav|Europ|Ukrajin|Slavonij|Dalmacij|Istr|Zagorj|Zagork|Jadran|Dunav|Plitvi|Italij|Austrij|Slovenij|Srbij|Belgij|Portugal|Amerik|Kanad|Alp|Karpat|Krapin|Uskrs|Božić)\\p{Ll}*';
const PERSON = '(?:Darj|Daš|Marko|Mark[au]|Ivan|Ann?|Petr|Marij|Josip|Tomislav|Stjepan|Olen|Oksan|Nikol|Tin|Grgur|Iv|Le)(?:a|e|i|o|u|om|em)?';
const OTHER = 'Rijeka|Rijeci|Pula|Puli|Lika|Lici|Hvar|Brač|Krk|Nin|Ninsk\\p{Ll}+|Sljeme|Sljemenu|Platku|Horvat|\\p{Lu}\\p{Ll}+(?:enko|ić)|Wi-Fi|Unij\\p{Ll}+|Hrvat(?:i|a|u|e|om|ima|ic\\p{Ll}+)?|Vi|Vas|Vam|Vama|Vaš\\p{Ll}*|\\p{Lu}[\\p{Lu}\\d-]+\\p{Ll}*|\\p{Lu}\\d+';
const NAME = new RegExp(`^(?:${COUNTRY}|${PLACE}|${PERSON}|${OTHER})$`, 'u');

const EDGES = /^[„"«(]+|[.,!?;:…"“”»)]+$/gu;
const ENDS = /[.!?…]["“”»)]*$/u;
const ORDINAL = /^\d+\.$/;
const CAPITAL = /^\p{Lu}/u;

/**
 * Плитки без підказок, у тому самому порядку. Початок речення — з малої; власна назва — з великої. Незнайомих слів з великої
 * більше, ніж речень, — серед них є назва, якої ми не знаємо: тоді всі лишаємо, бо підказка краща за помилку в написанні.
 */
export function tileWords(words: readonly string[]): string[] {
  const bare = words.map((w) => (ORDINAL.test(w) ? w : w.replace(EDGES, '') || w));
  const sentences = Math.max(1, words.filter((w) => ENDS.test(w) && !ORDINAL.test(w)).length);
  const starts = bare.filter((w) => CAPITAL.test(w) && !NAME.test(w));
  if (starts.length > sentences) return bare;
  return bare.map((w) => (CAPITAL.test(w) && !NAME.test(w) ? w[0].toLowerCase() + w.slice(1) : w));
}
