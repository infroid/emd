"""A lighter net, and the eight pictures laid on it as one.

    python paint.py <work> f|m        writes <work>/fig_<f|m>.npz (net with its places on the picture) and .png (2048 x 2048)
"""

import json
import sys
import time
from pathlib import Path

import cv2
import numpy as np
import pymeshlab
import xatlas
from PIL import Image
from scipy.interpolate import RBFInterpolator
from scipy.ndimage import distance_transform_edt
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from rays import cast, normals, ortho, scene  # noqa: E402

WORK, key = Path(sys.argv[1]), sys.argv[2]
L = json.loads((HERE / "marks.json").read_text())[key]

N = 2048
t0 = time.time()
say = lambda *a: print(round(time.time() - t0), *a, flush=True)
z = np.load(WORK / f"{key}_mesh.npz")
V, Fc = z["v"].astype(float), z["f"]
Nn = normals(V, Fc)
big = scene(V, Fc)
S, off = float(z["scale"]), z["off"]
neck = L["neck"] * S + off[1]


def take(im, x, y, how=cv2.INTER_LINEAR):  # the reader of pictures wants a table, not a long row
    n = len(x)
    m = -n % 4096
    X, Y = (np.pad(q.astype("f4"), (0, m)).reshape(-1, 4096) for q in (x, y))
    return cv2.remap(im.astype("f4"), X, Y, how).ravel()[:n]


def lighter():
    """The net with fewer triangles, unrolled onto the picture. Takes a minute, so it is kept."""
    # face and hands keep more triangles than the rest
    q = np.where(V[:, 1] > neck - 0.02, 1.0, 0.22)
    hand = (V[:, 1] < L["hand"]["wrist"][1] * 0.01 + 0.02) & (abs(V[:, 0]) > L["hand_x"])
    q[hand] = 0.8
    q[V[:, 1] < 0.09] = 0.5
    ms = pymeshlab.MeshSet()
    ms.add_mesh(pymeshlab.Mesh(V, Fc, v_scalar_array=q))
    ms.meshing_decimation_quadric_edge_collapse(targetfacenum=L.get("faces", 46000), qualityweight=True, preservenormal=True, planarquadric=True)
    m = ms.current_mesh()
    v, f = m.vertex_matrix(), m.face_matrix().astype(np.uint32)
    say("net", len(v), len(f), "head", (v[f[:, 0], 1] > neck).sum())
    n = Nn[cKDTree(V).query(v)[1]]
    up = v[:, 1] > neck
    c = np.array([0, neck, 0])
    w = np.where(up[:, None], c + (v - c) * 2.1, v)  # the head gets more room on the picture
    at = xatlas.Atlas()
    at.add_mesh(w.astype("f4"), f, n.astype("f4"))
    co = xatlas.ChartOptions()
    co.max_iterations = 4
    co.normal_deviation_weight = 1.2
    po = xatlas.PackOptions()
    po.resolution = N
    po.padding = 4
    po.bilinear = True
    po.bruteForce = False
    at.generate(co, po)
    vm, fi, uv = at[0]
    say("charts", at.chart_count, "fill", round(at.utilization, 2), at.width, at.height, "points", len(vm))
    uv = uv * np.array([at.width, at.height]) / max(at.width, at.height)
    np.savez(kept, v=v[vm], n=n[vm], f=fi.astype(int), uv=uv)


kept = WORK / f"flat_{key}.npz"
if not kept.exists() or kept.stat().st_mtime < (WORK / f"{key}_mesh.npz").stat().st_mtime:
    lighter()
