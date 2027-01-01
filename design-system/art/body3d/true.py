"""Every part once more, alone and as it was measured, for the page that shows nothing else.

    python -I true.py <downloads> <work> [name ...]        writes <work>/true/<layer>_<part>[_left].npz

Bones, muscles and vessels come from BodyParts3D at more than twice the triangles of the body, brain, lungs and liver from the Human Reference
Atlas. Each point carries its natural colour, how its tissue looks (tissue.py) and, for fibres, where across and along them it lies.
"""

import json
import multiprocessing
import re
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import numpy as np  # noqa: E402
import pieces  # noqa: E402
import pymeshlab  # noqa: E402
from clay3d import linear, ramp  # noqa: E402
from embreex.mesh_construction import TriangleMesh  # noqa: E402
from embreex.rtcore_scene import EmbreeScene  # noqa: E402
from layers import PALE, ways  # noqa: E402
from names import ORGANS, OWN_RIGHT, blood, named, side  # noqa: E402
from organs import Man  # noqa: E402
from pack import in_order  # noqa: E402
from scipy.sparse import coo_matrix, diags  # noqa: E402
from scipy.sparse.csgraph import connected_components  # noqa: E402
from scipy.sparse.linalg import cg  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402
from ship import slug  # noqa: E402
from sources import Glb  # noqa: E402
from organs import TISSUE  # noqa: E402
from tissue import NAMES, REAL, far, tissue, tone  # noqa: E402
from rest import beside  # noqa: E402  after tissue: drawing adds colours of its own

FULL = pieces.FULL
MEN: list[Man] = []
FLESH = linear("#A83E37")
PALE_END, RED_END = linear("#FBEFE2"), linear("#F4AC9E")  # as drawn.py paints a muscle, from its tendon to its middle
# Bones that a muscle can hold on to, as groups: its fibres run from one group to another.
GROUPS = [
    ("hand", r"metacarp|phalanx|carpal|capitate|hamate|lunate|pisiform|scaphoid|trapezi|trapezoid|triquetr"),
    ("foot", r"metatars|calcane|talus|cuboid|cuneiform bone|navicular|sesamoid"),
    ("leg", r"tibia|fibula|patella"),
    ("thigh", r"femur"),
    ("pelvis", r"hip bone|sacrum|coccyx"),
    ("forearm", r"radius|ulna"),
    ("arm", r"humerus"),
    ("blade", r"scapula|clavicle"),
    ("head", r"frontal|parietal|occipital|temporal|sphenoid|ethmoid|maxilla|mandible|zygomatic|hyoid"),
    ("trunk", r"."),
]
ATLAS = {"brain": ("f-brain", 64000), "lungs": ("f-lung", 28000), "liver": ("f-liver", 16000)}
ARM = "^left (humerus|radius|ulna|scapula|capitate|hamate|lunate|scaphoid|pisiform|trapez)|^left .*metacarpal bone$|phalanx of left (thumb|.* finger)$"
LEG = "^left (femur|patella|tibia|fibula|talus|calcaneus|cuboid)$|^left .*(cuneiform|metatarsal) bone$|^navicular bone of left|phalanx of left .*toe$"
HEAD = "^(frontal|occipital|sphenoid) bone$|(parietal|temporal|zygomatic) bone$|maxilla$|mandible$|tooth$"
BESIDE = {  # a thin part says little alone: on its page the measured neighbours stand there too, pale. Then its turn to the left and to the front,
    # and how much longer than the part they are
    "nerves_middle_arm_nerve": (ARM, 0, 0), "nerves_funny_bone_nerve": (ARM, 0, 0), "nerves_back_of_arm_nerve": (ARM, 150, 0),
    "nerves_front_upper_arm_nerve": ("^left (humerus|radius|ulna|scapula)$", 0, 0),
    "nerves_arm_nerve_network": ("^left (humerus|scapula|clavicle|first rib)$|(cervical|first thoracic|second thoracic) vertebra$|^atlas$|^axis$", 0, 0),
    "nerves_sciatic_nerve": (f"{LEG}|^left hip bone$|^sacrum$", 180, 0), "nerves_calf_nerve": (LEG, 165, 0), "nerves_shin_nerve": (LEG, 30, 0),
    "nerves_front_thigh_nerve": (f"{LEG}|^left hip bone$|lumbar vertebra$|^sacrum$", 0, 0), "nerves_inner_thigh_nerve": ("^left (hip bone|femur)$|lumbar vertebra$|^sacrum$", 0, 0),
    "nerves_vagus_nerve": ("^(trachea|esophagus|stomach)$|main bronchus", 0, 0), "nerves_breathing_nerve": ("^(diaphragm|trachea|atlas|axis)$|cervical vertebra$|main bronchus", 0, 0, 0.16),
    "nerves_nerves_between_the_ribs": (r" rib$|thoracic vertebra$|manubrium|sternum$|costal cartilage", 0, 0),
    "muscles_eye_muscles": ("^left (sclera|cornea)$", 55, 8), "muscles_temple_muscle": (HEAD, 62, 0, 9), "muscles_chewing_muscle": (HEAD, 62, 0, 9),
}  # fmt: skip
MANY = {"heart": 62000, "small_bowel": 36000, "large_bowel": 36000, "female": 26000, "male": 24000, "testes": 24000, "mouth": 30000, "windpipe": 26000}
STEM = "pons|pontine|medull|midbrain|tegment|collicul|peduncle|chiasm|nucle|thalam|callos|fornix|commiss"


