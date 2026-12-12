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
ACCEPT_DIR = ROOT / 'build/_tmp/accept'

# The 108dp adaptive layer shows only its middle 72dp, so a 0.38 * 108 width
# is 57% of what a launcher draws. That width's whole bounding box (the mark
# is 0.725 as tall as it is wide) has a diagonal of 51dp, inside the 66dp
# safe circle with about 7.6dp to spare.
ADAPTIVE_WIDTH = 0.38
# The legacy icon shows the whole square: 0.57 of 48dp reads the same as the
# adaptive mark in its 72dp visible area.
LEGACY_WIDTH = 0.57
PREVIEW_WIDTH = 0.57
LEGACY_CORNER = 0.22
MASK_IMAGE = ACCEPT_DIR / 'batch9-icons-masks.png'


def run(*command):
    subprocess.run(command, check=True)


def render_svg(svg, path, size):
    path.write_text(svg)
    run('rsvg-convert', '-w', str(size), '-h', str(size), '-o', str(path.with_suffix('.png')), str(path))
    return path.with_suffix('.png')


def gradient_svg(colors):
    stops = ''.join(
        f'<stop offset="{index / (len(colors) - 1):.2f}" stop-color="{color}" />'
        for index, color in enumerate(colors)
    ) if len(colors) > 1 else f'<stop stop-color="{colors[0]}" />'
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">'
        f'<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">{stops}'
        '</linearGradient></defs><rect width="256" height="256" fill="url(#g)"/></svg>'
    )


def mark_layer(mark, width):
    output = mark.with_suffix('.fitted.png')
    run('magick', str(mark), '-trim', '+repage', '-resize', f'{width}x', str(output))
    return output


def monochrome_layer(mark, width):
    output = mark.with_suffix('.mono.png')
    run(
        'magick', str(mark), '-trim', '+repage', '-resize', f'{width}x',
        '-fill', 'white', '-colorize', '100', str(output),
    )
    return output


def center_layer(layer, size):
    output = layer.with_suffix('.canvas.png')
    run(
        'magick', str(layer), '-gravity', 'center', '-background', 'none',
        '-extent', f'{size}x{size}', str(output),
    )
    return output


def clipped(image, size, shape, radius=0):
    output = image.with_suffix(f'.{shape}.png')
    if shape == 'circle':
        draw = f'circle {size / 2},{size / 2} {size / 2},0'
    elif shape == 'teardrop':
        half = size / 2
        path = (
            f'M {half},2 C {size * 0.74},{size * 0.20} {size - 2},{size * 0.42} '
            f'{size - 2},{size * 0.66} C {size - 2},{size * 0.86} {size * 0.73},{size - 2} '
            f'{half},{size - 2} C {size * 0.27},{size - 2} {2},{size * 0.86} '
            f'2,{size * 0.66} C 2,{size * 0.42} {size * 0.26},{size * 0.20} {half},2 Z'
        )
        draw = f'path "{path}"'
    else:
        draw = f'roundrectangle 0,0,{size - 1},{size - 1},{radius},{radius}'
    run(
        'magick', str(image),
        '(', '-size', f'{size}x{size}', 'xc:none', '-fill', 'white',
        '-draw', draw, ')',
        '-alpha', 'set', '-compose', 'DstIn', '-composite', str(output),
    )
    return output


def adaptive_xml(name):
    return (
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">'
        f'<background android:drawable="@drawable/ic_launcher_{name}_background"/>'
        f'<foreground android:drawable="@drawable/ic_launcher_{name}_foreground"/>'
        f'<monochrome android:drawable="@drawable/ic_launcher_{name}_monochrome"/>'
        '</adaptive-icon>\n'
    )


def icon_source(original, start, end, path):
    return render_svg(original.replace('#2BD4FF', start).replace('#1F5BFF', end), path, 1200)