flat_ = np.load(kept)
v2, n2, fi, uv = (flat_[k] for k in ("v", "n", "f", "uv"))
# each dot of the picture: where it lies on the body
s = scene(np.c_[uv * N, np.zeros(len(uv))], fi.astype(int))
g = np.stack(np.meshgrid(np.arange(N), np.arange(N)), -1).reshape(-1, 2) + 0.5
o = np.c_[g, np.full(len(g), 1.0)]
i, _, a, b = cast(s[0], o, np.tile([0, 0, -1.0], (len(g), 1)))
hit = np.nonzero(i >= 0)[0]
q = fi[i[hit]]
a, b = a[hit][:, None], b[hit][:, None]
mix = lambda x: x[q[:, 0]] * (1 - a - b) + x[q[:, 1]] * a + x[q[:, 2]] * b
P, M = mix(v2), mix(n2)
M /= np.linalg.norm(M, axis=1, keepdims=True)
say("dots", len(P))
total, cov = np.zeros((len(P), 3)), np.zeros(len(P))
lin = lambda c: np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
scr = lambda c: np.where(c <= 0.0031308, c * 12.92, 1.055 * np.maximum(c, 0) ** (1 / 2.4) - 0.055)
flat = np.array([[int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)] for h in (L["tint"]["colours"][k] for k in ("skin", "hair", "top", "legs"))])
Va = cKDTree(V)
nearest = Va.query(P, workers=2)[1]


def tidy(kinds, small=2500):
    """Without small islands: a tuft of hair in the middle of the skin, or a spot of skin in the hair. `kinds` has one entry for each corner of the net."""
    e = np.concatenate([Fc[:, [0, 1]], Fc[:, [1, 2]], Fc[:, [2, 0]]])
    same = kinds[e[:, 0]] == kinds[e[:, 1]]
    lump = connected_components(coo_matrix((np.ones(same.sum(), "i1"), e[same].T), shape=(len(V), len(V))), directed=False)[1]
    border = np.unique(lump[e[~same]])  # a lock that touches no skin is no island
    few_ = border[np.bincount(lump)[border] < small]
    odd = np.isin(lump, few_) & (kinds < 2)
    return np.where(odd, 1 - kinds, kinds)


rough = tidy(np.load(WORK / f"kind_{key}.npy"))[nearest]
soft = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
above = P[:, 1] > neck - 0.02
some = np.random.default_rng(1).choice(len(P), len(P) // 4, replace=False)
round_ = np.degrees(np.arctan2(abs(P[:, 0]), P[:, 2] + 0.03))  # how far round the head from its front: eyes end at 42, ears begin at 75

# The side picture begins there, or a little before if the skin looks to the side already.
skew = np.degrees(np.arctan2(abs(M[some, 0]), M[some, 2]))
j = cKDTree(P[some]).query(P, k=64, workers=2)[1]
cut = np.interp(P[:, 1], *np.array(L["cut"]).T)
turned = round_ - cut + np.clip(0.35 * (skew[j].mean(1) - 60), -10, 12) * soft(-11, -5, round_ - cut)
hair = soft(0.02, 0.05, cKDTree(P[(rough == 0) & above][::50]).query(P, workers=2)[0])  # well inside the hair it does not matter which picture it is
under = L.get("lobe", 0) - P[:, 1]
lobe = above & (round_ < 98) & (((round_ > 76) & (abs(P[:, 0]) < 0.085) & (under > 0)) | ((round_ > 58) & (under > 0.02)))  # under and behind the ear there is no hair
rough[lobe] = 0
temple = above & (round_ > 50) & (round_ < 88) & (P[:, 1] > L["temples"]) & (hair < 0.5)
nape = above & (round_ > 100) & (P[:, 1] > L["nape"]) & (hair < 0.99)
over = above & (round_ > 80) & (round_ < 104) & (P[:, 1] > L["ear"]) & (hair < 0.99)
hairline = temple | nape | over
middle = L["mid"] * S + off[0]
eye = 1 - soft(1, 1.25, np.hypot((abs(P[:, 0] - middle) - L["eyes"][0]) / 0.033, (P[:, 1] - L["eyes"][1]) / 0.019))
eye[(P[:, 2] < 0) | ~above] = 0


def sort(im, flat=flat, light=0.12):
    """Which of the colours each dot of a picture is. Light and shade count only a little."""
    a, b = (np.concatenate([q / np.maximum(q.sum(-1, keepdims=True), 0.05), q.max(-1, keepdims=True) * light], -1) for q in (im, flat))
    return np.linalg.norm(a[..., None, :] - b, axis=-1).argmin(-1)


def rim(mask):
    """The outline of a shape as points, each with the way it looks out."""
    soft_ = cv2.GaussianBlur(mask.astype("f4"), (0, 0), 3)
    gx, gy = cv2.Sobel(soft_, cv2.CV_32F, 1, 0), cv2.Sobel(soft_, cv2.CV_32F, 0, 1)
    q = np.concatenate([c[:, 0] for c in cv2.findContours(mask, cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE)[0] if len(c) > 60])
    h, w = mask.shape
    q = q[(q > 4).all(1) & (q[:, 0] < w - 5) & (q[:, 1] < h - 5)]
    g = np.stack([gx[q[:, 1], q[:, 0]], gy[q[:, 1], q[:, 0]]], 1)
    return q.astype(float), g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-6)


