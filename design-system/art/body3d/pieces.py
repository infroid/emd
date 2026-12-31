"""Every bone, muscle and vessel of the measured man as a light piece of its own, still in his body.

    python -I pieces.py <downloads> <work>

Reads BodyParts3D (DBCLS, CC BY 4.0) and writes <work>/man.npz (his skin and every surface as it was measured) and <work>/pieces.npz
(the same bones, muscles and vessels with fewer triangles, but with the curves of the full ones). Names and kinds go to <work>/man.json.
"""

import collections
import json
import multiprocessing
import re
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import igl  # noqa: E402
import numpy as np  # noqa: E402
from scipy.ndimage import distance_transform_edt, gaussian_filter  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402

BONE = {"bone organ", "cartilage organ", "intervertebral disk"}
MUSCLE = {"muscle organ", "zone of muscle organ", "musculature"}
ARTERY = {"artery", "segment of arterial tree organ", "arterial trunk"}
VEIN = {"vein", "segment of venous tree organ", "venous trunk"}
ALSO_MUSCLE = r"head of (left|right)|part of (left|right) (trapezius|pectoralis|deltoid)|trapezius|calcaneal tendon|iliotibial|linea alba|retinaculum|tendinous arch|interosseous membrane|intermediate tendon|tendon of|plantar ligament"
NOT_MUSCLE = r"papillary|arter|vein"
HEART = r"coronary|cardiac vein|interventricular|marginal|atrial|conus|ventricular"  # these go with the heart


WRONG = {"FJ2190"}  # "Right fibular vein", but it lies on the left thigh
RENAMED = {  # named after a vessel of another place: the name here says where they lie and what they start from
    "FJ2041": "Anterior segmental branch of right renal artery",  # was: of the lung
    "FJ2044": "Anterior segmental branch of right renal artery",
    "FJ2093": "Left fibular artery",  # was: of the toes, but it runs down along the outer shin bone to the heel
    "FJ2197": "Right fibular artery",
    "FJ2091": "Branch of left lateral circumflex femoral artery",  # was: of the heel
    "FJ2195": "Branch of right lateral circumflex femoral artery",
    "FJ2058": "Perforating artery of right foot",  # was: of the thigh
    "FJ2064": "Perforating artery of left foot",
    "FJ2318": "Set of digital arteries of left hand",  # was: of the toes
    "FJ2346": "Set of digital arteries of right hand",
    "FJ2186": "Dorsal metatarsal vein of left foot",  # was: of the hand
    "FJ2199": "Dorsal metatarsal vein of right foot",
    "FJ2100": "Perforating vein of left foot",  # was: of the thigh
    "FJ2119": "Perforating vein of left foot",
    "FJ2138": "Perforating vein of right foot",
    "FJ2174": "Perforating vein of right foot",
}


def read(src: Path) -> tuple[list[dict], np.ndarray, np.ndarray, np.ndarray]:
    groups, name = collections.defaultdict(set), {}
    for line in (src / "isa_element_parts.txt").read_text().splitlines()[1:]:
        c, n, f = line.split("\t")[:3]
        groups[c].add(f)
        name[c] = n
    of = collections.defaultdict(list)
    for c, files in groups.items():
        for f in files:
            of[f].append((len(files), name[c]))
    points, faces, about, seen = [], [], [], 0
    with zipfile.ZipFile(src / "isa_BP3D_4.0_obj_99.zip") as z:
        for path in sorted(z.namelist()):
            if not path.endswith(".obj"):
                continue
            text = z.read(path).decode("ascii", "ignore").splitlines()
            file = path.split("/")[-1][:-4]
            own = next((x.split(":", 1)[1].strip() for x in text[:20] if "English name" in x), "") or min(of[file])[1].capitalize()
            own = RENAMED.get(file, own)
            v = np.array([x.split()[1:4] for x in text if x.startswith("v ")], float) / 1000
            f = np.array([[k.split("/")[0] for k in x.split()[1:4]] for x in text if x.startswith("f ")], int) - 1
            points.append(np.c_[v[:, 0], v[:, 2], -v[:, 1]])  # x+ to his left, y up, z to the front
            faces.append(f + seen)
            about.append({"file": file, "name": own, "groups": sorted({n for _, n in of[file]}), "at": [seen, seen + len(v)]})
            seen += len(v)
    return about, np.concatenate(points), np.concatenate(faces), np.repeat(np.arange(len(faces)), [len(f) for f in faces])