def links(f, n):
    """Which points are neighbours."""
    e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    m = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
    return ((m + m.T) > 0).astype(float)


def same_place(v, step=2e-5):
    """In the sources one place often stands several times: gives each point the number of its place."""
    return np.unique(np.round(v / step).astype(np.int64), axis=0, return_inverse=True)[1].ravel()


def lumps(v, f):
    """The loose pieces of a net: a number for each point."""
    at = same_place(v)
    return connected_components(links(at[f], at.max() + 1), directed=False)[1][at]


def fibres(v, f, ends=None):
    """Two numbers across the fibres and one along them, in metres. They run from where the muscle begins to where it ends, like water would."""
    out = np.zeros((len(v), 3))
    link = links(f, len(v))
    many, who = connected_components(link, directed=False)
    link = link.tocoo()
    for k in range(many):
        ids = np.where(who == k)[0]
        x, n = v[ids], len(ids)
        if n < 12:
            out[ids] = x
            continue
        new = np.full(len(v), -1)
        new[ids] = np.arange(n)
        e = (link.row < link.col) & (who[link.row] == k)
        a, b = new[link.row[e]], new[link.col[e]]
        m, step = len(a), x[b] - x[a]
        long = np.linalg.norm(step, axis=1) + 1e-9
        axes = np.linalg.svd(x - x.mean(0), full_matrices=False)[2]
        s = (x - x.mean(0)) @ axes[0]
        first, last = s < np.quantile(s, 0.04), s > np.quantile(s, 0.96)
        if ends is not None and (ends[ids] == 0).sum() > 4 and (ends[ids] == 1).sum() > 4:
            first, last = ends[ids] == 0, ends[ids] == 1
        slope = coo_matrix((np.r_[np.ones(m), -np.ones(m)], (np.r_[np.arange(m), np.arange(m)], np.r_[b, a])), shape=(m, n)).tocsr()
        water = slope.T @ diags(1 / long) @ slope
        hold = 1e3 / long.mean()
        height = cg(water + diags((first | last) * hold), last * hold, rtol=1e-6, maxiter=4000)[0]
        # The way of the fibres at each point: where the height grows fastest, melted a little.
        w = np.zeros((n, 3))
        for end in (a, b):
            np.add.at(w, end, step * ((height[b] - height[a]) / long**2)[:, None])
        near = links(new[f[who[f[:, 0]] == k]], n)
        count = np.maximum(np.asarray(near.sum(1)), 1)
        w /= np.maximum(np.linalg.norm(w, axis=1, keepdims=True), 1e-12)
        for _ in range(12):
            w = 0.4 * w + 0.6 * (near @ w) / count
            w /= np.maximum(np.linalg.norm(w, axis=1, keepdims=True), 1e-9)
        way = w[a] + w[b]
        way /= np.maximum(np.linalg.norm(way, axis=1, keepdims=True), 1e-9)
        along = (step * way).sum(1)
        mean = w.mean(0)
        mean /= np.linalg.norm(mean) + 1e-9
        u = np.cross(mean, axes[2] if abs(mean @ axes[2]) < 0.8 else axes[1])
        u /= np.linalg.norm(u)
        rest = step - along[:, None] * way
        for i, much in enumerate((rest @ u, rest @ np.cross(mean, u), along)):
            q = cg(water + diags(np.full(n, 1e-6 / long.mean())), slope.T @ (much / long), rtol=1e-5, maxiter=3000)[0]
            out[ids, i] = q - q.mean() + (k % 97) * 0.013
    return out


