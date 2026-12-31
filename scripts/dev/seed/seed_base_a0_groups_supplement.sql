-- Лише для локальної копії бази: у робочій базі це прикметники, а старі сиди записали їх іменниками.
-- Потрібно пакету 20270107_1_base_a0_groups.sql (шукає слово разом із частиною мови).
update public.lexemes set part_of_speech = 'adjective', forms = '{"f": "prljava", "n": "prljavo", "plural": "prljavi"}'::jsonb
 where lemma = 'prljav' and part_of_speech = 'noun';
update public.lexemes set part_of_speech = 'adjective', forms = '{"f": "spora", "n": "sporo", "plural": "spori"}'::jsonb
 where lemma = 'spor' and part_of_speech = 'noun';
update public.lexemes set part_of_speech = 'adjective', forms = forms - 'gender' where lemma in ('čist', 'brz', 'težak') and part_of_speech = 'noun';