def onto(mask, painted, pairs):
    """The painter sets a face a little higher or a jaw a little narrower than the shape has it. Where to look in the picture for each dot of the
    shape: pairs of places (eyes, nose, mouth, ears; marks.json) bring it near, then outline goes to outline."""
    p = np.array(pairs, float).reshape(-1, 4)
    move = RBFInterpolator(p[:, :2], p[:, 2:] - p[:, :2], kernel="linear") if len(p) else np.zeros_like
    (a, u), (b, w) = rim(mask), rim(painted)
    a, u = a[::5], u[::5]
    dd, j = cKDTree(np.c_[b, w * 14]).query(np.c_[a + move(a), u * 14], distance_upper_bound=24)
    good = np.isfinite(dd)
    at, to = np.r_[p[:, :2], a[good]], np.r_[p[:, 2:], b[j[good]]]
    at, first = np.unique(at, axis=0, return_index=True)
    h, w = mask.shape
    g = np.stack(np.meshgrid(np.arange(0, w + 7, 8), np.arange(0, h + 7, 8)), -1).astype(float)
    m = RBFInterpolator(at, to[first] - at, kernel="linear", neighbors=48, smoothing=3)(g.reshape(-1, 2)).reshape(g.shape).astype("f4")
    x, y = np.meshgrid(np.arange(w, dtype="f4"), np.arange(h, dtype="f4"))
    m = cv2.remap(cv2.GaussianBlur(m, (0, 0), 1), x / 8, y / 8, cv2.INTER_LINEAR)
    return x + m[..., 0], y + m[..., 1], np.linalg.norm(b[j[good]] - a[good], axis=1)


def steps(deep, jump=0.02, rim=11):
    """Where something nearer ends: right behind it the picture can still show it."""
    near = cv2.dilate(deep, np.ones((rim, rim), "u1"))
    return near - deep > jump


