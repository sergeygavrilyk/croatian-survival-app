#!/usr/bin/env python3
"""Іконки застосунку з талісмана Šime (public/mascot/sime.svg) на синьому тлі (primary, blue-600).

Запуск з кореня репозиторію: pip install cairosvg pillow && python3 scripts/icons/gen_app_icons.py
  app/apple-icon.png          180  iPhone (Next.js сам додає <link rel="apple-touch-icon">)
  app/favicon.ico             16/32/48  вкладка браузера
  public/icons/app-*.png      192, 512  Android і комп'ютер (manifest.json, purpose any)
  public/icons/app-maskable-* 192, 512  Android обрізає під свою форму: малюнок — у безпечному колі 80 %
Тло непрозоре: на прозорому iPhone малює чорне.
"""
import io
import re
from pathlib import Path

import cairosvg
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BLUE = '#2563eb'


def mascot() -> str:
    svg = (ROOT / 'public/mascot/sime.svg').read_text(encoding='utf-8')
    svg = re.sub(r'<metadata>.*?</metadata>', '', svg, flags=re.S)
    return re.search(r'<svg[^>]*>(.*)</svg>', svg, re.S).group(1)


def render(size: int, scale: float, cy: float) -> Image.Image:
    svg = (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
        f'<rect width="512" height="512" fill="{BLUE}"/>'
        f'<g transform="translate(256 {cy}) scale({scale}) translate(-100 -97)">{mascot()}</g></svg>'
    )
    png = cairosvg.svg2png(bytestring=svg.encode(), output_width=size, output_height=size)
    return Image.open(io.BytesIO(png)).convert('RGB')


def main() -> None:
    full = (2.95, 290)
    safe = (2.3, 278)
    render(180, *full).save(ROOT / 'app/apple-icon.png')
    for size in (192, 512):
        render(size, *full).save(ROOT / f'public/icons/app-{size}.png')
        render(size, *safe).save(ROOT / f'public/icons/app-maskable-{size}.png')
    sizes = [16, 32, 48]
    icons = [render(s, *full).convert('RGBA') for s in sizes]
    icons[-1].save(ROOT / 'app/favicon.ico', sizes=[(s, s) for s in sizes], append_images=icons[:-1])


if __name__ == '__main__':
    main()
