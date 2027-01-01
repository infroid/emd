"""Packs everything for the app.

    python -I ship.py <work> <assets> [f|m] [true] [figure]      figure: only the people, not what is in them; true: before f and m

Writes into <assets>: <f|m>_person.body and .webp, _glass, _organs, _bones, _muscles, _vessels, _nerves, _lymph.body, and true/<part>.body, one for each part.
True forms are the same for both people. Of what comes in pairs only the left one is kept, the app turns it round.
"""

import json
import re
import sys
import zlib
from multiprocessing import get_context
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import numpy as np  # noqa: E402
from border import cut  # noqa: E402
from embreex.mesh_construction import TriangleMesh  # noqa: E402
from embreex.rtcore_scene import EmbreeScene  # noqa: E402
from names import OWN_RIGHT  # noqa: E402
from pack import in_order, packed, stand  # noqa: E402
from PIL import Image  # noqa: E402
from scipy.sparse import coo_matrix  # noqa: E402
from scipy.sparse.csgraph import connected_components  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402
from scipy.spatial.transform import Rotation  # noqa: E402
from tissue import REAL  # noqa: E402
from toy import HEART, piece  # noqa: E402

SHADE = {"organs": 0.030, "bones": 0.030, "muscles": 0.016, "vessels": 0.010, "nerves": 0.012, "lymph": 0.012}
HIDDEN = ("Milk glands", "Thymus", "Testicles")  # they cover others or lie outside the body of glass: one finds them in the list

PALE, RED, CORAL = (clay.linear(c) for c in ("#FBEFE2", "#F4AC9E", "#E8786C"))


def slug(*words: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", " ".join(words).lower()).strip("_")


def true(p: Path) -> tuple[int, int, int]:
    """One true form. Its details follow each other in the file, each with points of its own: at a border these stand twice, in the same place."""
    z, about = np.load(p), json.loads(str(np.load(p)["about"]))
    v, f, names, who = z["v"], z["f"], [], np.zeros(len(z["f"]), int)
    rows = {k: z[k] for k in ("n", "c", "a", "look", "fibres") if k in z.files}
    if (d := WORK / "details" / p.name).exists():
        names = json.loads(str(np.load(d)["names"]))
        who = np.array([-1] + [[x[0] for x in names].index(x[0]) for x in names])[np.load(d)["who"] + 1]
        v, f, who, rows = cut(v, f, who, rows)
        rows["n"] = rows["n"] / np.maximum(np.linalg.norm(rows["n"], axis=1, keepdims=True), 1e-9)
    orders, faces, parts, points, seen = [], [], [], 0, seen_from(v @ stand(*about.get("turn", (0, 0))).T, f, who) if names else {}
    for k in np.unique(who):
        order, own = in_order(v, f[who == k])
        order = order[: own.max() + 1]
        if names and k >= 0:
            turn, hidden = seen[k]
            parts.append({"name": names[k][0], "medical": names[k][1], "faces": [sum(map(len, faces)), len(own)], "points": [points, len(order)]} | ({"see": turn} if turn else {}) | ({"hidden": True} if hidden else {}))
        orders.append(order), faces.append(own + points)
        points += len(order)
    order, f = np.concatenate(orders), np.concatenate(faces)
    fibres = rows["fibres"][order] if "fibres" in rows and rows["look"][:, 4].max() > 0.02 else None
    parts = [{"name": about["name"], "faces": [0, len(f)], "points": [0, len(order)]}, *parts]
    data = packed(v[order], f, rows["n"][order], parts, rows["c"][order], rows["a"][order], tissue=rows["look"][order], fibres=fibres)
    (OUT / "true" / f"{p.stem}.body").write_bytes(data)
    return len(f), len(data), len(zlib.compress(data, 9))


def seen_from(v: np.ndarray, f: np.ndarray, who: np.ndarray, many: int = 150) -> dict[int, tuple[int, bool]]:
    """For each detail how far the page has to turn until one sees it best, in degrees: 45 brings his left half to the front. And whether it lies so
    deep that one hardly sees it from any side."""
    mid, r = (v.min(0) + v.max(0)) / 2, np.linalg.norm(np.ptp(v, axis=0)) / 2
    x, y = np.meshgrid(*[np.linspace(-r, r, many)] * 2)

    def rays(net: np.ndarray, turn: int) -> np.ndarray:
        scene, a = EmbreeScene(), np.radians(turn)
        TriangleMesh(scene, v[net].astype("f4"))
        way = np.array([np.sin(a), 0, np.cos(a)])
        start = mid + x.ravel()[:, None] * [np.cos(a), 0, -np.sin(a)] + y.ravel()[:, None] * [0, 1, 0] + 3 * r * way
        return scene.run(start.astype("f4"), np.repeat(-way[None], len(start), 0).astype("f4"), query="INTERSECT")

    turns = [0, 45, -45, 90, -90, 135, -135, 180]
    views, out = [rays(f, t) for t in turns], {}
    for k in np.unique(who[who >= 0]):
        shown = np.array([(who[h[h >= 0]] == k).sum() for h in views], float)
        whole = np.array([(rays(f[who == k], t) >= 0).sum() for t in turns], float)
        best = int(np.argmax(shown > 0.7 * shown.max())) if shown.max() else 0
        out[int(k)] = turns[best], bool((shown / np.maximum(whole, 1)).max() < 0.12)
    return out


def spread(v, f, many=2500):
    """Points strewn evenly over a net."""
    r = np.random.default_rng(1)
    area = np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1)
    i, (a, b) = r.choice(len(f), many, p=area / area.sum()), r.random((2, many))
    a, b = np.where(a + b > 1, 1 - a, a), np.where(a + b > 1, 1 - b, b)
    return v[f[i, 0]] + (v[f[i, 1]] - v[f[i, 0]]) * a[:, None] + (v[f[i, 2]] - v[f[i, 0]]) * b[:, None]


