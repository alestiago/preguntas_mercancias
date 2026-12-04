#!/usr/bin/env python3
"""Turns a scanned or photographed illustration into an app asset.

  python3 tool/agent/prepare_illustration.py SOURCE... [options]

For each SOURCE (a drawing on paper, such as a .jpeg):

  1. scales it so its longest side is at most --max-size pixels;
  2. removes the paper: fits the paper's color, including uneven light and
     shading, and turns it transparent, keeping pencil lines and colors;
  3. drops what is far from the drawing, such as a shadow in a corner;
  4. crops the empty space around the drawing, leaving --padding pixels.

It writes a transparent PNG per SOURCE to --out (default
build/illustrations/, ignored by git), named after the source in snake_case,
and never overwrites a source or an existing file unless --force is given.

Options:
  --out DIR        where to write (default: build/illustrations)
  --name NAME      output file name without extension (one SOURCE only)
  --max-size N     longest side in pixels before cropping (default: 720)
  --padding N      empty pixels kept around the drawing (default: 12)
  --force          overwrite existing output files

Then copy the result to apps/<app>/assets/illustrations/ and run
`fvm exec ./tool/regen.sh <app>` (see the app's CLAUDE.md).

Needs Pillow: python3 -m pip install --user Pillow
"""

import argparse
import os
import re
import sys

try:
    from PIL import Image, ImageChops, ImageFilter
except ImportError:
    sys.exit(
        "prepare_illustration.py needs Pillow: "
        "python3 -m pip install --user Pillow"
    )

REPOSITORY_ROOT = os.path.dirname(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
)

# A pixel counts as paper when it is light and nearly grey.
PAPER_MIN_BRIGHTNESS = 120
PAPER_MAX_SATURATION = 0.09
# Paper grain fainter than this (of full darkness) becomes fully transparent.
GRAIN_FLOOR = 0.05


def _features(x, y, width, height):
    """Terms of a quadratic surface over the image, centered."""
    u = x / width - 0.5
    v = y / height - 0.5
    return (1.0, u, v, u * u, v * v, u * v)


def _solve(matrix, vector):
    """Solves a small linear system by Gauss-Jordan elimination."""
    size = len(vector)
    rows = [matrix[i][:] + [vector[i]] for i in range(size)]
    for column in range(size):
        pivot = max(range(column, size), key=lambda r: abs(rows[r][column]))
        rows[column], rows[pivot] = rows[pivot], rows[column]
        if rows[column][column] == 0:
            raise ValueError("cannot fit the paper: not enough paper visible")
        for row in range(size):
            if row != column:
                factor = rows[row][column] / rows[column][column]
                rows[row] = [
                    rows[row][k] - factor * rows[column][k]
                    for k in range(size + 1)
                ]
    return [rows[i][size] / rows[i][i] for i in range(size)]