def fewer(v, f, many):
    """Keeps open edges where they are. (The one in clay3d.py wants a closed net.)"""
    ms = pymeshlab.MeshSet()
    ms.add_mesh(pymeshlab.Mesh(v * 1000, f))
    ms.meshing_decimation_quadric_edge_collapse(targetfacenum=many, preserveboundary=True, boundaryweight=2, preservenormal=True, planarquadric=True)
    m = ms.current_mesh()
    return m.vertex_matrix() / 1000, m.face_matrix()


def lean(v, f, n, many, *more):
    """Only what can be seen from outside, with fewer triangles. What the points carry comes from the full net."""
    scene, r = EmbreeScene(), np.random.default_rng(3)
    TriangleMesh(scene, v[f].astype("f4"))
    mid, out = v[f].mean(1), np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-15)
    free = np.zeros(len(f), bool)
    for _ in range(40):
        w = out + r.normal(size=out.shape) * 0.55
        w /= np.linalg.norm(w, axis=1, keepdims=True)
        i = np.where(~free)[0]
        free[i] = scene.run((mid[i] + out[i] * 2e-5).astype("f4"), w[i].astype("f4"), query="DISTANCE") > 1e3
    link, seen = links(f, len(v)), np.zeros(len(v))
    seen[f[free].ravel()] = 1
    for _ in range(2):
        seen = np.maximum(seen, (link @ seen) > 0)
    used, back = np.unique(f[seen[f].all(1)], return_inverse=True)
    p, t = fewer(v[used], back.reshape(-1, 3), many)
    d, j = cKDTree(v[used]).query(p, k=4, workers=-1)
    w = 1 / (d + 1e-5)
    w /= w.sum(1, keepdims=True)
    m, *more = ((x[used][j] * w[..., None]).sum(1) for x in (n, *more))
    return p, t, m / np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9), *more


def rounder(v, f, n, x, many):
    """Four triangles for each, on a curved face between its corners, for parts that were measured coarsely. The corners stay where they were."""
    e, k = np.unique(np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1), axis=0, return_inverse=True)
    k, (a, b) = k.ravel().reshape(3, -1).T + len(v), e.T
    mid = (v[a] + v[b]) / 2
    on = lambda c: mid - ((mid - v[c]) * n[c]).sum(1, keepdims=True) * n[c]  # noqa: E731
    p = mid * 0.4 + 0.3 * (on(a) + on(b))
    off, most = np.linalg.norm(p - mid, axis=1, keepdims=True), 0.18 * np.linalg.norm(v[a] - v[b], axis=1, keepdims=True)
    p = mid + (p - mid) * np.minimum(1, most / np.maximum(off, 1e-12))
    m = n[a] + n[b]
    m /= np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9)
    w, m, y = np.r_[v, p], np.r_[n, m], np.r_[x, (x[a] + x[b]) / 2]
    g = np.concatenate([np.c_[f[:, 0], k[:, 0], k[:, 2]], np.c_[f[:, 1], k[:, 1], k[:, 0]], np.c_[f[:, 2], k[:, 2], k[:, 1]], k])
    if len(g) <= many * 1.15:
        return w, g, m, y
    q, t = clay.fewer(w, g, many)
    d, j = cKDTree(w).query(q, k=3)
    c = 1 / (d + 1e-6)
    c /= c.sum(1, keepdims=True)
    o = (m[j] * c[..., None]).sum(1)
    return q, t, o / np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-9), (y[j] * c).sum(1)