def main():
    original = SOURCE.read_text()
    with tempfile.TemporaryDirectory() as directory:
        temporary = Path(directory)
        for name, (start, end, colors) in VARIANTS.items():
            mark = icon_source(original, start, end, temporary / f'{name}.svg')
            background = render_svg(
                gradient_svg(colors), temporary / f'{name}_background.svg', 512,
            )
            for density, scale in DENSITIES.items():
                adaptive = round(108 * scale)
                foreground = center_layer(
                    mark_layer(mark, round(adaptive * ADAPTIVE_WIDTH)), adaptive,
                )
                run(
                    'magick', str(foreground),
                    str(RES / f'drawable-{density}/ic_launcher_{name}_foreground.png'),
                )
                monochrome = center_layer(
                    monochrome_layer(
                        mark, round(adaptive * ADAPTIVE_WIDTH),
                    ),
                    adaptive,
                )
                run(
                    'magick', str(monochrome),
                    str(RES / f'drawable-{density}/ic_launcher_{name}_monochrome.png'),
                )

                legacy = round(48 * scale)
                fitted = mark_layer(mark, round(legacy * LEGACY_WIDTH))
                full = temporary / f'{name}_{density}_full.png'
                run(
                    'magick', str(background), '-resize', f'{legacy}x{legacy}',
                    str(temporary / f'{name}_{density}_background.png'),
                )
                run(
                    'magick', str(temporary / f'{name}_{density}_background.png'),
                    str(fitted), '-gravity', 'center', '-composite', str(full),
                )
                radius = round(legacy * LEGACY_CORNER)
                rounded = clipped(full, legacy, 'square', radius)
                run(
                    'magick', str(rounded),
                    str(RES / f'mipmap-{density}/ic_launcher_{name}.png'),
                )
                run(
                    'magick', str(full),
                    '(', '-size', f'{legacy}x{legacy}', 'xc:none',
                    '-fill', 'white', '-draw',
                    f'circle {legacy / 2},{legacy / 2} {legacy / 2},0', ')',
                    '-alpha', 'set', '-compose', 'DstIn', '-composite',
                    str(RES / f'mipmap-{density}/ic_launcher_{name}_round.png'),
                )
                for stale in (
                    RES / f'mipmap-{density}/ic_launcher_{name}.webp',
                    RES / f'mipmap-{density}/ic_launcher_{name}_round.webp',
                ):
                    if stale.exists():
                        stale.unlink()

            (RES / 'drawable' / f'ic_launcher_{name}_background.xml').write_text(
                '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">'
                '<gradient android:type="linear" android:angle="135">'
                + ''.join(
                    f'<item android:offset="{index / (len(colors) - 1):.2f}" android:color="{color}" />'
                    for index, color in enumerate(colors)
                ) + '</gradient></shape>\n'
            )
            for suffix in ('', '_round'):
                (RES / 'mipmap-anydpi-v26' / f'ic_launcher_{name}{suffix}.xml').write_text(
                    adaptive_xml(name),
                )

        PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
        previews = {}
        for name, (start, end, colors) in PREVIEW_VARIANTS.items():
            mark = icon_source(original, start, end, temporary / f'{name}_preview.svg')
            background = render_svg(
                gradient_svg(colors), temporary / f'{name}_preview_background.svg', 512,
            )
            fitted = mark_layer(mark, round(144 * PREVIEW_WIDTH))
            output = PREVIEW_DIR / f'{PREVIEW_NAMES[name]}.png'
            run(
                'magick', str(background), '-resize', '144x144', str(fitted),
                '-gravity', 'center', '-composite', str(output),
            )
            previews[name] = output

        ACCEPT_DIR.mkdir(parents=True, exist_ok=True)
        tiles = []
        for name in PREVIEW_VARIANTS:
            foreground = RES / f'drawable-xxxhdpi/ic_launcher_{name}_foreground.png'
            if name == 'default':
                foreground = RES / 'drawable-xxxhdpi/ic_launcher_foreground.png'
            tile = temporary / f'{name}_tile.png'
            if name == 'default':
                run('magick', '-size', '432x432', 'xc:#F7F9FB',
                    str(RES / 'drawable-xxxhdpi/ic_launcher_foreground.png'),
                    '-gravity', 'center', '-composite', str(tile))
            else:
                run(
                    'magick', str(RES / f'drawable-xxxhdpi/ic_launcher_{name}_foreground.png'),
                    str(temporary / f'{name}_foreground.png'),
                )
                run(
                    'magick', str(RES / f'mipmap-xxxhdpi/ic_launcher_{name}.png'),
                    '-resize', '432x432', str(temporary / f'{name}_background.png'),
                )
                run(
                    'magick', str(temporary / f'{name}_background.png'),
                    str(temporary / f'{name}_foreground.png'),
                    '-gravity', 'center', '-composite', str(tile),
                )
            masks = {
                'circle': clipped(tile, 432, 'circle'),
                'squircle': clipped(tile, 432, 'square', 118),
                'rounded': clipped(tile, 432, 'square', 86),
                'teardrop': clipped(tile, 432, 'teardrop'),
            }
            for mask, path in masks.items():
                run('magick', str(path), '-resize', '160x160',
                    str(temporary / f'{name}_{mask}.png'))
            mono = RES / f'drawable-xxxhdpi/ic_launcher_{name}_monochrome.png'
            if name == 'default':
                mono = RES / 'drawable-xxxhdpi/ic_launcher_monochrome.png'
            run(
                'magick', '-size', '432x432', 'xc:#E8EEF7', str(mono),
                '-gravity', 'center', '-composite',
                str(temporary / 'mono_theme.png'),
            )
            monoTile = clipped(temporary / 'mono_theme.png', 432, 'circle')
            run('magick', str(monoTile), '-resize', '160x160',
                str(temporary / f'{name}_monochrome.png'))
            run('magick', str(previews[name]), '-resize', '160x160',
                str(temporary / f'{name}_preview.png'))
            tiles.append(name)

        columns = ['preview', 'circle', 'squircle', 'rounded', 'teardrop', 'monochrome']
        montage = ['magick', 'montage']
        for name in tiles:
            for column in columns:
                montage.extend([
                    '-label', f'{name} / {column}',
                    str(temporary / f'{name}_{column}.png'),
                ])
        montage.extend(['-tile', f'{len(columns)}x', '-geometry', '160x180+10+10',
                        '-background', '#F2F5FA', str(MASK_IMAGE)])
        run(*montage)


if __name__ == '__main__':
    main()