def lies(job) -> tuple[list[float], float, float]:
    """How the true form lies where the simple one is: size, turn and place, found by laying one on the other. Sixteen numbers, column by column.
    `fit` is where the same points of the measured man went. The search starts there: a hand lies turned, and without it the search ends askew."""
    v, f, name, mirrored, fit = job
    z = np.load(WORK / "true" / f"{name}.npz")
    tv, tf = z["v"] * ([-1, 1, 1] if mirrored else [1, 1, 1]), z["f"]
    used, back = np.unique(tf[~near_only(z)[tf].all(1)], return_inverse=True)  # what stands there pale is not in the body
    tv, tf = tv[used], back.reshape(-1, 3)
    a, b = spread(tv, tf), spread(v, f)
    first = s = np.sqrt(b.var(0).sum() / a.var(0).sum())
    R, t, tree = np.eye(3), b.mean(0) - s * a.mean(0), cKDTree(b)
    if fit:
        m = np.array(fit).reshape(4, 4).T
        s = first = np.linalg.norm(m[:3, 0])
        R, t = m[:3, :3] / s, m[:3, 3]
    begin = R
    for _ in range(70):
        x = s * a @ R.T + t
        (d, j), (e, k) = tree.query(x), cKDTree(x).query(b)
        w = np.r_[d <= np.quantile(d, 0.92), e <= np.quantile(e, 0.92)]
        p, q = np.r_[a, a[k]][w], np.r_[b[j], b][w]
        mp, mq = p.mean(0), q.mean(0)
        u, g, vt = np.linalg.svd((p - mp).T @ (q - mq))
        keep = np.array([1, 1, np.sign(np.linalg.det(u @ vt))])
        R = (u @ np.diag(keep) @ vt).T
        s = np.clip((g * keep).sum() / ((p - mp) ** 2).sum(), 0.7 * first, 1.4 * first)
        t = mq - s * R @ mp
        if abs(s * a @ R.T + t - x).max() < 5e-5:  # a twentieth of a millimetre
            break
    turn = np.degrees(np.arccos(np.clip((np.trace(R @ begin.T) - 1) / 2, -1, 1)))
    off = np.median(tree.query(s * a @ R.T + t)[0])
    if turn > 60 and not fit:  # of a small round part any turn fits, so it gets none
        still = np.eye(3), first, (v.min(0) + v.max(0)) / 2 - first * (tv.min(0) + tv.max(0)) / 2
        (R, s, t), turn, off = still, 0, np.median(tree.query(first * a + still[2])[0])
    if turn > 30 and fit:  # rolled along itself, as a toe does: then where its points went counts
        (R, s, t), turn, off = (begin, first, m[:3, 3]), 0, 0
    m = np.eye(4)
    m[:3, :3], m[:3, 3] = s * R, t
    return [round(float(x), 5) for x in m.T.ravel()], turn, 1000 * float(off)