def save(layer, plain, medical, where, v, f, n, c, look, run=None, turn=(0, 0), file="") -> str:
    if (key := slug(layer, plain)) in BESIDE:
        words, *turn = BESIDE[key]
        there = beside(MEN[0], v, words, 14000 if "rib$" in words or words == HEAD else 9000, *turn[2:])
        turn = turn[:2]
        pale, still = tone("resting", len(there.v))
        f, v, n = np.r_[f, there.f + len(v)], np.r_[v, there.v], np.r_[n, there.n]
        c, look, run = np.r_[c, pale], np.r_[look, still], None if run is None else np.r_[run, there.v]
    order, f = in_order(v, f)
    v, n, c, look, name = v[order], n[order], c[order], look[order], file or slug(layer, plain, where)
    a = clay.shade(v, n, [(v, f)], max(np.linalg.norm(np.ptp(v, axis=0)) * 0.175, 0.004), 72)
    if (pale := np.abs(c - linear(REAL["resting"][0])).sum(1) < 0.01).any() and not pale.all():  # a thin nerve throws no shadow on the head below it
        alone = f[pale[f].all(1)]
        a[pale] = clay.shade(v, n, [(v, alone)], max(np.linalg.norm(np.ptp(v, axis=0)) * 0.175, 0.004), 72)[pale] * (0.8 + 0.2 * a[pale])
    more = {} if run is None else {"fibres": run[order]}
    np.savez(WORK / "true" / f"{name}.npz", v=v, f=f, n=n, c=c, look=look, a=a, about=json.dumps({"name": plain, "medical": medical, "side": where, "turn": turn}), **more)
    return f"  {name:44} {len(f):7} triangles"


def without_roots(v, f, c):
    """The roots of the teeth lie in the bone of the jaw, which is not here. So teeth end where the gum ends."""
    kind = far(c).argmin(1)
    tooth, gum, who = kind == NAMES.index("tooth"), kind == NAMES.index("gum"), np.full(len(v), -1)
    tf = f[tooth[f].all(1)]
    who[tooth] = lumps(v, tf)[tooth]
    bite, upper, keep = np.median(v[tooth][:, 1]), np.zeros(len(v), bool), np.ones(len(v), bool)
    for one in np.unique(who[tooth]):
        y = v[who == one][:, 1]
        upper[who == one] = (y.min() + y.max()) / 2 > bite
    for up in (1, -1):
        g, t = v[gum & (up * (v[:, 1] - bite) > 0)], np.nonzero(tooth & (upper == (up > 0)))[0]
        near = cKDTree(g[:, [0, 2]]).query_ball_point(v[t][:, [0, 2]], 0.006)
        end = np.array([(up * g[i, 1]).max() if len(i) else up * bite for i in near])
        keep[t] = up * v[t][:, 1] < end - 0.0012
    return f[keep[f].all(1)]


def from_atlas(k):
    file, many = ATLAS[k]
    g, vs, fs, cs, looks, seen = Glb(SRC / "hra" / f"{file}.glb"), [], [], [], [], 0
    for i, x in enumerate(g.nodes):
        name = x.get("name", "").lower()
        if "mesh" not in x or (k == "brain" and not name.startswith("allen")):
            continue
        if k == "brain":
            what = "cerebellum" if "cerebell" in name else "stem" if re.search(STEM, name) else "brain"
        else:
            what = "airway" if "hilum" in name else "band" if "ligament" in name else {"lungs": "lung"}.get(k, k)
        v, f = g.mesh(i)
        c, look = tone(what, len(v))
        vs.append(v.astype(float)), fs.append(f + seen), cs.append(c), looks.append(look)
        seen += len(v)
    v, f, c, look = map(np.concatenate, (vs, fs, cs, looks))
    if k == "brain":  # without the crumbs that lie loose beside it
        who = lumps(v, f)
        f = f[np.bincount(who[f[:, 0]])[who[f[:, 0]]] > 0.004 * len(f)]
    v, f, n, c, look = lean(v, f, ways(v, f), many, c, look)
    return v - (v.min(0) + v.max(0)) / 2, f, n, c, look


