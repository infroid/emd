"""Takes the plain background and the soft shadow away.

    python cut.py <picture.png> <out.png> [face.png]

With a third name it also writes the head alone, larger, on white: the finer net of the head is made after that one.
"""

import sys

import cv2
import numpy as np

im = cv2.imread(sys.argv[1])
h, w = im.shape[:2]
lab = cv2.cvtColor(im.astype(np.float32) / 255, cv2.COLOR_BGR2LAB)
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
X = xx / w - 0.5
Y = yy / h - 0.5
mask = np.ones((h, w), bool)
mask[int(h * 0.03) : int(h * 0.99), int(w * 0.12) : int(w * 0.88)] = False


def basis(n=4):
    return np.stack([X**i * Y**j for i in range(n) for j in range(7)], -1)


A = basis()
for k in range(4):  # background as a smooth surface, fitted again and again to what looks like background
    c = np.linalg.lstsq(A[mask][::7], lab[mask][::7], rcond=None)[0]
    bg = A @ c
    d = lab - bg
    chroma = np.hypot(d[..., 1], d[..., 2])
    dist = np.hypot(chroma, d[..., 0] * 0.35)
    mask = dist < (6 if k < 2 else 4)
gc = np.full((h, w), cv2.GC_PR_BGD, np.uint8)
gc[(chroma > 9) | (abs(d[..., 0]) > 28)] = cv2.GC_PR_FGD
gc[(chroma > 16) | (d[..., 0] < -40)] = cv2.GC_FGD
gc[dist < 2.5] = cv2.GC_BGD
ab = np.hypot(lab[..., 1] - np.median(lab[..., 1][mask]), lab[..., 2] - np.median(lab[..., 2][mask]))
low = (yy > h * 0.86) & (ab < 12)
gc[low] = cv2.GC_BGD  # the soft shadow under the feet
gc[:8] = gc[-8:] = cv2.GC_BGD
gc[:, :8] = gc[:, -8:] = cv2.GC_BGD
b, f = np.zeros((1, 65)), np.zeros((1, 65))
cv2.grabCut(im, gc, None, b, f, 6, cv2.GC_INIT_WITH_MASK)
m = ((gc == 1) | (gc == 3)).astype(np.uint8)
n, lb, st, _ = cv2.connectedComponentsWithStats(m)
m = (lb == 1 + st[1:, 4].argmax()).astype(np.uint8)
hol, lb, st, _ = cv2.connectedComponentsWithStats(1 - m)
for i in range(1, hol):
    if st[i, 4] < 150:
        m[lb == i] = 1
m = cv2.medianBlur(m * 255, 5)
a = cv2.GaussianBlur(m, (0, 0), 1.0)
cv2.imwrite(sys.argv[2], np.dstack([im, a]))
if len(sys.argv) > 3:
    solid = a > 127
    top = np.nonzero(solid.any(1))[0][0]
    end = int(top + 0.24 * h)
    xs = np.nonzero(solid[top : end - 40].any(0))[0]
    c, r = (xs[0] + xs[-1]) // 2, (end - top + 16) // 2
    white = im * (a[..., None] / 255.0) + 255 * (1 - a[..., None] / 255.0)
    cv2.imwrite(sys.argv[3], cv2.resize(white[top - 16 : end, c - r : c + r], (768, 768), interpolation=cv2.INTER_LANCZOS4))
