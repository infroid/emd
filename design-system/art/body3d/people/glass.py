"""The figure without hems and folds, for the body of glass.

    python glass.py <work> f|m        writes <work>/glass_<f|m>.npz
"""

import json
import sys
from pathlib import Path

import numpy as np
import pymeshlab
import trimesh
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from skimage.measure import marching_cubes

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from rays import cast, scene  # noqa: E402

WORK, key = Path(sys.argv[1]), sys.argv[2]
L = json.loads((HERE / "marks.json").read_text())[key]

z = np.load(WORK / f"{key}_mesh.npz")
v, f = z["v"].astype(float), z["f"]
S, off = float(z["scale"]), z["off"]
neck = L["neck"] * S + off[1]
# as distances in space, melted: everything narrower than a finger's breadth goes, hands and feet less
st = 0.003
lo = v.min(0) - 0.03
n = np.ceil((np.array([v[:, 0].max(), neck + 0.06, v[:, 2].max()]) + 0.03 - lo) / st).astype(int)
yy, xx = np.meshgrid(lo[1] + np.arange(n[1]) * st, lo[0] + np.arange(n[0]) * st, indexing="ij")
s = scene(v, f)
o = np.c_[xx.ravel(), yy.ravel(), np.full(xx.size, lo[2] - 0.1)]
solid = np.zeros((n[1], n[0], n[2]), "i1")
at = o.copy()
way = np.tile([0, 0, 1.0], (len(o), 1))
live = np.arange(len(o))
flip = np.zeros((len(o), n[2] + 1), "i1")
for _ in range(24):
    i, t, _, _ = cast(s[0], at[live], way[live])
    h = i >= 0
    live, t = live[h], t[h]
    if not len(live):
        break
    at[live, 2] += t + 1e-5
    k = np.clip(np.ceil((at[live, 2] - lo[2]) / st).astype(int), 0, n[2])
    np.add.at(flip, (live, k), 1)
solid = (np.cumsum(flip[:, : n[2]], 1) % 2 == 1).reshape(n[1], n[0], n[2])
g = (distance_transform_edt(~solid) - distance_transform_edt(solid)).astype("f4") * st
soft = lambda q: gaussian_filter(g, q)
a, b = soft(4.2), soft(1.4)
Y = yy[:, :1, None]
X = abs(xx)[:, :, None]
hand = np.clip((X - (L["hand_x"] - 0.01)) / 0.02, 0, 1) * (1 - np.clip((Y - 0.78) / 0.05, 0, 1))
foot = 1 - np.clip((Y - 0.10) / 0.06, 0, 1)
fine = np.maximum(hand, foot)
phi = gaussian_filter(a * (1 - fine) + b * fine, 0.8) - 0.0008
V, F, _, _ = marching_cubes(np.pad(phi, 1, constant_values=0.01), 0.0)
V = (V - 1) * st
V = np.c_[V[:, 1], V[:, 0], V[:, 2]] + lo
F = F[:, ::-1] if (np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]) * (V[F].mean(1) - V.mean(0))).sum() < 0 else F
m = trimesh.Trimesh(V, F, process=False)
c = max(trimesh.graph.connected_components(m.face_adjacency, nodes=np.arange(len(F))), key=len)
m = m.submesh([c], append=True, repair=False)
ms = pymeshlab.MeshSet()
ms.add_mesh(pymeshlab.Mesh(np.array(m.vertices), np.array(m.faces)))
ms.meshing_decimation_quadric_edge_collapse(targetfacenum=16000, preservenormal=True)
q = ms.current_mesh()
V2, F2 = q.vertex_matrix(), q.face_matrix()
at_ = lambda p: map_coordinates(phi, np.stack([(p[:, 1] - lo[1]) / st, (p[:, 0] - lo[0]) / st, (p[:, 2] - lo[2]) / st]), order=1, mode="nearest")
N2 = np.stack([at_(V2 + e) - at_(V2 - e) for e in np.eye(3) * st * 2], 1)
N2 /= np.maximum(np.linalg.norm(N2, axis=1, keepdims=True), 1e-9)
np.savez(WORK / f"glass_{key}.npz", v=V2, f=F2, n=N2, neck=neck)
print(len(V2), len(F2), "neck", neck)
