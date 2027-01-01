"""Carries the measured man into a figure.

fit.py laid the net of Anny onto his skin. The figure is the same net in another shape, so each point of the net says where that place of
his body belongs, and everything between follows smoothly (a thin plate in space).
"""

import json
from pathlib import Path

import igl
import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from scipy.ndimage import binary_dilation, binary_fill_holes, gaussian_filter, grey_opening, label
from scipy.sparse import coo_matrix
from scipy.spatial import cKDTree


def neighbours(f: np.ndarray, n: int) -> tuple:
    e = np.concatenate([f[:, [i, (i + 1) % f.shape[1]]] for i in range(f.shape[1])])
    m = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
    m = ((m + m.T) > 0).astype(float)
    return m, np.maximum(np.asarray(m.sum(1)).ravel(), 1)[:, None]


def ways_out(v: np.ndarray, f: np.ndarray) -> np.ndarray:
    a = v[f]
    q = np.cross(a[:, 2] - a[:, 0], a[:, -1] - a[:, 1]) if f.shape[1] == 4 else np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0])
    n = np.zeros_like(v)
    for i in range(f.shape[1]):
        np.add.at(n, f[:, i], q)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def face_to_face(v: np.ndarray, f: np.ndarray, part: np.ndarray, man: np.ndarray, about: list[dict]) -> np.ndarray:
    """A skin alone does not say where the eyes are: eyes, nose, mouth and ears of the net go to his own."""
    of = lambda *k: np.unique(f[np.isin(part, k)])  # noqa: E731
    his = lambda n: np.concatenate([man[slice(*a["at"])] for a in about if a["name"].lower() == n])  # noqa: E731
    head, mid = of(1), lambda x: (x.min(0) + x.max(0)) / 2
    lips = np.intersect1d(head, of(4))
    ring, own = v[lips[v[lips, 2] > v[lips, 2].max() - 0.03]], his("lip")
    left, right = his("left sclera"), his("left sclera") * [-1, 1, 1]
    eyes = [(mid(v[of(3)]), mid(left)), (mid(v[of(2)]), mid(right))]
    if eyes[0][0][0] < 0:
        eyes = [(eyes[0][0], eyes[1][1]), (eyes[1][0], eyes[0][1])]
    corner = [(ring[ring[:, 0].argmax()], own[own[:, 0].argmax()]), (ring[ring[:, 0].argmin()], own[own[:, 0].argmin()])]
    nose = lambda x, lo, hi: (lambda q: q[q[:, 2].argmax()])(x[(np.abs(x[:, 0]) < 0.008) & (x[:, 1] > lo) & (x[:, 1] < hi)])  # noqa: E731
    skin = np.concatenate([man[slice(*a["at"])] for a in about if a["name"] == "Skin"])
    tip = (nose(v[head], ring[:, 1].max() + 0.008, eyes[0][0][1] - 0.008), nose(skin, own[:, 1].max() + 0.004, mid(left)[1] - 0.004))
    ear, side = his("external ear"), v[head]
    ear = ear[ear[:, 0] > 0]
    mine = side[(side[:, 0] > np.percentile(side[:, 0], 97)) & (side[:, 1] > 1.47)]
    pairs = [*eyes, *corner, tip, (mid(mine), mid(ear)), (mid(mine) * [-1, 1, 1], mid(ear) * [-1, 1, 1])]
    print("  face, mm to move:", [(1000 * (b - a)).round().astype(int).tolist() for a, b in pairs])
    calm = v[head][(v[head][:, 1] > v[head][:, 1].max() - 0.03) | (v[head][:, 1] < v[head][:, 1].min() + 0.02) | (v[head][:, 2] < 0.03)]
    a = np.concatenate([[x for x, _ in pairs], calm[:: max(1, len(calm) // 60)]])
    d = np.concatenate([[y - x for x, y in pairs], np.zeros((len(calm[:: max(1, len(calm) // 60)]), 3))])
    k = np.linalg.norm(a[:, None] - a[None], axis=2) - np.eye(len(a)) * 1e-4
    w = np.linalg.lstsq(k, d, rcond=None)[0]
    out, all_ = v.copy(), of(1, 2, 3, 4, 5, 6, 7, 8, 9)
    x = v[all_]
    fade = np.clip((x[:, 1] - v[head][:, 1].min()) / 0.05, 0, 1)[:, None]
    out[all_] += np.linalg.norm(x[:, None] - a[None], axis=2) @ w * fade
    return out


def net_on_man(work: Path) -> dict[str, np.ndarray]:
    """The net, drawn the last millimetres onto his skin. Kept in <work>/net.npz."""
    if (work / "net.npz").exists():
        return dict(np.load(work / "net.npz"))
    d, man = np.load(work / "fit.npz"), np.load(work / "man.npz")
    v, f, out = np.c_[d["v"][:, 0], d["v"][:, 2], -d["v"][:, 1]], d["f"], ~d["inner"]
    about = json.loads((work / "man.json").read_text())
    i = next(i for i, a in enumerate(about) if a["name"] == "Skin")
    lo, hi = about[i]["at"]
    s = man["v"][lo:hi].astype(float)
    n = ways_out(s, man["f"][man["k"] == i].astype(int) - lo)
    tree = cKDTree(s)
    v = face_to_face(v, f, np.load(work / "person_f.npz")["net_part"], man["v"].astype(float), about)
    link, many = neighbours(f[out[f].all(1)], len(v))
    groin = (np.abs(v[:, 0]) < 0.055) & (v[:, 1] > 0.68) & (v[:, 1] < 0.86) & (v[:, 2] > 0.10)
    p = v.copy()
    for r in range(12):
        nn = ways_out(p, f)
        far, j = tree.query(p, k=12)
        far = np.where((n[j] * nn[:, None]).sum(2) > 0.6, far, 9)
        near = j[np.arange(len(j)), far.argmin(1)]
        w = ((far.min(1) < 0.03) & out & ~groin).astype(float)[:, None]
        move = s[near] - p
        move = (move * nn).sum(1, keepdims=True) * nn * 0.7 + move * 0.3
        u, c = move * w, w.copy()
        for _ in range(max(2, 20 - 3 * r)):
            u, c = 0.5 * u + 0.5 * (link @ u) / many, 0.5 * c + 0.5 * (link @ c) / many
        p = p + u / np.maximum(c, 0.2) * (c > 0.05)
    np.savez(work / "net.npz", p=p, f=f, use=out & ~groin)
    return dict(np.load(work / "net.npz"))


def half_thick(x: np.ndarray, f: np.ndarray, n: np.ndarray) -> np.ndarray:
    """Half the way through a vessel at each of its points."""
    scene = EmbreeScene()
    TriangleMesh(scene, x[f].astype(np.float32))
    far = scene.run((x - 1e-5 * n).astype(np.float32), (-n).astype(np.float32), query="DISTANCE")
    hit = far < 0.05
    usual = np.median(far[hit]) if hit.any() else 0.0
    return np.minimum(np.where(hit, far, usual), 1.5 * usual) / 2


class Warp:
    def __init__(self, work: Path, sex: str) -> None:
        net, d = net_on_man(work), np.load(work / f"person_{sex}.npz")
        p, f, q, part = net["p"], net["f"], d["net_v"], d["net_part"]
        ok = net["use"].copy()
        if sex == "f":  # her breasts lie on the ribs, they do not pull them out
            ok &= ~((p[:, 1] > 1.13) & (p[:, 1] < 1.32) & (p[:, 2] > 0.10) & (np.abs(p[:, 0]) < 0.17))
        ids = np.where(ok)[0]
        small = np.zeros(len(p), bool)
        small[np.unique(f[np.isin(part, [1, 10, 11, 12, 13])])] = True  # head, hands and feet need a denser net

        def spread(ids: np.ndarray, n: int) -> np.ndarray:
            x, k = p[ids], [0]
            d = np.linalg.norm(x - x[0], axis=1)
            for _ in range(n - 1):
                k.append(int(d.argmax()))
                d = np.minimum(d, np.linalg.norm(x - x[k[-1]], axis=1))
            return ids[k]

        c = np.unique(np.r_[spread(ids[~small[ids]], 1300), spread(ids[small[ids]], 1500)])
        self.a, b, n = p[c], q[c], len(c)
        self.rim = d["rim"][np.argsort(d["rim"][:, 0])]
        self.sides = None
        k = np.linalg.norm(self.a[:, None] - self.a[None], axis=2) - np.eye(n) * 8e-4
        one = np.c_[np.ones(n), self.a]
        self.w = np.linalg.solve(np.block([[k, one], [one.T, np.zeros((4, 4))]]), np.r_[b, np.zeros((4, 3))])
        # The skin of the figure, to keep things under it.
        t = np.concatenate([f[:, [0, 1, 2]], f[:, [0, 2, 3]]])[np.tile(np.isin(part, [0, 1, 10, 11, 12, 13]), 2)]
        nn = ways_out(q, f)
        self.shut = q.astype(float), np.concatenate([f[:, [0, 1, 2]], f[:, [0, 2, 3]]])[np.tile(np.isin(part, [0, 1, 10, 11, 12, 13]), 2)].astype(np.int64)
        r = np.random.default_rng(5)
        area = np.linalg.norm(np.cross(q[t[:, 1]] - q[t[:, 0]], q[t[:, 2]] - q[t[:, 0]]), axis=1)
        pick = r.choice(len(t), 260000, p=area / area.sum())
        u = r.random((len(pick), 2))
        u = np.where(u.sum(1, keepdims=True) > 1, 1 - u, u)
        mix = lambda x: x[t[pick, 0]] * (1 - u.sum(1, keepdims=True)) + x[t[pick, 1]] * u[:, :1] + x[t[pick, 2]] * u[:, 1:]  # noqa: E731
        self.skin, self.out = mix(q), mix(nn)
        self.tree = cKDTree(self.skin)

    def __call__(self, x: np.ndarray) -> np.ndarray:
        x = np.asarray(x, float)
        out = np.empty((len(x), 3))
        for i in range(0, len(x), 20000):
            y = x[i : i + 20000]
            far = np.sqrt(np.maximum((y**2).sum(1)[:, None] + (self.a**2).sum(1)[None] - 2 * y @ self.a.T, 0))
            out[i : i + 20000] = far @ self.w[:-4] + self.w[-4] + y @ self.w[-3:]
        return out

    def depth(self, p: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
        """How far under the skin, in metres, minus when it sticks out. And the nearest place of the skin with its way out."""
        d, i = self.tree.query(p, workers=-1)
        within = igl.fast_winding_number(self.shut[0], self.shut[1], np.ascontiguousarray(p, float)) > 0.5
        return np.where(within, d, -d), self.skin[i], self.out[i]

    def under(self, p: np.ndarray, least: float, soft: float = 0.004) -> np.ndarray:
        """Draws in what would show through the skin. What lies near follows a little, so nothing gets a dent."""
        d, at, n = self.depth(p)
        want = np.where(d < least + soft, least + soft * np.exp((np.maximum(d, -0.05) - least - soft) / soft), d)
        near = d < least + soft
        inner = at - n * want[:, None]
        # Close under the skin a point slides along its own line, what sticks out goes to the place below its nearest skin.
        w = np.clip((least + soft - d) / soft, 0, 1)[:, None]
        return self.behind_ears(self.behind_lips(np.where(near[:, None], p * (1 - w) + inner * w, p)))

    def behind_ears(self, p: np.ndarray, back: float = 0.0035) -> np.ndarray:
        """An ear is a thin flap: what lies near would be drawn into it and look out. It stays behind the side of the head instead."""
        if self.sides is None:
            v, f = self.shut
            scene = EmbreeScene()
            TriangleMesh(scene, v[f].astype(np.float32))
            middle, step = self.rim[:, 1:].mean(0) + [0.055, -0.090], 0.001
            y, z = np.meshgrid(*(np.arange(m - 0.09, m + 0.09, step) for m in middle), indexing="ij")
            sides = []
            for s in (1, -1):
                at = np.c_[np.full(y.size, 0.4 * s), y.ravel(), z.ravel()].astype(np.float32)
                far = scene.run(at, np.tile(np.float32([-s, 0, 0]), (len(at), 1)), query="DISTANCE")
                wide = np.where(far < 1, 0.4 - far, 0).reshape(y.shape)
                head = grey_opening(wide, 45)
                spots, _ = label(wide - head > 0.004)
                ear = binary_fill_holes(binary_dilation(spots == spots[60:120, 60:120].flat[(wide - head)[60:120, 60:120].argmax()], iterations=4))
                sides.append((np.where(ear, gaussian_filter(np.minimum(wide, head), 2), 1.0), y[0, 0], z[0, 0], step))
            self.sides = sides
        out = p.copy()
        for s, (most, y0, z0, step) in zip((1, -1), self.sides):
            i, k = np.round((p[:, 1] - y0) / step).astype(int), np.round((p[:, 2] - z0) / step).astype(int)
            ok = (p[:, 0] * s > 0) & (i >= 0) & (k >= 0) & (i < most.shape[0]) & (k < most.shape[1])
            out[ok, 0] = s * np.minimum(p[ok, 0] * s, most[i[ok], k[ok]] - back)
        return out

    def behind_lips(self, p: np.ndarray, back: float = 0.0050) -> np.ndarray:
        """His front teeth would look out between the lips of the smile. They go back a little, and all around them follows."""
        x, y, z = p.T
        half = self.rim[-1, 0]
        across = np.clip((np.abs(x) - half) / 0.016, 0, 1)
        dy, dz = (np.interp(x, self.rim[:, 0], np.convolve(np.pad(self.rim[:, k], 7, "edge"), np.ones(15) / 15, "valid")) for k in (1, 2))
        deep = np.clip((z - dz + 0.034) / 0.026, 0, 1)
        share = np.exp(-(((y - dy) / 0.015) ** 2)) * deep**2 * (3 - 2 * deep) * (1 - across**2 * (3 - 2 * across))
        return np.c_[x, y, z - back * share]

    def vessels(self, x: np.ndarray, n: np.ndarray, half: np.ndarray, which: np.ndarray, least: float) -> np.ndarray:
        """Vessels keep their thickness: their middle line is carried and drawn under the skin, and the wall follows it. Point by point the
        wall would be pulled wide at the armpit and pressed flat against the skin. `half` is half the thickness, `which` the vessel."""
        mid = x - n * half[:, None]
        plain, line, h = self(x), self(mid), 1e-3
        pull = np.stack([(self(x + h * e) - plain) / h for e in np.eye(3)], 2)
        u, s, t = np.linalg.svd(pull)
        w = np.clip((s[:, 0] / np.maximum(s[:, 2], 1e-3) - 1.25) / 0.5, 0, 1)[:, None]
        wall = plain * (1 - w) + (line + np.einsum("nij,njk,nk->ni", u, t, n) * half[:, None]) * w
        move = self.under(line, least + half) - line
        # Neighbours on the same vessel move together, so no ring of it is bent.
        far, near = cKDTree(np.c_[x, which * 10.0]).query(np.c_[x, which * 10.0], k=16, distance_upper_bound=0.05, workers=-1)
        share = np.where(np.isfinite(far), np.exp(-((far / 0.012) ** 2)), 0)
        return wall + (np.r_[move, np.zeros((1, 3))][near] * share[..., None]).sum(1) / share.sum(1, keepdims=True)

    def straight(self, x: np.ndarray, whole: np.ndarray | None = None) -> np.ndarray:
        """One bone, moved, turned and stretched as a whole, so that a straight bone stays straight."""
        whole = x if whole is None else whole
        a = np.c_[whole, np.ones(len(whole))]
        m = np.linalg.lstsq(a, self(whole), rcond=None)[0]
        return np.c_[x, np.ones(len(x))] @ m