def near_only(z) -> np.ndarray:
    """The points of what only stands beside a part on its page, pale."""
    return np.abs(z["c"] - clay.linear(REAL["resting"][0])).sum(1) < 0.01


def page(q: dict) -> dict:
    """How a part turns until it stands on its own page as the measured man stands, with its best side in front, and the room it takes there: its
    middle in the body, its size as it stands. A thin nerve comes with a pale head."""
    z, m = np.load(WORK / "true" / f"{q['true']}.npz"), np.array(q["lies"]).reshape(4, 4).T
    way = -1 if q.get("mirrored") else 1
    turn, tilt = json.loads(str(z["about"])).get("turn", (0, 0))
    r = stand(way * turn, tilt) @ (m[:3, :3] / np.linalg.norm(m[:3, 0])).T
    angle = np.linalg.norm(round_ := Rotation.from_matrix(r).as_rotvec())
    if angle < 0.09:  # five degrees are not worth a turn
        r, angle = np.eye(3), 0
        if not near_only(z).any():
            return {}
    v = (z["v"] * [way, 1, 1] @ m[:3, :3].T + m[:3, 3]) @ r.T
    low, high = v.min(0), v.max(0)
    out = {"room": [round(float(x), 4) for x in (*((low + high) / 2 @ r), *(high - low))]}
    return out | ({"turn": [round(float(x), 4) for x in round_]} if angle else {})


def coral(c):
    """The simple muscles in a clear, full red. Tendons stay pale."""
    t = np.clip((c - PALE) @ (RED - PALE) / ((RED - PALE) ** 2).sum(), 0, 1.1)[:, None]
    return PALE + (CORAL - PALE) * t


def whole(v, f, n, c):
    """Without the single triangles, smaller than half a square millimetre, that thinning out leaves behind, some of them far off."""
    e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]]])
    lump = connected_components(coo_matrix((np.ones(len(e)), e.T), shape=(len(v), len(v))), directed=False)[1]
    area = np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1) / 2
    stay = ((np.bincount(lump) > 3) | (np.bincount(lump[f[:, 0]], area, lump.max() + 1) > 5e-7))[lump]
    return v[stay], (np.cumsum(stay) - 1)[f[stay[f[:, 0]]]], n[stay], c[stay]


def details() -> dict[str, list]:
    """What each true form holds, for the lists of the layers: one looks for a detail before its true form has been read."""
    out = {}
    for p in sorted((OUT / "true").glob("*.body")):
        head = p.read_bytes()
        parts = json.loads(head[28 : 28 + int.from_bytes(head[12:16], "little")])
        out[p.stem] = [[q["name"], q["medical"]] for q in parts[1:]]
    return out


