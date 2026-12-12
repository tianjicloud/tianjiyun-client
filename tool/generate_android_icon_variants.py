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
ALL_VARIANTS = {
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

# The 108dp adaptive layer shows only its middle 72dp, so a 0.38 * 108 long
# edge is 57% of what a launcher draws. The mark is 0.725 as tall as it is
# wide, so the whole bounding box's diagonal is about 51dp, inside the 66dp
# safe circle with about 7.6dp to spare.
ADAPTIVE_WIDTH = 0.38
# The legacy icon shows the whole 48dp square: 0.57 reads the same.
LEGACY_WIDTH = 0.57
PREVIEW_WIDTH = 0.57
LEGACY_CORNER = 0.22
MASK_IMAGE = ACCEPT_DIR / 'icon-bg-masks.png'


def run(*command):
    subprocess.run(command, check=True)


def render_svg(svg, path, width):
    path.write_text(svg)
    # Only the width is pinned: -h together with -w stretches the viewBox.
    run('rsvg-convert', '-w', str(width), '-o', str(path.with_suffix('.png')), str(path))
    output = path.with_suffix('.png')
    # rsvg writes a white-only drawing as a grayscale PNG, which makes every
    # later composite gray; keep every layer in sRGB with a real alpha channel.
    run('magick', str(output), '-colorspace', 'sRGB',
        '-define', 'png:color-type=6', str(output))
    return output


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


def fit_mark(mark, long_edge):
    output = mark.with_suffix('.fitted.png')
    run(
        'magick', str(mark), '-trim', '+repage',
        '-resize', f'{long_edge}x{long_edge}',
        '-define', 'png:color-type=6', str(output),
    )
    return output


def monochrome_layer(mark, long_edge):
    output = mark.with_suffix('.mono.png')
    run(
        'magick', str(mark), '-trim', '+repage',
        '-resize', f'{long_edge}x{long_edge}',
        '-fill', 'white', '-colorize', '100',
        '-define', 'png:color-type=6', str(output),
    )
    return output


def center_layer(layer, size):
    output = layer.with_suffix('.canvas.png')
    run(
        'magick', '-size', f'{size}x{size}', 'xc:none', str(layer),
        '-gravity', 'center', '-composite',
        '-define', 'png:color-type=6', str(output),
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
        '-alpha', 'set', '-compose', 'DstIn', '-composite',
        '-define', 'png:color-type=6', str(output),
    )
    return output


def background_name(name):
    return 'ic_launcher_background' if name == 'default' else f'ic_launcher_{name}_background'


def background_path(name, density):
    return RES / f'drawable-{density}' / f'{background_name(name)}.png'


def adaptive_xml(name):
    # Only the default icon carries a monochrome layer: with themed icons on,
    # the launcher draws that layer in its own colours, so a colour the user
    # picked (blue, gold...) would turn into the launcher's theme instead.
    if name == 'default':
        foreground = 'ic_launcher_foreground'
        monochrome = '<monochrome android:drawable="@drawable/ic_launcher_monochrome"/>'
    else:
        foreground = f'ic_launcher_{name}_foreground'
        monochrome = ''
    return (
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">'
        f'<background android:drawable="@drawable/{background_name(name)}"/>'
        f'<foreground android:drawable="@drawable/{foreground}"/>'
        f'{monochrome}'
        '</adaptive-icon>\n'
    )


def icon_source(original, start, end, path):
    return render_svg(original.replace('#2BD4FF', start).replace('#1F5BFF', end), path, 1200)


def foreground_path(name, density):
    file = 'ic_launcher_foreground.png' if name == 'default' else f'ic_launcher_{name}_foreground.png'
    return RES / f'drawable-{density}' / file


def monochrome_path(name, density):
    file = 'ic_launcher_monochrome.png' if name == 'default' else f'ic_launcher_{name}_monochrome.png'
    return RES / f'drawable-{density}' / file


def main():
    original = SOURCE.read_text()
    with tempfile.TemporaryDirectory() as directory:
        temporary = Path(directory)
        marks = {}
        for name, (start, end, colors) in ALL_VARIANTS.items():
            marks[name] = icon_source(original, start, end, temporary / f'{name}.svg')
            background = render_svg(
                gradient_svg(colors), temporary / f'{name}_adaptive_background.svg', 512,
            )
            for density, scale in DENSITIES.items():
                adaptive = round(108 * scale)
                # The adaptive background is the same SVG gradient the preview
                # renders: Android's drawable <gradient android:angle="135">
                # runs from the bottom-right corner instead of the top-left.
                run('magick', str(background), '-resize', f'{adaptive}x{adaptive}',
                    '-colorspace', 'sRGB', '-define', 'png:color-type=6',
                    str(background_path(name, density)))
                foreground = center_layer(
                    fit_mark(marks[name], round(adaptive * ADAPTIVE_WIDTH)),
                    adaptive,
                )
                run('magick', str(foreground), str(foreground_path(name, density)))
                if name == 'default':
                    monochrome = center_layer(
                        monochrome_layer(marks[name], round(adaptive * ADAPTIVE_WIDTH)),
                        adaptive,
                    )
                    run('magick', str(monochrome), str(monochrome_path(name, density)))
                else:
                    monochrome_path(name, density).unlink(missing_ok=True)

        for name, (start, end, colors) in VARIANTS.items():
            mark = marks[name]
            background = render_svg(
                gradient_svg(colors), temporary / f'{name}_background.svg', 512,
            )
            for density, scale in DENSITIES.items():
                legacy = round(48 * scale)
                fitted = fit_mark(mark, round(legacy * LEGACY_WIDTH))
                background_image = temporary / f'{name}_{density}_background.png'
                run('magick', str(background), '-resize', f'{legacy}x{legacy}',
                    '-colorspace', 'sRGB', '-define', 'png:color-type=6',
                    str(background_image))
                full = temporary / f'{name}_{density}_full.png'
                run(
                    'magick', str(background_image), str(fitted),
                    '-gravity', 'center', '-composite',
                    '-define', 'png:color-type=6', str(full),
                )
                radius = round(legacy * LEGACY_CORNER)
                rounded = clipped(full, legacy, 'square', radius)
                run('magick', str(rounded), '-define', 'png:color-type=6',
                    str(RES / f'mipmap-{density}/ic_launcher_{name}.png'))
                run(
                    'magick', str(full),
                    '(', '-size', f'{legacy}x{legacy}', 'xc:none',
                    '-fill', 'white', '-draw',
                    f'circle {legacy / 2},{legacy / 2} {legacy / 2},0', ')',
                    '-alpha', 'set', '-compose', 'DstIn', '-composite',
                    '-define', 'png:color-type=6',
                    str(RES / f'mipmap-{density}/ic_launcher_{name}_round.png'),
                )
                for stale in (
                    RES / f'mipmap-{density}/ic_launcher_{name}.webp',
                    RES / f'mipmap-{density}/ic_launcher_{name}_round.webp',
                ):
                    if stale.exists():
                        stale.unlink()

            (RES / 'drawable' / f'ic_launcher_{name}_background.xml').unlink(
                missing_ok=True,
            )

        for name in ALL_VARIANTS:
            icon = 'ic_launcher' if name == 'default' else f'ic_launcher_{name}'
            for suffix in ('', '_round'):
                (RES / 'mipmap-anydpi-v26' / f'{icon}{suffix}.xml').write_text(
                    adaptive_xml(name),
                )

        PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
        previews = {}
        for name, (start, end, colors) in ALL_VARIANTS.items():
            background = render_svg(
                gradient_svg(colors), temporary / f'{name}_preview_background.svg', 512,
            )
            fitted = fit_mark(marks[name], round(144 * PREVIEW_WIDTH))
            output = PREVIEW_DIR / f'{PREVIEW_NAMES[name]}.png'
            run(
                'magick', str(background), '-resize', '144x144',
                '-colorspace', 'sRGB', str(fitted),
                '-gravity', 'center', '-composite',
                '-define', 'png:color-type=6', str(output),
            )
            previews[name] = output

        ACCEPT_DIR.mkdir(parents=True, exist_ok=True)
        tiles = []
        visible = 288
        for name in ALL_VARIANTS:
            # Composite the background bitmap the launchers actually ship, so
            # a wrong gradient direction shows up here instead of on a phone.
            background = background_path(name, 'xxxhdpi')
            full = temporary / f'{name}_adaptive.png'
            run(
                'magick', str(background), str(foreground_path(name, 'xxxhdpi')),
                '-gravity', 'center', '-composite', str(full),
            )
            window = temporary / f'{name}_window.png'
            run('magick', str(full), '-gravity', 'center',
                '-crop', f'{visible}x{visible}+0+0', '+repage', str(window))
            masks = {
                'circle': clipped(window, visible, 'circle'),
                'squircle': clipped(window, visible, 'square', round(visible * 0.27)),
                'rounded': clipped(window, visible, 'square', round(visible * 0.19)),
                'teardrop': clipped(window, visible, 'teardrop'),
            }
            for mask, path in masks.items():
                run('magick', str(path), '-resize', '160x160',
                    str(temporary / f'{name}_{mask}.png'))
            run('magick', str(previews[name]), '-resize', '160x160',
                str(temporary / f'{name}_preview.png'))
            tiles.append(name)

        columns = ['preview', 'circle', 'squircle', 'rounded', 'teardrop']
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
