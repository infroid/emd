"""Lays the finer head on the body and makes one skin of both, then calms the places where the drawing has only cloth.

    python fuse.py <weights> <work> f|m        reads marks.json, writes <work>/<f|m>_mesh.npz in metres, feet at 0
"""

import json
import sys
import time
from pathlib import Path

import numpy as np
import torch
import trimesh
from scipy.ndimage import maximum_filter, minimum_filter
from scipy.sparse import coo_matrix
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import shape  # noqa: E402
from rays import normals  # noqa: E402

WEIGHTS, WORK, key = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
L = json.loads((HERE / "marks.json").read_text())[key]

def melt(v, f, much, times, force):
    """Goes towards the middle of its neighbours, again and again, where `much` is over 0."""
    ids, back = np.unique(f[(much[f] > 0).any(1)], return_inverse=True)
    g = back.reshape(-1, 3)
    e = np.concatenate([g[:, [0, 1]], g[:, [1, 2]], g[:, [2, 0]]])
    a = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(ids),) * 2).tocsr()
    a = ((a + a.T) > 0).astype(float)
    many, u, w = np.asarray(a.sum(1)), v[ids], much[ids][:, None]
    for _ in range(times):
        u = u + w * force * ((a @ u) / many - u)
    v[ids] = u


def load(k):
    z = np.load(WORK / f"{k}.npz")
    m = trimesh.Trimesh(z["v"], z["f"], process=False)
    c = max(trimesh.graph.connected_components(m.face_adjacency, nodes=np.arange(len(m.faces))), key=len)
    m = m.submesh([c], append=True, repair=False)
    return np.array(m.vertices), np.array(m.faces)


bv, bf = load(key)
hv, hf = load(key + "_face")
bn, hn = normals(bv, bf), normals(hv, hf)
# lay the head on the head: size, turn, place
hs, hb = L["head_marks"], L["head_body"]
a, b = np.array(hs, float), np.array(hb, float)


def sim(a, b, w=None):
    w = np.ones(len(a)) if w is None else w
    w = w / w.sum()
    ma, mb = w @ a, w @ b
    u, s, vt = np.linalg.svd(((a - ma) * w[:, None]).T @ (b - mb))
    D = np.diag([1, 1, np.sign(np.linalg.det(u @ vt))])
    R = (u @ D @ vt).T
    c = (s * np.diag(D)).sum() / (w @ ((a - ma) ** 2).sum(1))
    return c, R, mb - c * R @ ma


c, R, t = sim(a, b)
tree = cKDTree(bv)
r = np.random.default_rng(0)
for i in range(60):
    x = c * hv @ R.T + t
    pick = r.choice(np.where((x[:, 1] > L["neck"] - 0.02))[0], 12000)
    d, j = tree.query(x[pick])
    ok = (d < max(0.05 * 0.93**i, 0.012)) & ((bn[j] * (hn[pick] @ R.T)).sum(1) > 0.6)
    c, R, t = sim(hv[pick][ok], bv[j][ok])
x = c * hv @ R.T + t
up = x[:, 1] > L["neck"]
print(
    "head laid on: size",
    round(c, 3),
    "mm off",
    np.round(1000 * np.quantile(tree.query(x[up])[0], [0.5, 0.9]), 1),
    "turn",
    np.round(np.degrees(np.arccos((np.trace(R) - 1) / 2)), 1),
    flush=True,
)
db, dh = (shape.held(WEIGHTS, torch.tensor(np.load(WORK / f"{k}.npz")["latent"])) for k in (key, key + "_face"))
lo, hi = np.minimum(bv.min(0), x[up].min(0)) - 0.02, np.maximum(bv.max(0), x[up].max(0)) + 0.02
y0, y1 = L["neck"] - L.get("band", 0.012), L["neck"] + L.get("band", 0.012)
Rt, tt = torch.tensor(R, dtype=torch.float32), torch.tensor(t, dtype=torch.float32)


@torch.inference_mode()
def ask(p):
    p = torch.tensor(p, dtype=torch.float32)
    w = ((p[:, 1] - y0) / (y1 - y0)).clamp(0, 1)
    w = w * w * (3 - 2 * w)
    out = torch.zeros(len(p))
    for f, much in ((db.ask, 1 - w), (lambda q: dh.ask(((q - tt) @ Rt) / c), w)):
        i = torch.nonzero(much)[:, 0]
        if len(i):
            out[i] += much[i] * torch.cat([f(q) for q in p[i].split(40000)])
    return out.numpy()


t0 = time.time()
step = 0.024
n = np.ceil((hi - lo) / step).astype(int)
axes = lambda n: [lo[k] + np.arange(n[k] + 1) * step for k in range(3)]
G = np.stack(np.meshgrid(*axes(n), indexing="ij"), -1).reshape(-1, 3)
g = ask(G).reshape(n + 1)
while step > 0.0024:
    near = (maximum_filter(g, 3) > 0) & (minimum_filter(g, 3) < 0)
    I = np.argwhere(near) * 2
    step /= 2
    n = n * 2
    g2 = np.repeat(np.repeat(np.repeat(g, 2, 0), 2, 1), 2, 2)[: n[0] + 1, : n[1] + 1, : n[2] + 1].copy()
    nr = np.zeros(g2.shape, bool)
    for d in np.ndindex(3, 3, 3):
        J = I + np.array(d) - 1
        J = J[((J >= 0) & (J <= n)).all(1)]
        nr[J[:, 0], J[:, 1], J[:, 2]] = True
    J = np.argwhere(nr)
    g2[nr] = ask(lo + J * step)
    g = g2
    print("step", step, len(J), round(time.time() - t0), "s", flush=True)
v, f, _, _ = marching_cubes(g, 0.0)
v = lo + v * step
f = f[:, ::-1]
m = trimesh.Trimesh(v, f, process=False)
cc = sorted(trimesh.graph.connected_components(m.face_adjacency, nodes=np.arange(len(f))), key=len, reverse=True)
print("pieces", [len(q) for q in cc[:5]])
m = m.submesh([cc[0]], append=True, repair=False)
trimesh.smoothing.filter_taubin(m, iterations=10)
v = np.array(m.vertices)
f = np.array(m.faces)
for (mid, reach), many in L.get("smooth", []):  # places of the raw shape
    melt(v, f, np.clip(1.6 - 1.6 * np.linalg.norm((v - mid) / reach, axis=1), 0, 1), many, 0.8)
S = L["tall"] / (L["crown"] - L["floor"])
off = np.array([-L["mid"] * S, -L["floor"] * S, 0.0])
v = v * S + off
for (mid, reach), many in L.get("calm", []):  # and in metres
    melt(v, f, np.clip(1.5 - 1.5 * np.linalg.norm((v - mid) / reach, axis=1), 0, 1), many, 0.9)
np.savez(WORK / f"{key}_mesh.npz", v=v.astype("f4"), f=f.astype("i4"), scale=S, off=off)
print("net", len(v), len(f), round(time.time() - t0), "s")