seenby, rims = [], []
views = [(f"{key}_{t}", t, 768, 1360, L["half"], (0, L["midy"], 0), 1.0) for t in (0, 90, 180, 270)] + [
    (f"{key}_h{t}", t, 768, 768, L["head_half"], (0, L["head_y"], L.get("head_z", 0)), k) for t, k in ((0, 60.0), (90, 30.0), (270, 30.0), (180, 40.0))
]
for name, t, w_, h_, half, mid, k in views:
    raw = np.asarray(Image.open(WORK / f"{name}.png").convert("RGB")).astype(float) / 255
    im = lin(raw)
    an = np.radians(t)
    right = np.array([np.cos(an), 0, -np.sin(an)])
    fwd = np.array([-np.sin(an), 0, -np.cos(an)])
    r = P - np.array(mid)
    x = ((r @ right) / (half * w_ / h_) + 1) / 2 * w_ - 0.5
    y = (1 - r[:, 1] / half) / 2 * h_ - 0.5
    face_ = -(M @ fwd)
    face = (t == 0) & (k > 1) & (turned < 1) & (P[:, 1] > neck) & (hair < 0.5) & (M[:, 1] > -0.5)
    face_[face] = np.maximum(face_[face], 0.6)  # brow, nose and lashes: what turns away from us there has the colour of what lies before it
    ok = (face_ > (0.12 if k == 1 else 0.04)) & (x > 2) & (y > 2) & (x < w_ - 3) & (y < h_ - 3)
    past = np.where(face[ok], 0.03, 0)[:, None]
    free = cast(big[0], P[ok] + M[ok] * 0.0012 - fwd * past, np.tile(-fwd, (ok.sum(), 1)))[0] < 0
    ok[np.nonzero(ok)[0][~free]] = False
    oo, d = ortho(t, w_, h_, half, mid)
    met, far = cast(big[0], oo, d)[:2]
    mk = (met >= 0).reshape(h_, w_).astype("u1")
    # The painter draws the head a little narrower here and there: what is paper there, and a rim round it, does not count.
    bg = np.abs(im - im[4:40, 4:40].mean((0, 1))).max(-1) < 0.06
    _, lumps, size, _ = cv2.connectedComponentsWithStats(bg.astype("u1"))
    paper = bg.astype("u1")
    edge = np.isin(np.arange(len(size)), np.unique(np.r_[lumps[0], lumps[-1], lumps[:, 0], lumps[:, -1]]))
    bg &= (edge | (size[:, 4] > 150) if k == 1 else edge)[lumps]  # between the legs, too
    mx, my, off = onto(mk, 1 - bg.astype("u1"), L["painted"].get(name[2:], []))
    say(name, "outline off by", np.percentile(off, [50, 90]).round(1), "dots")
    raw, im = (cv2.remap(q.astype("f4"), mx, my, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE).astype(float).clip(0, 1) for q in (raw, im))
    bg = cv2.remap(cv2.dilate(bg.astype("u1"), np.ones((5, 5), "u1")), mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE) > 0
    gaps = cv2.remap(cv2.dilate(paper, np.ones((13, 13), "u1")), mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    paper = cv2.remap(cv2.dilate(paper, np.ones((5, 5), "u1")), mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    behind = steps(np.where(met >= 0, -far, -99.0).reshape(h_, w_).astype("f4"))
    inside = cv2.distanceTransform(mk, cv2.DIST_L2, 5)
    X, Y = x[ok], y[ok]
    col = np.stack([take(im[..., c], X, Y, cv2.INTER_CUBIC) for c in range(3)], 1)
    edge = np.clip(take(inside, X, Y) / (12 if t == 0 and k > 1 else 5) - 0.4, 0, 1)
    ww = face_[ok] ** 5 * edge * (take(bg, X, Y) < 0.01) * ((take(paper, X, Y) < 0.01) | (rough[ok] != 1))  # between two locks, too
    rims.append(1 - soft(20, 60, take(inside, X, Y) * (2.5 if k == 1 else 1)))
    kinds = sort(cv2.blur(raw, (3, 3))).astype("u1")
    if k > 1:
        kinds = cv2.medianBlur(kinds, 9)  # a shine on the hair is still hair
    which = take(kinds, X, Y, cv2.INTER_NEAREST).astype(int)
    worn = cv2.dilate((kinds > 1).astype("u1"), np.ones((9, 9), "u1"))
    if k > 1:  # skin in cold light is lilac and hair is navy, but there is no cloth up here
        two, edge_ = (take(cv2.medianBlur(sort(cv2.blur(raw, (3, 3)), flat[:2], q).astype("u1"), 9), X, Y, cv2.INTER_NEAREST).astype(int) for q in (0.12, L["brown"]))
        two = np.where(hairline[ok], edge_, two)  # brown hair in the light has nearly the hue of skin
        two[(rough[ok] == 0) & (col.max(1) > 0.12) & (col[:, 2] > 1.02 * col[:, 1])] = 0
        collar = (which > 1) & (round_[ok] > 60) & (P[ok][:, 1] < neck + 0.05)
        high = P[ok][:, 1] > neck + 0.02
        collar_ = (round_[ok] > 60) & (P[ok][:, 1] < neck + 0.05)
        which = np.where(high & ~collar, two, which)
        which[temple[ok] & (rough[ok] == 0) & (which == 1) & (col.max(1) > 0.3)] = 0  # skin in full light is pale, but it is no hair
    up = np.clip((P[ok][:, 1] - neck + 0.005) / 0.03, 0, 1)
    if k == 1:
        ww = ww * (take(behind, X, Y) < 0.01) * (1 - 0.999 * up)
    else:  # eyes, nose and mouth come from the front only: from the side they never lie in quite the same place
        r = turned[ok]
        part = {0: 1 - soft(-2, 2, r), 180: soft(98, 110, round_[ok])}.get(t, soft(-3, 1, r))
        if t == 0:  # under the chin the sides see more
            ww = ww * np.maximum(soft(-0.75, -0.35, M[ok][:, 1]), np.where(P[ok][:, 1] < L["chin"], 0.01, 1))
        which[(which == 1) & (col.max(1) > 0.2) & (rough[ok] == 0) & ~hairline[ok]] = 0
        ww = ww * ((hair[ok] < 0.5) | (which != 0) | (col[:, 0] < 0.3))
        ww = ww * ((rough[ok] != 1) | (which != 0) | hairline[ok] | (col[:, 0] < 0.3) | ((t == 0) & (M[ok][:, 2] > 0.35)))  # forehead, seen past a lock
        ww = ww * ((rough[ok] != 1) | (col.min(1) < 0.12) | (take(gaps, X, Y) < 0.01))  # paper that shows between two locks
        ww = ww * ((which < 2) & ((take(worn, X, Y) < 0.01) | ~collar_))
        ww = ww * (~(nape | over)[ok] | (rough[ok] != 1) | (rims[-1] < 0.6))
        ww = ww * (1 - 0.97 * rims[-1])  # the painter's lamp shines on every edge: the next picture sees the same place without it
        for *mid, reach in L.get("bare", []):  # an end of a lock that would hang in the air
            ww[(which == 1) & (np.linalg.norm(P[ok] - mid, axis=1) < reach)] = 0
        ww = ww * k * up * (np.maximum(part, 0.004) * (1 - hair[ok]) + hair[ok])
    seenby.append((ok, col, ww, which))

# Skin has the same tone in all pictures as in the one of the face.
tones = [np.median(col[(which == 0) & (rough[ok] == 0) & (ww > np.quantile(ww, 0.6))], 0) for ok, col, ww, which in seenby]
for (ok, col, _, which), tone in zip(seenby, tones):
    col[(which == 0) & (rough[ok] == 0)] *= np.clip(tones[4] / tone, 0.75, 1.3)
say("skin times", *[(tones[4] / t).round(2) for t in tones])

# The painter's lamp leaves a cold light on the edge of the head, lilac on the skin and blue on the hair. No skin and no hair here is colder than
# in the middle of the picture, so the cold goes and the light stays. Eyes, and the shine on forehead and nose, are left as they are.
grey = np.array([0.3, 0.6, 0.1])


def no_colder(c, tone, shine):
    """The same light with no less red in it than the tone has. A shine may go this far from the tone towards white."""
    c = np.maximum(c, 1e-5)
    most = tone / tone[0]
    q = np.minimum(c / c[:, :1], most + (1 - most) * shine)
    return q * ((c @ grey) / (q @ grey))[:, None]


for ok, col, ww, which in seenby:
    head = P[ok][:, 1] > neck - 0.1
    skin = (which == 0) & (rough[ok] < 2) & head
    s = (soft(18, 34, round_[ok]) * (1 - eye[ok]))[skin][:, None]
    col[skin] += (no_colder(col[skin], tones[4], 0.06) - col[skin]) * s
    beard = (rough[ok] == 0) & (which == 1) & head & (P[ok][:, 1] < L["head_y"] - 0.02) & ~hairline[ok]
    col[beard] = no_colder(col[beard], tones[4], 0.25)
    locks = (which == 1) & ~beard & head
    if locks.sum() > 100:
        col[locks] = no_colder(col[locks], np.median(col[locks & (ww > np.quantile(ww[locks], 0.6))], 0), 0.6)

# Cloth ends where the shape says so, in one clean line. Only the neckline is where the pictures of front and back put it.
of = rough.copy()
low_, high_ = min(L["tint"]["collar"][1]) - 0.05, neck + 0.02
axis = np.array([middle, L["throat"][0][0]])
about = np.arctan2(abs(P[:, 0] - axis[0]), P[:, 2] - axis[1])  # round the neck: 0 in front
near = (P[:, 1] > low_) & (P[:, 1] < high_) & (np.hypot(P[:, 0] - axis[0], P[:, 2] - axis[1]) < 0.13)
yes, no = np.zeros(len(P)), np.zeros(len(P))
high = P[:, 1] - np.hypot(P[:, 0] - axis[0], P[:, 2] - axis[1])  # falls down the neck and also out over the shoulder, so its lines run smoothly
for i in (0, 2):
    ok, _, ww, which = seenby[i]
    w = ww * near[ok] * (M[ok][:, 2] * (1 - i) > 0.2)
    np.add.at(yes, np.nonzero(ok)[0], w * (which == 0)), np.add.at(no, np.nonzero(ok)[0], w * (which == 2))
bins, line = np.linspace(0, np.pi, 37), []
for lo, hi in zip(bins[:-1], bins[1:]):  # the height that parts skin from cloth best
    q = near & (about >= lo) & (about < hi) & (yes + no > 0)
    if q.sum() < 200:
        continue
    at = np.linspace(*np.quantile(high[q], [0.01, 0.99]), 120)
    wrong = [yes[q][high[q] < h].sum() + no[q][high[q] >= h].sum() for h in at]
    line.append(((lo + hi) / 2, at[int(np.argmin(wrong))], (yes[q] + no[q]).sum()))
line = np.array(line)
waves = lambda a: np.stack([np.cos(k * a) for k in range(4)], 1)
fit, w = None, np.sqrt(line[:, 2])
for _ in range(20):  # a few places are wrong, they must not pull at it
    fit = np.linalg.lstsq(waves(line[:, 0]) * w[:, None], line[:, 1] * w, rcond=None)[0]
    w = np.sqrt(line[:, 2]) / np.maximum(abs(waves(line[:, 0]) @ fit - line[:, 1]), 0.002) ** 0.5
hem = waves(about) @ fit
say("neckline in front, beside, behind", (waves(np.array([0, np.pi / 2, np.pi])) @ fit).round(3), "off by", np.percentile(abs(waves(line[:, 0]) @ fit - line[:, 1]), [50, 90]).round(4))
of[near] = np.where(high[near] < hem[near], 2, 0)
place = np.c_[P, M * 0.02]
# The hairline at the temples lies a little differently in the pictures of front and side: one line for all, and it runs smoothly.
votes = np.zeros((len(P), 2))
for (ok, _, ww, which), far in zip(seenby[4:], (0, 0, 0, 1)):  # from behind one sees the ear where the side sees hair
    votes[np.nonzero(ok)[0], (which == 1).astype(int)] += ww * (soft(130, 160, round_[ok]) if far else 1)
votes /= np.maximum(votes.sum(1), 1e-9)[:, None]
dd, j = cKDTree(place[some]).query(place[hairline], k=48, workers=2)
wd = np.exp(-((dd / 0.007) ** 2)) + 1e-9
of[above & ~near] = 0
of[hairline] = (votes[some][j] * wd[..., None]).sum(1).argmax(1)
if L.get("nape_drawn"):
    of[nape] = rough[nape]
of[hairline] = tidy(np.where(V[:, 1] > neck - 0.02, np.where(above & ~hairline, rough, of)[cKDTree(P).query(V, workers=2)[1]], 2))[nearest][hairline]

# Light and shade run on softly from one picture into the next (over centimetres), only lines change over at once.
few = np.arange(0, len(P), max(len(P) // 120000, 1))
kind = np.where(above & ~hairline & ~near, rough, of)
tree = cKDTree(np.c_[P[few], kind[few]])
dd, j = tree.query(np.c_[P[few], kind[few]], k=48, workers=2)
wd = np.exp(-((dd / 0.012) ** 2))[..., None]
lows, share = [], np.zeros((len(few), len(seenby)))
for i, ((ok, col, ww, which), rim_) in enumerate(zip(seenby, rims)):
    c, w, good = np.zeros((len(P), 3), "f4"), np.zeros(len(P)), np.zeros(len(P), bool)
    c[ok], w[ok], good[ok] = col, ww, (ww > 1e-5) & (rim_ < 0.9) & ((which == 1) == (kind[ok] == 1))
    share[:, i], c, w = w[few], c[few], good[few].astype(float)[:, None]
    n = (w[j] * wd).sum(1)
    q, sure = (c[j] * w[j] * wd).sum(1) / np.maximum(n, 1e-6), (n > 0.1 * wd.sum(1))[:, 0]
    lows.append(q[sure][cKDTree(np.c_[P[few], kind[few]][sure]).query(np.c_[P[few], kind[few]], workers=2)[1]])  # on to where it saw only its rim
share /= np.maximum(share.sum(1), 1e-9)[:, None]
for _ in range(3):
    share = (share[j] * wd).sum(1) / wd.sum(1)
share += 1e-9
low = sum(q * share[:, i, None] for i, q in enumerate(lows)) / share.sum(1)[:, None]
for (ok, col, _, _), q in zip(seenby, lows):
    step = np.clip(low / np.maximum(q, 1e-3), 0.5, 2)
    dn, jn = tree.query(np.c_[P[ok], kind[ok]], k=4, workers=2)
    wn = 1 / (dn + 1e-4)
    col *= (step[jn] * wn[..., None]).sum(1) / wn.sum(1)[:, None]
say("light evened")

for ok, col, ww, which in seenby:
    ww = ww * np.where(hairline[ok], np.where(of[ok] == 1, which != 0, which != 1), (above[ok] & ~near[ok]) | (which == of[ok]))
    total[ok] += col * ww[:, None]
    cov[ok] += ww
seen = cov > 1e-7
col = np.zeros_like(total)
col[seen] = total[seen] / cov[seen][:, None]
say("painted", round(seen.mean(), 3))
sub = np.nonzero(seen)[0][::7]
apart = np.c_[place, kind]  # skin is filled from skin, cloth from cloth
dd, j = cKDTree(apart[sub]).query(apart[~seen], k=40, workers=2)
wd = 1 / (dd + 3e-3) ** 3
col[~seen] = (col[sub][j] * wd[..., None]).sum(1) / wd.sum(1)[:, None]

# The neck has no lines, only soft light: what the pictures disagree on there is blurred away. Under the hem lies a little shade.
side_ = np.zeros((500, 400), "f4")  # from the side, a millimetre for each dot
cv2.fillPoly(side_, [np.array([[1000 * z + 200, 1000 * (y - L["throat"][0][1])] for z, y in L["throat"][1]], int)], 1)
throat = take(cv2.GaussianBlur(side_, (0, 0), 5), 1000 * P[:, 2] + 200, 1000 * (P[:, 1] - L["throat"][0][1]))
throat = np.maximum(throat, np.maximum(above * soft(98, 106, round_), lobe * np.where(abs(P[:, 0]) < 0.08, 1, soft(0.02, 0.045, under))))  # so is the skin behind the ear
throat *= (kind == 0) & (np.hypot(P[:, 0] - axis[0], P[:, 2] - axis[1]) < 0.13)
q = np.nonzero(throat > 0.01)[0]
base = q[::5]
sure = np.clip(cov[base] / np.quantile(cov[base], 0.3), 0.02, 1)
dd, j = cKDTree(P[base]).query(P[base], k=400, workers=2)
light = col[base] @ grey
for _ in range(2):
    good = np.exp(-(((light[j] - np.median(light[j], 1)[:, None]) / (0.25 * np.median(light[j], 1)[:, None])) ** 2)) * sure[j] * np.exp(-((dd / 0.014) ** 2))
    even = (col[base][j] * good[..., None]).sum(1) / good.sum(1)[:, None]
dd, j = cKDTree(P[base]).query(P[q], k=6, workers=2)
wd = 1 / (dd + 5e-4)
even = (even[j] * wd[..., None]).sum(1) / wd.sum(1)[:, None]
col[q] += (even - col[q]) * throat[q][:, None]
shade = near & (kind == 0)
col[shade] *= (1 - 0.35 * np.exp(-(np.maximum(high[shade] - hem[shade], 0) / 0.005)))[:, None]

img = np.zeros((N * N, 3))
img[hit] = scr(np.clip(col, 0, 1))
img = (img.reshape(N, N, 3) * 255 + 0.5).astype("u1")
m = np.zeros(N * N, "u1")
m[hit] = 1
m = m.reshape(N, N)
ix = distance_transform_edt(1 - m, return_distances=False, return_indices=True)
img = img[ix[0], ix[1]]
Image.fromarray(img).save(WORK / f"fig_{key}.png")
collar = np.array([axis[1], hem.max()])  # the shirt ends below it, measured as `high` is
np.savez(WORK / f"fig_{key}.npz", collar=collar, v=v2.astype("f4"), n=n2.astype("f4"), f=fi.astype("i4"), uv=uv.astype("f4"))
say("done")
