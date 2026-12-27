#!/usr/bin/env python3
"""
Картинки уроків з історією (public/lesson-images/): карти Європи, прапор Європи, глаголиця. Малюнки — власні.

Дані карт — Natural Earth (суспільне надбання), пакет npm world-atlas@2.0.2 (countries-50m.json); літери — Noto Sans Glagolitic (OFL).
  mkdir /tmp/atlas && cd /tmp/atlas && npm pack world-atlas@2.0.2 @fontsource/noto-sans-glagolitic@5 && (розпакувати .tgz)
  pip install shapely fonttools brotli
  python3 -B scripts/gen_lesson_maps.py /tmp/atlas/package/countries-50m.json <шрифт .woff2>

Кордони: Natural Earth показує фактичний контроль, тому Крим приєднуємо до України, а північ Кіпру — до Кіпру
(міжнародно визнані кордони). Без написів: на картах — запитання вправ.
"""
import json
import math
import sys
from pathlib import Path

from shapely.geometry import MultiPolygon, Point, Polygon, box
from shapely.ops import unary_union

OUT = Path(__file__).resolve().parent.parent / 'public' / 'lesson-images'
BLUE, LAND, SEA, EDGE, INK, YELLOW = '#1d4ed8', '#d6d3cb', '#eaf3fb', '#ffffff', '#1f2937', '#ffcc00'
FOUNDERS = {'Belgium': 'Belgija', 'France': 'Francuska', 'Italy': 'Italija', 'Luxembourg': 'Luksemburg', 'Netherlands': 'Nizozemska', 'Germany': 'Njemačka'}
MEMBERS = {*FOUNDERS, 'Austria', 'Bulgaria', 'Cyprus', 'Czechia', 'Denmark', 'Estonia', 'Finland', 'Greece', 'Croatia', 'Ireland', 'Latvia', 'Lithuania',
           'Hungary', 'Malta', 'Poland', 'Portugal', 'Romania', 'Slovakia', 'Slovenia', 'Spain', 'Sweden'}


def load(path: str) -> dict:
    topo = json.loads(Path(path).read_text(encoding='utf-8'))
    (sx, sy), (tx, ty) = topo['transform']['scale'], topo['transform']['translate']
    arcs = []
    for arc in topo['arcs']:
        x = y = 0
        pts = []
        for dx, dy in arc:
            x, y = x + dx, y + dy
            pts.append((x * sx + tx, y * sy + ty))
        arcs.append(pts)

    def ring(ids):
        pts = []
        for i in ids:
            a = arcs[i] if i >= 0 else arcs[~i][::-1]
            pts += a if not pts else a[1:]
        return pts

    out = {}
    for g in topo['objects']['countries']['geometries']:
        polys = [g['arcs']] if g['type'] == 'Polygon' else g.get('arcs', [])
        shapes = [Polygon(ring(p[0]), [ring(h) for h in p[1:]]).buffer(0) for p in polys]
        out[g['properties']['name']] = unary_union(shapes)
    crimea = [p for p in out['Russia'].geoms if p.contains(Point(34.2, 45.2))]
    if len(crimea) != 1:
        raise SystemExit(f'Крим: знайдено {len(crimea)} частин')
    out['Russia'] = MultiPolygon([p for p in out['Russia'].geoms if p is not crimea[0]])
    out['Ukraine'] = unary_union([out['Ukraine'], crimea[0]]).buffer(0.03).buffer(-0.03)
    out['Cyprus'] = unary_union([out['Cyprus'], out.pop('N. Cyprus')]).buffer(0.03).buffer(-0.03)
    return out


def project(lon: float, lat: float) -> tuple[float, float]:
    """Рівнокутна конічна (Ламберта), паралелі 40° і 60°, центр 15° сх. д."""
    r = math.radians
    f = lambda a: math.tan(math.pi / 4 + r(a) / 2)  # noqa: E731
    n = math.log(math.cos(r(40)) / math.cos(r(60))) / math.log(f(60) / f(40))
    c = math.cos(r(40)) * f(40) ** n / n
    rho = c / f(lat) ** n
    return rho * math.sin(n * r(lon - 15)), c / f(50) ** n - rho * math.cos(n * r(lon - 15))


