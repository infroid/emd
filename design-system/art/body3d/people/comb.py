"""Closes the gaps between loose strands of hair and the head, so that no light falls through: the drawing shows one full head of hair.

    python comb.py <work> f|m        changes <work>/<f|m>_mesh.npz, before tint.py. `comb` in marks.json says how far down and forward it goes

What closes a gap lies a little under the strands and is a part of its own, the strands stay as they are.
"""

import json
import sys
from pathlib import Path

import igl
import numpy as np
from scipy.ndimage import distance_transform_edt, gaussian_filter
from skimage.measure import marching_cubes

HERE = Path(__file__).resolve().parent
STEP, GAP, UNDER = 0.002, 0.013, 0.003  # metres

if __name__ == "__main__":
    path = Path(sys.argv[1]) / f"{sys.argv[2]}_mesh.npz"
    low, front = json.loads((HERE / "marks.json").read_text())[sys.argv[2]]["comb"]
    z = dict(np.load(path))
    v, f = z["v"], z["f"]
    if "combed" in z:
        v, f = v[: z["combed"][0]], f[: z["combed"][1]]
    top = f[(v[f][..., 1] > low - 0.05).all(1)]
    ids, back = np.unique(top, return_inverse=True)
    lo, hi = v[ids].min(0) - 0.03, v[ids].max(0) + 0.03
    n = np.ceil((hi - lo) / STEP).astype(int)
    grid = np.stack(np.meshgrid(*[lo[k] + np.arange(n[k]) * STEP for k in range(3)], indexing="ij"), -1)
    full = (igl.fast_winding_number(v[ids].astype(float), back.reshape(-1, 3).astype(np.int64), grid.reshape(-1, 3).astype(float)) > 0.5).reshape(n)
    wide = distance_transform_edt(~full, sampling=STEP) <= GAP
    closed = distance_transform_edt(wide, sampling=STEP) > GAP + UNDER
    v2, f2, _, _ = marching_cubes(gaussian_filter(closed.astype("f4"), 1.2), 0.5)
    at = np.round(v2).astype(int)
    out = ~full[at[:, 0], at[:, 1], at[:, 2]]
    v2 = lo + v2 * STEP
    out &= (v2[:, 1] > low) & (v2[:, 2] < front)
    f2 = f2[out[f2].any(1)][:, ::-1]
    use, back = np.unique(f2, return_inverse=True)
    z["combed"] = np.array([len(v), len(f)])
    z["v"], z["f"] = np.r_[v, v2[use].astype(v.dtype)], np.r_[f, (back.reshape(-1, 3) + len(v)).astype(f.dtype)]
    np.savez(path, **z)
    print("closed", len(f2), "faces", f"{(closed & ~full).sum() * STEP**3 * 1e6:.0f} ml")