def organ(k: str) -> str:
    z = np.load(WORK / "fine_organs.npz")
    if k in ATLAS:
        return save("organs", *ORGANS[k], "", *from_atlas(k))
    if k == "breasts":  # only hers, from the figure itself
        y = np.load(WORK / "out_f_organs.npz")
        (a, m), (b, g) = next((p["points"], p["faces"]) for p in json.loads(str(y["parts"])) if p["name"] == ORGANS[k][0])
        v, f, n, c = y["v"][a : a + m], y["f"][b : b + g] - a, y["n"][a : a + m], y["c"][a : a + m]
    elif (own := "male" if k == "testes" else k) + "_v" in z.files:
        v, f, n, c = (z[f"{own}_{x}"] for x in "vfnc")
    else:
        return f"  {k}: not measured"
    if own_part := k in ("male", "testes"):  # what lies outside the belly is a part of its own
        who = lumps(v, f)
        low = (np.bincount(who, v[:, 1]) / np.bincount(who))[who[f[:, 0]]] < 0.74
        f = f[low == (k == "testes")]
    if k == "mouth":
        f = without_roots(v, f, c)
        who, x = lumps(v, f), v[f].mean(1)
        reach = np.zeros(who.max() + 1)
        np.maximum.at(reach, who[f].ravel(), np.abs(v[f].reshape(-1, 3)[:, 0]))
        f = f[~((reach[who[f[:, 0]]] < 0.0125) & (np.abs(x[:, 0]) > 0.0068) & (x[:, 2] > 0) & (x[:, 1] < 1.45))]  # the torn sides of the muscle below the tongue
    if own_part:
        used, back = np.unique(f, return_inverse=True)
        v, n, c, f = v[used], n[used], c[used], back.reshape(-1, 3)
    v, n, (c, look) = v.astype(float), n.astype(float), tissue(c)
    if k == "heart":  # its vessels lie on the wall: made lighter together, they would stain it
        who = lumps(v, f)
        net = np.where(who == np.bincount(who[f[:, 0]]).argmax(), 0, np.where(c[:, 2] > c[:, 0], 2, 1))
        nets, many, seen = [], MANY[k] / len(f), 0
        for i in range(3):
            used, back = np.unique(f[net[f[:, 0]] == i], return_inverse=True)
            p, t, *more = lean(v[used], back.reshape(-1, 3), n[used], int(many * back.size / 3), c[used], look[used])
            nets.append((p, t + seen, *more))
            seen += len(p)
        v, f, n, c, look = map(np.concatenate, zip(*nets))
    elif len(f) > MANY.get(k, 18000):
        v, f, n, c, look = lean(v, f, n, MANY.get(k, 18000), c, look)
    return save("organs", *ORGANS[k], "", v, f, n, c, look)


def meat(c):
    """A painted muscle: what is red in it becomes flesh, its pale ends tendon, and what it lies on stays pale."""
    t = np.clip((c - PALE_END) @ (RED_END - PALE_END) / ((RED_END - PALE_END) ** 2).sum(), 0, 1)[:, None]
    base = np.abs(c - linear(TISSUE["resting"])).sum(1, keepdims=True) < 0.01
    (pale, sinew), (_, flesh), (still, calm) = (tone(x, len(c)) for x in ("tendon", "eye_muscle", "resting"))
    return np.where(base, still, pale * (1 - t) + FLESH * t), np.where(base, calm, sinew * (1 - t) + flesh * t)