def _fit_paper(image):
    """Fits the paper's color per channel as a smooth surface.

    Starts from every light, grey pixel and drops, a few times over, those
    darker than the fit (pencil lines, grey parts of the drawing).
    """
    width, height = image.size
    pixels = image.load()
    step = max(1, min(width, height) // 120)
    samples = []
    for y in range(0, height, step):
        for x in range(0, width, step):
            color = pixels[x, y]
            brightest = max(color)
            if (
                brightest > PAPER_MIN_BRIGHTNESS
                and (brightest - min(color)) / brightest < PAPER_MAX_SATURATION
            ):
                samples.append((x, y, color))
    if len(samples) < 50:
        raise ValueError("cannot fit the paper: not enough paper visible")

    coefficients = None
    for _ in range(5):
        if coefficients:
            samples = [
                (x, y, color)
                for x, y, color in samples
                if all(
                    color[channel]
                    > sum(
                        a * f
                        for a, f in zip(
                            coefficients[channel],
                            _features(x, y, width, height),
                        )
                    )
                    - 6
                    for channel in range(3)
                )
            ]
        coefficients = []
        for channel in range(3):
            matrix = [[0.0] * 6 for _ in range(6)]
            vector = [0.0] * 6
            for x, y, color in samples:
                features = _features(x, y, width, height)
                for i in range(6):
                    vector[i] += features[i] * color[channel]
                    for j in range(6):
                        matrix[i][j] += features[i] * features[j]
            coefficients.append(_solve(matrix, vector))
    return coefficients


def _remove_paper(image, coefficients):
    """Divides by the paper (so it turns white), then turns white transparent."""
    width, height = image.size
    pixels = image.load()
    result = Image.new("RGBA", (width, height))
    out = result.load()
    for y in range(height):
        for x in range(width):
            color = pixels[x, y]
            features = _features(x, y, width, height)
            normalized = [
                min(
                    1.0,
                    color[c]
                    / max(1.0, sum(a * f for a, f in zip(coefficients[c], features))),
                )
                * 255
                for c in range(3)
            ]
            alpha = 1 - min(normalized) / 255
            alpha = max(0.0, min(1.0, (alpha - GRAIN_FLOOR) / (1 - GRAIN_FLOOR)))
            if alpha <= 0:
                out[x, y] = (255, 255, 255, 0)
                continue
            out[x, y] = tuple(
                max(0, min(255, int((normalized[c] - (1 - alpha) * 255) / alpha)))
                for c in range(3)
            ) + (int(alpha * 255),)
    return result


def _keep_near_drawing(image):
    """Fades out what is far from any strong line, such as paper shadows."""
    width, height = image.size
    alpha = image.getchannel("A")
    strong = alpha.point(lambda v: 255 if v > 110 else 0)
    blocks = (max(1, width // 8), max(1, height // 8))
    mask = strong.filter(ImageFilter.MaxFilter(9)).resize(blocks, Image.BOX)
    mask = (
        mask.point(lambda v: 255 if v > 20 else 0)
        .filter(ImageFilter.MaxFilter(5))
        .filter(ImageFilter.GaussianBlur(2))
        .resize((width, height), Image.BILINEAR)
    )
    image.putalpha(ImageChops.multiply(alpha, mask))
    return image


def _crop(image, padding):
    """Crops to the drawing, keeping [padding] pixels around it."""
    box = image.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
    if box is None:
        raise ValueError("nothing left after removing the paper")
    width, height = image.size
    left, top, right, bottom = box
    return image.crop(
        (
            max(0, left - padding),
            max(0, top - padding),
            min(width, right + padding),
            min(height, bottom + padding),
        )
    )


def prepare(source, max_size, padding):
    image = Image.open(source).convert("RGB")
    image.thumbnail((max_size, max_size), Image.LANCZOS)
    result = _remove_paper(image, _fit_paper(image))
    return _crop(_keep_near_drawing(result), padding)


def snake_case(name):
    name = re.sub(r"[^0-9a-zA-Z]+", "_", name).strip("_").lower()
    return name or "illustration"


def main(arguments):
    parser = argparse.ArgumentParser(
        description="Turns a drawing on paper into a transparent, cropped PNG.",
    )
    parser.add_argument("sources", nargs="+", metavar="SOURCE")
    parser.add_argument(
        "--out", default=os.path.join(REPOSITORY_ROOT, "build", "illustrations")
    )
    parser.add_argument("--name")
    parser.add_argument("--max-size", type=int, default=720)
    parser.add_argument("--padding", type=int, default=12)
    parser.add_argument("--force", action="store_true")
    options = parser.parse_args(arguments)

    if options.name and len(options.sources) != 1:
        parser.error("--name works with one SOURCE only")
    if options.max_size < 16 or options.padding < 0:
        parser.error("--max-size must be at least 16 and --padding at least 0")

    os.makedirs(options.out, exist_ok=True)
    failed = False
    for source in options.sources:
        stem = options.name or snake_case(os.path.splitext(os.path.basename(source))[0])
        target = os.path.join(options.out, stem + ".png")
        if os.path.abspath(target) == os.path.abspath(source):
            print(f"{source}: would overwrite the source; pick another --out", file=sys.stderr)
            failed = True
            continue
        if os.path.exists(target) and not options.force:
            print(f"{target} exists; pass --force to overwrite it", file=sys.stderr)
            failed = True
            continue
        try:
            result = prepare(source, options.max_size, options.padding)
        except (OSError, ValueError) as error:
            print(f"{source}: {error}", file=sys.stderr)
            failed = True
            continue
        result.save(target, optimize=True)
        print(f"{target} ({result.width}×{result.height})")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
