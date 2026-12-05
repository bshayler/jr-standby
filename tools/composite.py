#!/usr/bin/env python3
"""Fit a screenshot into the screen of a photo or render.

  python3 tools/composite.py photo.jpg screenshot.png out.png \
      --corners 412,300 903,318 889,566 405,545

Corners are the four screen corners in the photo, in pixels, clockwise from the top left.
A feathered edge and a light glare are added so the screen sits in the photo.
Needs Pillow and NumPy.
"""
import argparse
import numpy as np
from PIL import Image, ImageFilter, ImageDraw


def coeffs(dst, src):
    rows, vals = [], []
    for (x, y), (u, v) in zip(dst, src):
        rows += [[x, y, 1, 0, 0, 0, -u * x, -u * y], [0, 0, 0, x, y, 1, -v * x, -v * y]]
        vals += [u, v]
    return np.linalg.solve(np.array(rows, float), np.array(vals, float))


def main():
    a = argparse.ArgumentParser()
    a.add_argument("photo"); a.add_argument("shot"); a.add_argument("out")
    a.add_argument("--corners", nargs=4, required=True, help="x,y x,y x,y x,y (TL TR BR BL)")
    a.add_argument("--glare", type=float, default=0.12)
    a = a.parse_args()
    pts = [tuple(float(n) for n in c.split(",")) for c in a.corners]
    photo = Image.open(a.photo).convert("RGBA")
    shot = Image.open(a.shot).convert("RGBA")
    w, h = shot.size
    warped = shot.transform(photo.size, Image.PERSPECTIVE,
                            coeffs(pts, [(0, 0), (w, 0), (w, h), (0, h)]), Image.BICUBIC)
    mask = Image.new("L", photo.size, 0)
    ImageDraw.Draw(mask).polygon(pts, fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.2))
    if a.glare:
        gl = Image.new("RGBA", photo.size, (255, 255, 255, 0))
        gd = ImageDraw.Draw(gl)
        (x0, y0), (x1, y1) = pts[0], pts[2]
        gd.polygon([pts[0], pts[1], ((pts[1][0] * 0.6 + pts[2][0] * 0.4), (pts[1][1] * 0.6 + pts[2][1] * 0.4)), pts[0]],
                   fill=(255, 255, 255, int(255 * a.glare)))
        warped = Image.alpha_composite(warped, gl)
    photo.paste(warped, (0, 0), mask)
    photo.convert("RGB").save(a.out, quality=95)


if __name__ == "__main__":
    main()