def ours(k: str):
    """What we drew ourselves, because no free model holds it: nerves, some muscles, the vessels between thyroid and skull."""
    (_, medical, layer), d = OURS[k], np.load(WORK / "drawn.npz")
    v, f, n = d[k + "_v"].astype(float), d[k + "_f"], d[k + "_n"].astype(float)
    c, look = tone({"muscles": "eye_muscle", "vessels": medical.split()[-1].lower()}.get(layer, "nerve"), len(v))
    if layer == "muscles":
        c, look = meat(d[k + "_c"])
    return v, f, n, c, look, fibres(v, f)


def measured(job) -> str:
    """A bone, a muscle with all its heads, or a vessel."""
    (layer, plain, medical, where), ids = job
    vs, fs, ns, cs, looks, runs, seen = [], [], [], [], [], [], 0
    for i in ids:
        name, kind, there = ABOUT[i]["name"].lower(), ABOUT[i]["kind"], FULL["f"][FULL["k"] == i]
        if layer == "vessels":
            want = int(np.clip(len(there) * 0.4, max(60, 2400 // len(ids)), 3500))  # a short vessel stands alone and large, so it has to be round
        else:
            least, more = (300, 27000) if layer == "bones" else (240, 21000)
            want = int(min(22000, least + more * AREA[i] ** 0.5))
        if plain == "Skull":  # as measured, and lighter only when all its bones are together, so that the seams stay closed
            used, back = np.unique(there, return_inverse=True)
            _, first, at = np.unique(np.round(FULL["v"][used] / 1e-5).astype(np.int64), axis=0, return_index=True, return_inverse=True)
            p, t = FULL["v"][used][first], at.ravel()[back.reshape(-1, 3)]
            t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]
            m = ways(p, t)
        else:
            p, t, m, full = pieces.one((i, kind, max(min(len(there), want), 60)))
            if len(t) < 0.6 * want:
                p, t, m, full = rounder(p, t, m, full, want)
        if layer == "muscles":
            c, look = tone("tendon", len(p))
            ends = None
            if not any(x in name for x in PALE):  # red where it is full, pale where it becomes its tendon
                on, (red, flesh) = ramp(0.24, 0.54, full)[:, None], tone("eye_muscle", len(p))
                c, look = (c * (1 - on) + red * on) * (1 - on) + FLESH * on, look * (1 - on) + flesh * on
            d, j = BONES.query(p, workers=-1)
            touch = np.where(d < 0.006, WHOSE[j], -1)
            count = np.bincount(touch[touch >= 0], minlength=len(GROUPS))
            one, two = sorted(np.argsort(-count)[:2])
            if min(count[one], count[two]) > 5:
                ends = np.where(touch == two, 0, np.where(touch == one, 1, -1))
            run = fibres(p, t, ends)
        elif layer == "bones":
            what = "tooth" if kind == "tooth" else "cartilage" if "cartilage" in name or "disk" in name else "bone"
            c, look = tone(what, len(p))
            run = fibres(p, t) if what == "bone" and len(t) > 200 else p
        else:
            c, look = tone(blood(plain, kind), len(p))
            run = fibres(p, t)
        vs.append(p), fs.append(t + seen), ns.append(m), cs.append(c), looks.append(look), runs.append(run + seen * 1e-5)
        seen += len(p)
    for k in (k for k, x in OURS.items() if x[0] == f"{plain}, {where.lower()}"):  # part of the way was ours
        for all_of, one in zip((vs, fs, ns, cs, looks, runs), ours(k), strict=True):
            all_of.append(one + seen if all_of is fs else one)
        seen += len(vs[-1])
    v, f, n, c, look, run = map(np.concatenate, (vs, fs, ns, cs, looks, runs))
    n = ways(v, f, n)
    if plain == "Skull":
        v, f, n, c, look, run = lean(v, f, n, 62000, c, look, run)
    return save(layer, plain, medical, where, v, f, n, c, look, run)


def drawn(k: str) -> str:
    """A part that is all ours."""
    plain, _, where = OURS[k][0].partition(", ")
    return save(OURS[k][2], plain, OURS[k][1], where.capitalize(), *ours(k))


def rest(k: str) -> str:
    """A part of rest.py: painted colours become the true ones, and what is red in a muscle becomes flesh."""
    a, z = REST[k], np.load(WORK / "rest.npz")
    v, f, n, c = (z[f"{k}_whole_{x}"] for x in "vfnc")
    v, n, run = v.astype(float), n.astype(float), None
    if a["layer"] == "muscles":
        c, look = meat(c)
    else:
        c, look = tissue(c)
    if (look[:, 4] > 0.02).mean() > 0.4:
        run = fibres(v, f)
    else:  # only a small piece of it has fibres: they are too fine to be seen
        look[:, 4] = 0
    return save(a["layer"], a["name"], a["medical"], a.get("side", ""), v, f, n, c, look, run, a.get("turn", (0, 0)), a.get("file", ""))


def todo(only: list[str]):
    """The parts, of most pairs only the left one: the app turns it round."""
    wanted = lambda *w: not only or any(o in slug(*w) for o in only)  # noqa: E731
    parts: dict[tuple, list[int]] = {}
    called: dict[tuple, str] = {}
    for i, a in enumerate(ABOUT):
        if a["kind"] in ("bone", "tooth", "muscle", "artery", "vein"):
            plain, medical = named(a["name"], a["kind"])
            where = side(plain, a["name"], FULL["v"][slice(*a["at"])][:, 0].mean())
            layer = {"bone": "bones", "tooth": "bones", "muscle": "muscles"}.get(a["kind"], "vessels")
            if where != "Right" or plain in OWN_RIGHT:
                parts.setdefault((layer, plain, called.setdefault((layer, plain), medical), where), []).append(i)
    skull = next(k for k in parts if k[1] == "Skull")  # it takes jaw and teeth along
    parts[skull] = parts[skull] + [i for i, a in enumerate(ABOUT) if a["kind"] == "tooth" or a["name"].lower().startswith("mandible")]
    yield from ((organ, k) for k in ORGANS if k != "urethra_m" and wanted("organs", ORGANS[k][0]))
    yield from ((measured, j) for j in parts.items() if wanted(*j[0][:2]))
    known = {plain for _, plain, _, _ in parts}
    for k, (name, _, layer) in OURS.items():
        plain, _, where = name.partition(", ")
        if where != "right" and plain not in known and wanted(layer, plain):
            yield drawn, k
    yield from ((rest, k) for k, a in REST.items() if (a.get("side") != "Right" or a.get("own")) and wanted(a["layer"], a["name"]))


def do(i: int) -> str:
    how, what = JOBS[i]
    return how(what)


if __name__ == "__main__":
    t0, (SRC, WORK) = time.time(), map(Path, sys.argv[1:3])
    (WORK / "true").mkdir(exist_ok=True)
    ABOUT, z = json.loads((WORK / "man.json").read_text()), np.load(WORK / "man.npz")
    OURS = json.loads((WORK / "drawn.json").read_text())
    REST = json.loads((WORK / "rest.json").read_text())
    FULL |= {"v": z["v"].astype(float), "f": z["f"], "k": z["k"], "names": [a["name"] for a in ABOUT]}
    v, f = FULL["v"], FULL["f"]
    AREA = np.bincount(FULL["k"], np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1) / 2, len(ABOUT))
    held = [i for i, a in enumerate(ABOUT) if a["kind"] == "bone" and "disk" not in a["name"].lower()]
    BONES = cKDTree(np.concatenate([v[slice(*ABOUT[i]["at"])][::3] for i in held]))
    group = lambda i: next(k for k, (_, w) in enumerate(GROUPS) if re.search(w, ABOUT[i]["name"].lower()))  # noqa: E731
    WHOSE = np.concatenate([np.full(len(v[slice(*ABOUT[i]["at"])][::3]), group(i)) for i in held])
    MEN.append(Man(SRC, WORK))
    JOBS = list(todo(sys.argv[3:]))
    with multiprocessing.get_context("fork").Pool(2) as pool:
        for line in pool.imap_unordered(do, range(len(JOBS))):
            print(line, flush=True)
    print(f"  {len(JOBS)} parts, {time.time() - t0:.0f} s")