def net(sex: str, layer: str) -> None:
    toys = np.load(WORK / f"toy_{sex}.npz")
    friendly = {(p["name"], p.get("side", "")): [toys[f"{k}{i}"] for k in "vfnc"] for i, p in enumerate(json.loads(str(toys["parts"])))}
    z = np.load(WORK / f"out_{sex}_{layer}.npz")
    z, known, every = {k: z[k] for k in (*"vfnc", "parts")}, {p.stem for p in (WORK / "true").glob("*.npz")}, []
    for p in json.loads(str(z["parts"])):
        key = (p["name"], p.get("side", ""))
        x = friendly[key] if key in friendly else piece(z, p)
        if layer == "vessels" and p["name"] == "Heart":  # among the vessels it has its own size, so that they end at it
            mid = x[0].mean(0)
            x = [mid + (x[0] - mid) / HEART - [0, 0, 0.008], *x[1:]]
        if layer == "muscles":
            x[3] = coral(x[3])
        q = {k: p[k] for k in ("name", "medical", "side", "with", "fit", "file", "quiet") if k in p} | ({"quiet": True} if p["name"] == "Testicles" else {})  # quiet: never on the figure, only a search by name finds it
        every.append((q | ({"hidden": True} if p.get("hidden") or "quiet" in q or (p["name"] in HIDDEN and layer != "lymph") else {}), whole(*x)))
    every.sort(key=lambda e: e[0].get("hidden", False))
    vs, fs, ns, cs, parts, seen, faces = [], [], [], [], [], 0, 0
    for q, (v, f, n, c) in every:
        order, f = in_order(v, f)
        where = q.get("side", "")
        own = "organs" if (q["name"], where) in friendly else layer
        both = q["name"] in OWN_RIGHT or slug(own, q["name"], where) in known
        name, bare = slug(own, q["name"], where if both else where.replace("Right", "Left")), slug(own, q["name"])
        if file := q.pop("file", ""):
            name = file
        if name not in known:  # it lies on the middle line in one body and beside it in the other
            name = next((x for x in (bare, f"{bare}_left") if x in known), None)
            q["side"] = where = "Left" if name and name != bare else ""
        if name:
            q |= {"true": name, **({"mirrored": True} if where == "Right" and not name.endswith("_right") else {})}
            if found := DETAILS.get(name):
                q["details"] = found
        parts.append(q | {"faces": [faces, len(f)], "points": [seen, len(v)]})
        vs.append(v[order]), ns.append(n[order]), cs.append(c[order]), fs.append(f + seen)
        seen, faces = seen + len(v), faces + len(f)
    jobs = []
    for i, q in enumerate(parts):
        with_it = slice(i, i + q.get("with", 0) + 1)
        jobs.append((np.concatenate(vs[with_it]), np.concatenate(fs[with_it]) - q["points"][0], q.get("true"), q.get("mirrored", False), q.pop("fit", None)))
    got = POOL.map(lies, [j for j in jobs if j[2]], chunksize=2)
    for q, (m, turn, off) in zip([q for q in parts if "true" in q], got):
        q["lies"] = m
        if turn > 25 or off > 6:
            print(f"    look at {q['name']} {q.get('side', '')}: turned {turn:.0f} degrees, {off:.1f} mm off")
    for q in (q for q in parts if "true" in q and not q.get("with")):
        q |= page(q)
    v, f, n, c = map(np.concatenate, (vs, fs, ns, cs))
    shown = sum(q["faces"][1] for q in parts if not q.get("hidden"))
    data = packed(v, f, n, parts, c, clay.shade(v, n, [(v, f[:shown])], SHADE[layer], 48))
    (OUT / f"{sex}_{layer}.body").write_bytes(data)
    print(f"  {sex} {layer:8} {len(parts):4} parts {len(f):7} triangles {len(data) / 1e6:5.2f} MB", flush=True)


def figure(sex: str) -> None:
    z, g = np.load(WORK / f"fig_{sex}.npz"), np.load(WORK / f"glass_{sex}.npz")
    neck, crown = round(float(g["neck"]), 4), round(float(z["v"][:, 1].max()), 4)
    collar = [round(float(c), 4) for c in z["collar"][::-1]]
    for name, x, more in (("person", z, {"window": [neck, crown, *collar]}), ("glass", g, {})):
        order, f = in_order(x["v"].astype(float), x["f"])
        part = {"name": name.capitalize(), "faces": [0, len(f)], "points": [0, len(order)], **more}
        data = packed(x["v"][order].astype(float), f, x["n"][order], [part], uv=x["uv"][order].astype(float) if "uv" in x.files else None)
        (OUT / f"{sex}_{name}.body").write_bytes(data)
    Image.open(WORK / f"fig_{sex}.png").convert("RGB").save(OUT / f"{sex}_person.webp", quality=90, method=6)
    print(f"  {sex} is {crown} m tall: BodyFigure.tall in emd_body3d")


if __name__ == "__main__":
    WORK, OUT = map(Path, sys.argv[1:3])
    what = sys.argv[3:] or ["true", "f", "m"]
    (OUT / "true").mkdir(parents=True, exist_ok=True)
    with get_context("fork").Pool(3) as POOL:
        if "true" in what:
            for old in (OUT / "true").glob("*.body"):
                old.unlink()
            got = POOL.map(true, sorted((WORK / "true").glob("*.npz")))
            print(f"  true {len(got)} parts {sum(g[0] for g in got)} triangles {sum(g[1] for g in got) / 1e6:.1f} MB, packed {sum(g[2] for g in got) / 1e6:.1f} MB")
        DETAILS = details()
        for who in (w for w in what if w in "fm"):
            figure(who)
            for one in () if "figure" in what else SHADE:
                net(who, one)