def kind(a: dict) -> str:
    g, n = set(a["groups"]), a["name"].lower()
    if a["file"] in WRONG:
        return "left out"
    if n in ("skin", "hair of head", "eyebrow", "pubic hair", "external ear", "lip"):
        return "skin"
    if "penis" in n or n.startswith("glans"):
        return "left out"
    if n.startswith("hepatovenous"):
        return "organ"
    if "tooth" in g:
        return "tooth"
    if g & ARTERY or "arter" in n or "palmar arch" in n or "aorta" in n:
        return "artery"
    if g & VEIN or "vein" in n or "venous" in n:
        return "vein"
    if g & BONE and "larynx" not in n or re.search("sternum|manubrium|xiphoid|costal cartilage", n):
        return "bone"
    if (g & MUSCLE or re.search(ALSO_MUSCLE, n)) and not re.search(NOT_MUSCLE, n):
        return "muscle"
    return "organ"


BUDGET = {"bone": (60, 5600), "tooth": (90, 2500), "muscle": (60, 3600)}
FLAT = r"iliotibial tract|calcaneal tendon"
TUBE = (24, 48, 96, 150, 220, 320, 460, 680, 1000, 1500, 2200, 3200, 4500, 6000)
FULL: dict = {}


def tube(v: np.ndarray, f: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """A vessel with as few triangles as it can have and still be round. A fixed number of them turns a long thin one into a flat ribbon."""
    q = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    thick = abs((v[f[:, 0]] * q).sum()) / 6 * 2 / max(np.linalg.norm(q, axis=1).sum() / 2, 1e-12)
    for many in TUBE:
        p, t = clay.fewer(v, f, many)
        if len(t) and np.quantile(igl.point_mesh_squared_distance(v, p, t)[0], 0.99) ** 0.5 < np.clip(0.45 * thick, 2.5e-4, 7e-4):
            break
    return p, t


def band(v: np.ndarray, f: np.ndarray, many: int) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """A flat tendon as one smooth sheet. As measured, its two sides cross in many places, and the inner one shows as a dark patch."""
    step, shut, thick = 0.0012, 0.006, 0.0013
    low, shape = clay.block(v, step, 0.012)
    grid = np.stack(np.meshgrid(*(np.arange(n) for n in shape), indexing="ij"), -1) * step + low
    far = cKDTree(clay.dots(v, f, step / 2)[0]).query(grid.reshape(-1, 3), distance_upper_bound=shut * 1.2, workers=-1)[0].reshape(shape)
    x = clay.Form(gaussian_filter(shut - distance_transform_edt(far < shut) * step - thick, 1.5), low, step)
    p, t = clay.skin(x, many)
    return p, t, x.normal(p)


def one(job: tuple[int, str, int]) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    i, what, many = job
    f = FULL["f"][FULL["k"] == i]
    used, back = np.unique(f, return_inverse=True)
    v, f = FULL["v"][used], back.reshape(-1, 3)
    n = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    nn = np.zeros_like(v)
    for k in range(3):
        np.add.at(nn, f[:, k], n)
    if re.search(FLAT, FULL["names"][i].lower()):
        p, t, m = band(v, f, many)
        return p, t, m, np.ones(len(p))
    # The same place can stand several times in the file: its normals are added up, so nothing shows as a crease.
    _, same = np.unique(np.round(v / 1e-5).astype(np.int64), axis=0, return_inverse=True)
    same = same.ravel()
    total = np.stack([np.bincount(same, nn[:, k]) for k in range(3)], 1)
    place = np.stack([np.bincount(same, v[:, k]) for k in range(3)], 1) / np.bincount(same)[:, None]
    f = same[f]
    f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
    total /= np.maximum(np.linalg.norm(total, axis=1, keepdims=True), 1e-15)
    p, t = clay.fewer(place, f, many) if many else tube(place, f)
    d, j = cKDTree(place).query(p, k=min(4, len(place)))
    # Only from points that look the same way: in a flat muscle the nearest one can lie on its other side.
    own = np.zeros_like(p)
    turn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]])
    for k in range(3):
        np.add.at(own, t[:, k], turn)
    own /= np.maximum(np.linalg.norm(own, axis=1, keepdims=True), 1e-15)
    w = (np.einsum("ijk,ik->ij", total[j], own) > 0.2) / (d + 2e-4)
    m = (total[j] * w[..., None]).sum(1)
    size = np.linalg.norm(m, axis=1, keepdims=True)
    m = np.where(size > 1e-6, m / np.maximum(size, 1e-6), own)
    # How thick it is here: a tendon is thin where its muscle is full. Used for the colour.
    c = place.mean(0)
    axis = np.linalg.svd((place - c)[:: max(1, len(place) // 3000)], full_matrices=False)[2][0]
    s = (place - c) @ axis
    bins = np.clip(((s - s.min()) / max(np.ptp(s), 1e-9) * 24).astype(int), 0, 23)
    count = np.maximum(np.bincount(bins, minlength=24), 1)
    mid = np.stack([np.bincount(bins, place[:, k], 24) for k in range(3)], 1) / count[:, None]
    girth = np.sqrt(np.bincount(bins, ((place - mid[bins]) ** 2).sum(1), 24) / count)
    at = np.clip(((p - c) @ axis - s.min()) / max(np.ptp(s), 1e-9) * 24, 0, 23.99)
    long = np.ptp(s) / max(np.median(girth) * 2, 1e-6)
    full = np.interp(at, np.arange(24) + 0.5, girth / girth.max()) if long > 3.2 else np.ones(len(p))
    return p, t, m, full


if __name__ == "__main__":
    src, work = Path(sys.argv[1]) / "bp3d", Path(sys.argv[2])
    work.mkdir(parents=True, exist_ok=True)
    about, v, f, k = read(src)
    for a in about:
        a["kind"] = kind(a)
    np.savez(work / "man.npz", v=v.astype(np.float32), f=f.astype(np.int32), k=k.astype(np.int16))
    (work / "man.json").write_text(json.dumps(about))
    FULL |= {"v": v, "f": f, "k": k, "names": [a["name"] for a in about]}
    area = np.bincount(k, np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1) / 2, len(about))
    jobs = []
    for i, a in enumerate(about):
        if a["kind"] in BUDGET:
            wide = "external oblique" in a["name"].lower()  # thin and wide, with a jagged edge: it needs more
            few, more = BUDGET[a["kind"]]
            jobs.append((i, a["kind"], min(9000 if wide else 6000, int((2.2 if wide else 1) * (few + more * area[i] ** 0.55)))))
        elif a["kind"] in ("artery", "vein"):
            jobs.append((i, a["kind"], 0))
    jobs.sort(key=lambda j: -np.sum(k == j[0]))
    with multiprocessing.get_context("fork").Pool(4) as pool:
        made = pool.map(one, jobs, chunksize=4)
    order = sorted(range(len(jobs)), key=lambda q: jobs[q][0])
    off = np.cumsum([0, *(len(made[q][0]) for q in order)])
    np.savez(
        work / "pieces.npz", v=np.concatenate([made[q][0] for q in order]), n=np.concatenate([made[q][2] for q in order]), full=np.concatenate([made[q][3] for q in order]),
        f=np.concatenate([made[q][1] + o for q, o in zip(order, off)]), who=np.array([jobs[q][0] for q in order]), points=off, faces=np.cumsum([0, *(len(made[q][1]) for q in order)]),
    )  # fmt: skip
    total = collections.Counter()
    for q in order:
        total[jobs[q][1]] += len(made[q][1])
    print(collections.Counter(a["kind"] for a in about), total)
