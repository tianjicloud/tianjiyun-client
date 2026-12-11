"""Generate the optional Android launcher icons from the Tianji SVG master."""

import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / 'android/app/src/main/res'
SOURCE = ROOT / 'assets_source/images/icon/tianjiyun-mark-v2.svg'
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
VARIANTS = {
    'midnight': ('#38E1FF', '#2F6BFF', ['#13203D', '#05070F']),
    'minimal_white': ('#1F6BFF', '#1F6BFF', ['#FFFFFF', '#FFFFFF']),
    'blue_white': ('#FFFFFF', '#FFFFFF', ['#2F6BFF', '#1A3FD1']),
    'aurora': ('#FFFFFF', '#FFFFFF', ['#7B5CFF', '#3D7BFF', '#22D3C5']),
    'warm_gold': ('#F8DC9A', '#C08A2E', ['#24242A', '#121215']),
}
PREVIEW_VARIANTS = {
    'default': ('#2BD4FF', '#1F5BFF', ['#F7F9FB']),
    **VARIANTS,
}
PREVIEW_NAMES = {
    'default': 'default',
    'midnight': 'midnight',
    'minimal_white': 'minimalWhite',
    'blue_white': 'blueWhite',
    'aurora': 'aurora',
    'warm_gold': 'warmGold',
}
PREVIEW_DIR = ROOT / 'assets/images/launcher_icons'


def run(*command):
    subprocess.run(command, check=True)


def render_svg(svg, path, size):
    path.write_text(svg)
    run('rsvg-convert', '-w', str(size), '-h', str(size), '-o', str(path.with_suffix('.png')), str(path))
    return path.with_suffix('.png')


def main():
    original = SOURCE.read_text()
    with tempfile.TemporaryDirectory() as directory:
        temporary = Path(directory)
        for name, (start, end, colors) in VARIANTS.items():
            mark_svg = original.replace('#2BD4FF', start).replace('#1F5BFF', end)
            mark = render_svg(mark_svg, temporary / f'{name}.svg', 1200)
            stops = ''.join(
                f'<stop offset="{index / (len(colors) - 1):.2f}" stop-color="{color}" />'
                for index, color in enumerate(colors)
            ) if len(colors) > 1 else f'<stop stop-color="{colors[0]}" />'
            background_svg = (
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">'
                f'<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">{stops}'
                '</linearGradient></defs><rect width="256" height="256" fill="url(#g)"/></svg>'
            )
            background = render_svg(background_svg, temporary / f'{name}_background.svg', 512)
            for density, scale in DENSITIES.items():
                size = round(108 * scale)
                width = round(size * 0.5)
                run('magick', str(mark), '-trim', '+repage', '-resize', f'{width}x{size}',
                    '-gravity', 'center', '-background', 'none', '-extent', f'{size}x{size}',
                    str(RES / f'drawable-{density}/ic_launcher_{name}_foreground.png'))
                legacy = round(48 * scale)
                mark_width = round(legacy * 0.66)
                base = temporary / f'{name}_{density}.png'
                run('magick', str(background), '-resize', f'{legacy}x{legacy}', str(base))
                run('magick', str(base), '(', str(mark), '-trim', '+repage', '-resize',
                    f'{mark_width}x{legacy}', ')', '-gravity', 'center', '-composite',
                    str(RES / f'mipmap-{density}/ic_launcher_{name}.webp'))
                run('magick', str(RES / f'mipmap-{density}/ic_launcher_{name}.webp'),
                    '(', '+clone', '-alpha', 'transparent', '-fill', 'white', '-draw',
                    f'circle {legacy / 2},{legacy / 2} {legacy / 2},0', ')',
                    '-compose', 'CopyOpacity', '-composite',
                    str(RES / f'mipmap-{density}/ic_launcher_{name}_round.webp'))
            (RES / 'drawable' / f'ic_launcher_{name}_background.xml').write_text(
                '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">'
                '<gradient android:type="linear" android:angle="135">'
                + ''.join(
                    f'<item android:offset="{index / (len(colors) - 1):.2f}" android:color="{color}" />'
                    for index, color in enumerate(colors)
                ) + '</gradient></shape>\n'
            )
            adaptive = (
                '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">'
                f'<background android:drawable="@drawable/ic_launcher_{name}_background"/>'
                f'<foreground android:drawable="@drawable/ic_launcher_{name}_foreground"/>'
                '</adaptive-icon>\n'
            )
            for suffix in ('', '_round'):
                (RES / 'mipmap-anydpi-v26' / f'ic_launcher_{name}{suffix}.xml').write_text(adaptive)

        PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
        for name, (start, end, colors) in PREVIEW_VARIANTS.items():
            mark_svg = original.replace('#2BD4FF', start).replace('#1F5BFF', end)
            mark = render_svg(mark_svg, temporary / f'{name}_preview.svg', 1200)
            stops = ''.join(
                f'<stop offset="{index / (len(colors) - 1):.2f}" stop-color="{color}" />'
                for index, color in enumerate(colors)
            ) if len(colors) > 1 else f'<stop stop-color="{colors[0]}" />'
            background_svg = (
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">'
                f'<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">{stops}'
                '</linearGradient></defs><rect width="256" height="256" fill="url(#g)"/></svg>'
            )
            background = render_svg(
                background_svg,
                temporary / f'{name}_preview_background.svg',
                512,
            )
            output = PREVIEW_DIR / f'{PREVIEW_NAMES[name]}.png'
            run(
                'magick', str(background), '-resize', '144x144',
                '(', str(mark), '-trim', '+repage', '-resize', '95x144', ')',
                '-gravity', 'center', '-composite', str(output),
            )


if __name__ == '__main__':
    main()
