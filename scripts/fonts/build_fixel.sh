#!/usr/bin/env bash
# Шрифт застосунку: Fixel Text (MacPaw, OFL 1.1) — змінна вага 400–700, лише потрібні літери й функції.
# Запуск (не частина збірки): bash scripts/fonts/build_fixel.sh <клон github.com/MacPaw/Fixel>
# Потрібно: pip install fonttools brotli. Результат — app/fonts/fixel-text.woff2 і ліцензія поруч.
set -euo pipefail
src="${1:?шлях до клону MacPaw/Fixel}"
out="$(cd "$(dirname "$0")/../.." && pwd)/app/fonts"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

# wdth 87.5 — «Text», wdth 100 — «Display» (для великих заголовків; другий файл поки не потрібен)
fonttools varLib.instancer "$src/fonts/variable/FixelVariable.ttf" wdth=87.5 wght=400:700 -o "$tmp/text.ttf" -q

# латиниця з хорватськими літерами, українська кирилиця, типографіка, стрілки; tnum — для tabular-nums
pyftsubset "$tmp/text.ttf" --flavor=woff2 --output-file="$out/fixel-text.woff2" \
  --layout-features='kern,liga,ccmp,locl,rvrn,tnum,lnum,pnum,case' \
  --unicodes='U+0020-007E,U+00A0-017F,U+01C4-01CC,U+0218-021B,U+02C6-02DD,U+0400-045F,U+0490-0491,U+2010-2026,U+2030,U+2032-203A,U+20AC,U+20B4,U+2116,U+2122,U+2190-2193,U+2202-2265'
cp "$src/OFL.txt" "$out/fixel-OFL.txt"

python3 - "$out/fixel-text.woff2" <<'PY'
import sys
from fontTools.ttLib import TTFont
f = TTFont(sys.argv[1])
have = f.getBestCmap()
ua, hr = 'абвгґдеєжзиіїйклмнопрстуфхцчшщьюя', 'abcčćdđefghijklmnoprsštuvzž'
need = ua + ua.upper() + hr + hr.upper() + '’«»„“”–—…·×≥≤−%°€0123456789'
missing = [c for c in need if ord(c) not in have]
assert not missing, f'немає літер: {missing}'
print('OK:', len(have), 'символів, вага', [(a.minValue, a.maxValue) for a in f['fvar'].axes])
PY