def draw(countries: dict, blue: set, name: str, frame: tuple[float, float, float, float], width=960, height=640) -> None:
    x0, y0, x1, y1 = frame
    k = min(width / (x1 - x0), height / (y1 - y0))
    view = box(-6, -6, width + 6, height + 6)

    def xy(p):
        x, y = project(*p)
        return (x - (x0 + x1) / 2) * k + width / 2, height / 2 - (y - (y0 + y1) / 2) * k

    def path(shape) -> str:
        d = []
        for p in getattr(shape, 'geoms', [shape]):
            if p.is_empty or p.geom_type != 'Polygon':
                continue
            for r in (p.exterior, *p.interiors):
                pts = [f'{x:.0f} {y:.0f}' for x, y in r.coords[:-1]]
                pts = [a for i, a in enumerate(pts) if i == 0 or a != pts[i - 1]]
                if len(pts) > 2:
                    d.append('M' + 'L'.join(pts) + 'z')
        return ''.join(d)

    grey, members = [], []
    for country, shape in sorted(countries.items()):
        clip = shape.intersection(box(-40, 20, 100, 82))
        if clip.is_empty:
            continue
        flat = [Polygon([xy(p) for p in g.exterior.coords], [[xy(p) for p in h.coords] for h in g.interiors]).buffer(0)
                for g in getattr(clip, 'geoms', [clip]) if g.geom_type == 'Polygon']
        shape2 = unary_union(flat).intersection(view).simplify(0.9)
        if not shape2.is_empty and (d := path(shape2)):
            (members if country in blue else grey).append(d)
    save(name, width, height, f'<rect width="{width}" height="{height}" fill="{SEA}"/>'
         f'<g stroke="{EDGE}" stroke-width="1.5" stroke-linejoin="round"><path fill="{LAND}" d="{"".join(grey)}"/>'
         f'<path fill="{BLUE}" d="{"".join(members)}"/></g>')


def save(name: str, w: int, h: int, body: str) -> None:
    f = OUT / f'{name}.svg'
    f.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">{body}</svg>\n', encoding='utf-8')
    print(f'{f.name}: {f.stat().st_size / 1024:.1f} КБ')


def flag() -> None:
    """Прапор Європи за офіційним геометричним описом: 12 зірок колом, радіус кола — 1/3 висоти, зірки — 1/18."""
    w, h = 960, 640
    star = []
    for i in range(12):
        cx, cy = w / 2 + h / 3 * math.sin(i * math.pi / 6), h / 2 - h / 3 * math.cos(i * math.pi / 6)
        pts = []
        for j in range(10):
            r = h / 18 * (1 if j % 2 == 0 else math.sin(math.radians(18)) / math.sin(math.radians(54)))
            pts.append(f'{cx + r * math.sin(j * math.pi / 5):.1f} {cy - r * math.cos(j * math.pi / 5):.1f}')
        star.append('M' + 'L'.join(pts) + 'z')
    save('zastava-europe', w, h, f'<rect width="{w}" height="{h}" fill="#003399"/><path fill="{YELLOW}" d="{"".join(star)}"/>')


def glagolitic(font_path: str) -> None:
    """Вісім літер глаголиці (кутаста, хорватська; велика) з латинською відповідністю — без слів, щоб малюнок не підказував відповідь."""
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont
    font = TTFont(font_path)
    cmap, glyphs, upm = font.getBestCmap(), font.getGlyphSet(), font['head'].unitsPerEm
    letters = [('Ⰰ', 'a'), ('Ⰱ', 'b'), ('Ⰲ', 'v'), ('Ⰳ', 'g'), ('Ⰴ', 'd'), ('Ⰾ', 'l'), ('Ⰿ', 'm'), ('Ⱁ', 'o')]
    w, h, size, body = 960, 640, 150, []
    for i, (ch, lat) in enumerate(letters):
        x, y = 120 + (i % 4) * 240, 80 + (i // 4) * 280
        g, k = glyphs[cmap[ord(ch)]], size / upm
        pen = SVGPathPen(glyphs, ntos=lambda v: f'{v:.0f}')
        g.draw(TransformPen(pen, (k, 0, 0, -k, x - g.width * k / 2, y + 130)))
        body.append(f'<path fill="{INK}" d="{pen.getCommands()}"/><text x="{x}" y="{y + 205}">{lat}</text>')
    save('glagoljica', w, h, f'<rect width="{w}" height="{h}" fill="#f4ead7"/><g fill="#8a4b14" font-family="Georgia,serif" font-size="46" '
         f'text-anchor="middle">{"".join(body)}</g>')


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    data = load(sys.argv[1])
    draw(data, set(FOUNDERS), 'eu-1951', (-0.22, -0.215, 0.20, 0.10))
    draw(data, MEMBERS, 'eu-27', (-0.40, -0.265, 0.33, 0.385))
    flag()
    glagolitic(sys.argv[2])
