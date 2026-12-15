"""Renders and packs the README and pub.dev screenshots.

Runs example/test/screenshots_test.dart, which renders PNGs into
example/build/screenshots/, then packs them into screenshots/:

  showcase.webp  the design reference rebuilt from the package (studio)
  presets.webp   the same panel in the ivory and graphite presets
  motion.webp    an animated clip of the controls in use

Needs Python 3 with Pillow (pip install pillow). Set FLUTTER to the command
that runs Flutter, for example FLUTTER="fvm spawn 3.47.8"; it defaults to
"flutter". Pass --pack-only to reuse frames already rendered.
"""

import glob
import os
import shlex
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXAMPLE = os.path.join(ROOT, 'example')
FRAMES = os.path.join(EXAMPLE, 'build', 'screenshots')
OUT = os.path.join(ROOT, 'screenshots')
FRAME_MS = 33  # 30 fps, matching the test's frame step


def render():
    flutter = shlex.split(os.environ.get('FLUTTER', 'flutter'), posix=False)
    subprocess.run(
        flutter + ['test', 'test/screenshots_test.dart', '--run-skipped'],
        cwd=EXAMPLE,
        check=True,
        shell=os.name == 'nt',
    )


def still(name):
    return Image.open(os.path.join(FRAMES, f'showcase_{name}.png')).convert('RGB')


def pack():
    os.makedirs(OUT, exist_ok=True)
    still('studio').save(os.path.join(OUT, 'showcase.webp'), quality=90, method=6)

    ivory, graphite = still('ivory'), still('graphite')
    half = (ivory.width // 2, ivory.height // 2)
    presets = Image.new('RGB', (half[0] * 2, half[1]))
    presets.paste(ivory.resize(half, Image.LANCZOS), (0, 0))
    presets.paste(graphite.resize(half, Image.LANCZOS), (half[0], 0))
    presets.save(os.path.join(OUT, 'presets.webp'), quality=90, method=6)

    frames = []
    for clip in ('clip_showcase', 'clip_switches'):
        files = sorted(glob.glob(os.path.join(FRAMES, clip, '*.png')))
        frames += [Image.open(f).convert('RGB') for f in files]
    frames[0].save(
        os.path.join(OUT, 'motion.webp'),
        save_all=True,
        append_images=frames[1:],
        duration=FRAME_MS,
        loop=0,
        quality=82,
        method=4,
    )

    for name in sorted(os.listdir(OUT)):
        size = os.path.getsize(os.path.join(OUT, name))
        print(f'{name:16} {size / 1024:8.0f} KiB')


if __name__ == '__main__':
    if '--pack-only' not in sys.argv:
        render()
    pack()
