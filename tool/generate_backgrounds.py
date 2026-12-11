"""Draw the 天机云 app backgrounds: vector sources under assets_source, JPEGs under assets.

They share the splash screen's language (orbits, a soft glow, stars) and are square so
`BoxFit.cover` keeps the centre on both a portrait phone and a landscape window. Needs
rsvg-convert and ImageMagick's magick on PATH:

    python3 tool/generate_backgrounds.py
"""

import random
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'assets_source/images/backgrounds'
OUTPUT = ROOT / 'assets/images/backgrounds'
SIZE = 2400


def stars(seed, count, color, opacity=(0.25, 0.8), radius=(1.2, 3.2)):
    rng = random.Random(seed)
    return ''.join(
        f'<circle cx="{rng.uniform(0, SIZE):.0f}" cy="{rng.uniform(0, SIZE):.0f}" '
        f'r="{rng.uniform(*radius):.1f}" fill="{color}" '
        f'opacity="{rng.uniform(*opacity):.2f}"/>'
        for _ in range(count)
    )


def glow(cx, cy, rx, ry, color, opacity, rotation=0):
    return (
        f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{color}" '
        f'opacity="{opacity}" transform="rotate({rotation} {cx} {cy})" filter="url(#soft)"/>'
    )


def orbits(color, opacity, tilt=-14):
    c = SIZE / 2
    return ''.join(
        f'<ellipse cx="{c}" cy="{c}" rx="{rx}" ry="{rx * 0.36:.0f}" fill="none" '
        f'stroke="{color}" stroke-opacity="{opacity * fade:.2f}" stroke-width="2.4" '
        f'transform="rotate({tilt} {c} {c})"/>'
        for rx, fade in [(620, 1), (900, 0.75), (1180, 0.5)]
    )


def radial(a, b):
    return (
        '<radialGradient id="g" cx="50%" cy="45%" r="70%">'
        f'<stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/>'
        '</radialGradient>'
    )


def linear(stops, x2=1, y2=1):
    return (
        f'<linearGradient id="g" x1="0" y1="0" x2="{x2}" y2="{y2}">'
        + ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
        + '</linearGradient>'
    )


BACKGROUNDS = {
    'starfield': (
        radial('#16284A', '#05070D'),
        glow(1200, 1080, 700, 520, '#2F6BFF', 0.45)
        + orbits('#7FA6FF', 0.32)
        + stars(1, 260, '#CFE0FF'),
    ),
    'aurora': (
        linear([(0, '#1A1446'), (1, '#06131F')]),
        glow(700, 900, 900, 380, '#7B5CFF', 0.75, -18)
        + glow(1500, 1250, 950, 360, '#22D3C5', 0.6, -18)
        + glow(1200, 1050, 700, 300, '#3D7BFF', 0.6, -18)
        + stars(2, 120, '#E6F0FF', (0.2, 0.6)),
    ),
    'mist': (
        radial('#FFFFFF', '#E3EBF6'),
        glow(800, 800, 800, 520, '#CFE4FF', 0.8)
        + glow(1650, 1500, 760, 520, '#E4DCFF', 0.55)
        + glow(1300, 1900, 700, 380, '#D4F2F0', 0.5),
    ),
    'gold': (
        radial('#2A2418', '#0E0D10'),
        glow(1250, 1050, 640, 460, '#C08A2E', 0.55)
        + orbits('#E8C27A', 0.28, -12)
        + stars(4, 140, '#F6DFA8', (0.2, 0.6)),
    ),
    'halo': (
        radial('#FFFFFF', '#EAF0F7'),
        glow(1200, 1150, 620, 620, '#9FD8FF', 0.55)
        + orbits('#7C93C9', 0.25, 0)
        + stars(5, 80, '#9DB0D6', (0.2, 0.45)),
    ),
    'dusk': (
        linear([(0, '#1C2254'), (0.6, '#4A2E6E'), (1, '#B4577A')], 0.3, 1),
        glow(1700, 1900, 900, 500, '#F08A6B', 0.45)
        + glow(700, 700, 700, 500, '#3D3FA8', 0.5)
        + stars(6, 180, '#FFE6EE', (0.2, 0.7)),
    ),
}


def main():
    SOURCE.mkdir(parents=True, exist_ok=True)
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for name, (gradient, body) in BACKGROUNDS.items():
        svg = (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {SIZE} {SIZE}" '
            f'width="{SIZE}" height="{SIZE}"><defs>'
            '<filter id="soft" x="-50%" y="-50%" width="200%" height="200%">'
            '<feGaussianBlur stdDeviation="170"/></filter>'
            f'{gradient}</defs><rect width="{SIZE}" height="{SIZE}" fill="url(#g)"/>'
            f'{body}</svg>'
        )
        source = SOURCE / f'{name}.svg'
        source.write_text(svg)
        with tempfile.TemporaryDirectory() as tmp:
            png = Path(tmp) / 'bg.png'
            subprocess.run(['rsvg-convert', str(source), '-o', str(png)], check=True)
            subprocess.run(
                ['magick', str(png), '-quality', '86', str(OUTPUT / f'{name}.jpg')],
                check=True,
            )


if __name__ == '__main__':
    main()
