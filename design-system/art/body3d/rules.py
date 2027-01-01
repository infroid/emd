"""Lines that no archive draws: where the measured body holds only the whole, a rule from the textbook says where one detail ends and the next
begins. details.py calls it. Each rule gives, for every triangle of the part, whether it belongs to the detail.

Everything in the measured man's space, in metres: x+ to his left, y up, z to the front. Definitions after Gray's Anatomy (1918); README.md lists them.
"""

import json

import numpy as np
from inner import laid
from labyrinth import RINGS, fields
from organs import Man, ear_canal, heart_vessels
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree


def height(b: Man, words: str, low: bool = False) -> float:
    y = b.get(words)[0][:, 1]
    return float(y.min() if low else y.max())


def his_atlas(b: Man, v: np.ndarray, mid: np.ndarray, names: list[str]) -> np.ndarray:
    """The same bone of the other man, whose pieces have names, is laid on this one. Gives the nearest piece of each triangle."""
    there = [b.atlas("m", n)[0] for n in names]
    pick = np.random.default_rng(1)
    there = [p[pick.permutation(len(p))[:4000]] for p in there]
    to = laid(np.concatenate(there), v[pick.permutation(len(v))[:6000]])
    return np.stack([cKDTree(to(p)).query(mid)[0] for p in there]).argmin(0)


HIP: dict[int, np.ndarray] = {}


def hip(k: int):
    def rule(b, v, f, mid, who):
        if len(f) not in HIP:
            HIP[len(f)] = his_atlas(b, v, mid, ["ilium_compact_bone_L", "ischium_compact_bone_L", "pubis_compact_bone_L"])
        return HIP[len(f)] == k

    return rule


def femur(name: str):
    """Head: the ball. Neck: from there to the line between the two bumps. Shaft: from under the small bump to where the bone widens at the knee."""

    def rule(b, v, f, mid, who):
        top = v[v[:, 1] > v[:, 1].max() - 0.030]
        ball = top[top[:, 0] < top[:, 0].min() + 0.030]
        c = np.linalg.lstsq(np.c_[2 * ball, np.ones(len(ball))], (ball**2).sum(1), rcond=None)[0][:3]
        r = np.median(np.linalg.norm(ball - c, axis=1))
        way = np.array([0.78, -0.62, 0.0])
        s = (mid - c) @ way / r
        near = np.linalg.norm(mid - c, axis=1) < 1.12 * r
        high = mid[:, 1] - v[:, 1].min()
        head, upper = near & (s < 0.62), mid[:, 1] > c[1] - 0.085
        neck = ~head & (s < 1.95) & upper & (mid[:, 1] > c[1] - 0.045)
        knee = high < 0.055
        return {"head": head, "neck": neck, "bumps": upper & ~head & ~neck, "knee": knee, "shaft": ~upper & ~knee}[name]

    return rule


def bow(low: float, high: float):
    """The first part of the small bowel is a C round the head of the pancreas: told by the angle round its middle, 0 to his left, 90 up."""

    def rule(b, v, f, mid, who):
        a = np.degrees(np.arctan2(mid[:, 1] - 1.030, mid[:, 0] + 0.022)) % 360
        return (a >= low) & (a < high)

    return rule


def colon(name: str):
    def rule(b, v, f, mid, who):
        names = {k: near(b, mid, w) for k, w in (("ascending", "^ascending colon$"), ("descending", "^descending colon$"), ("rest", "^(transverse colon|rectum|appendix)$"))}
        mine = names["ascending" if name in ("caecum", "ascending") else "descending"]
        mine = (mine < 0.012) & (mine < np.minimum(names["rest"], names["descending" if name in ("caecum", "ascending") else "ascending"]))
        valve = b.get("^ileocecal junction$")[0][:, 1].mean()
        low = mid[:, 1] < valve if name in ("caecum", "ascending") else (mid[:, 0] < 0.080) & (mid[:, 1] < 0.900)  # it leaves the bowl of the hip
        return mine & (low if name in ("caecum", "sigmoid") else ~low)

    return rule


def near(b: Man, p: np.ndarray, words: str) -> np.ndarray:
    return cKDTree(b.get(words)[0]).query(p)[0]


def stomach(name: str):
    """Dome: over the notch beside the food pipe. Outlet: beyond the corner of the small curve."""

    def rule(b, v, f, mid, who):
        dome, outlet = mid[:, 1] > 1.133, (mid[:, 0] < 0.021 + (1.084 - mid[:, 1]) * 0.35) & (mid[:, 1] < 1.092)
        return {"dome": dome, "outlet": outlet, "body": ~dome & ~outlet}[name]

    return rule


def pancreas(name: str):
    """Its neck lies before the large vein of the bowel. The tail is the last third on the way to the spleen."""

    def rule(b, v, f, mid, who):
        x, y = mid[:, 0], mid[:, 1]
        hook = y < 1.031
        return {"head": hook | (x < -0.012), "neck": ~hook & (x >= -0.012) & (x < 0.004), "body": ~hook & (x >= 0.004) & (x < 0.046), "tail": x >= 0.046}[name]

    return rule


def throat(name: str):
    """Upper: over the edge of the soft palate. Lower: under the tip of the lid of the windpipe."""

    def rule(b, v, f, mid, who):
        palate, lid = height(b, "^uvular muscle$|levator veli palatini", True), height(b, "^epiglottis$")
        y = mid[:, 1]
        return {"upper": y > palate, "middle": (y <= palate) & (y > lid), "lower": y <= lid}[name]

    return rule


def rooms(name: str):
    def rule(b, v, f, mid, who):
        x, y, z = np.abs(mid[:, 0]), mid[:, 1], mid[:, 2]
        brow = y > 1.5355
        behind = ~brow & (z < 0.1289)
        sieve = ~brow & ~behind & (x < 0.0152) & (y > 1.512)
        return (mid[:, 0] < 0) & {"forehead": brow, "behind": behind, "sieve": sieve, "cheek": ~brow & ~sieve & ~behind}[name]

    return rule


def eye(name: str):
    """The ball without its coloured ring and opening is white, also behind. What reaches out of it is the nerve."""

    def rule(b, v, f, mid, who):
        ball, behind = np.full(len(mid), False), np.full(len(mid), True)
        for side in ("left", "right"):
            p = b.get(f"{side} sclera")[0]
            m = np.linalg.lstsq(np.c_[2 * p, np.ones(len(p))], (p**2).sum(1), rcond=None)[0][:3]
            r = np.median(np.linalg.norm(p - m, axis=1))
            d = np.linalg.norm(mid - m, axis=1) / r
            behind &= (mid[:, 2] < m[2]) | (d > 2)
            ball |= (d < 1.03) | ((d < 1.25) & (mid[:, 2] > m[2]))
        return ball & ((who < 1) | (who > 2) | behind) if name == "white" else ~ball

    return rule


def right_ventricle(b, v, f, mid, who):
    """The wall of both lower rooms is one piece in the archive. A spot belongs to the room that it covers."""
    return (who == 0) & (near(b, mid, "^cavity of right ventricle$") < near(b, mid, "^cavity of left ventricle$"))


def on_the_heart(kind: str):
    """The vessels lie on it as loose pieces, an artery often beside a vein: most of a piece decides."""

    def rule(b, v, f, mid, who):
        of = pieces_of(v, f)
        artery, vein = (cKDTree(b.take(heart_vessels(b, x))[0]).query(mid)[0] for x in ("artery", "vein"))
        red = (np.bincount(of, artery < vein) / np.bincount(of))[of] > 0.5
        return (of != np.bincount(of).argmax()) & (red == (kind == "artery"))

    return rule


def hair_root(b, v, f, mid, who):
    """The sheath of a hair has the colour of the outer layer, but stands in the living layer."""
    of = pieces_of(v, f)
    outer = who == 0
    return outer & (np.bincount(of, outer)[of] < 4000)


LEVELS = [f"C{i}" for i in range(1, 9)] + [f"T{i}" for i in range(1, 13)]  # below, the nerves run down beside each other


def spine_nerve(k: int):
    """A nerve is named after the place where it leaves the spine."""

    def rule(b, v, f, mid, who):
        from drawn import canal, exits  # it brings colours of its own, so it comes after the others

        holes = np.array(exits(b, canal(b)))
        return cKDTree(holes).query(np.abs(mid * [1, 0, 0]) + mid * [0, 1, 1])[1] == k

    return rule


def pieces_of(v: np.ndarray, f: np.ndarray) -> np.ndarray:
    """The number of the loose piece that each triangle belongs to, in the order in which they were laid down."""
    n = f.max() + 1
    of = connected_components(coo_matrix((np.ones(len(f) * 2), (f[:, [0, 1]].ravel(), f[:, [1, 2]].ravel())), shape=(n, n)), False)[1]
    first = np.full(of.max() + 1, n)
    np.minimum.at(first, of, np.arange(len(of)))
    return np.argsort(np.argsort(first))[of][f[:, 0]]


LAID: dict[str, tuple] = {}


def laid_down(b: Man, plain: str, v: np.ndarray, f: np.ndarray) -> np.ndarray:
    """The number of each loose piece as our own maker laid it down. true.py sorts its points anew, so the maker's own net has to tell."""
    if not LAID:
        LAID["net"], LAID["about"] = np.load(b.work / "rest.npz"), json.loads((b.work / "rest.json").read_text())
    mid, best = v[f].mean(1), (np.inf, None)
    for k, a in LAID["about"].items():
        if a["name"] == plain:
            p, t = (LAID["net"][f"{k}_whole_{x}"] for x in "vf")
            far, at = cKDTree(p[t].mean(1)).query(mid)
            best = min(best, (far.max(), pieces_of(p, t)[at]), key=lambda x: x[0])
    here = pieces_of(v, f)
    votes = coo_matrix((np.ones(len(f)), (here, best[1]))).tocsr()
    return np.asarray(votes.argmax(1)).ravel()[here]


def hearing_bone(k: int):
    """Three loose pieces, one behind the other on the way inwards."""

    def rule(b, v, f, mid, who):
        of = pieces_of(v, f)
        bones = list(np.unique(of[who != 0]))
        bones.sort(key=lambda p: -np.abs(v[f[of == p]][..., 0]).max())
        return of == bones[k]

    return rule


ROOMS = ("left ventricle", "right ventricle", "left atrium", "right atrium")


def room_of(b, mid: np.ndarray, names: tuple = ROOMS) -> tuple[np.ndarray, np.ndarray]:
    """How far each place is from every room of the heart, and the nearest one."""
    far = np.stack([cKDTree(b.get(f"^cavity of {n}")[0]).query(mid)[0] for n in names], 1)
    return far, far.argmin(1)


def heart_room(name: str):
    return lambda b, v, f, mid, who: (who < 5) & (room_of(b, mid)[1] == ROOMS.index(name))


def between(b, v, f, mid, who):
    """The wall that both main rooms share, as far as the cut shows it."""
    far, _ = room_of(b, mid)
    out = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    ends = np.cross(b.get("leaflet of mitral")[0].mean(0) - b.get("leaflet of tricuspid")[0].mean(0), [0, 1.0, 0])
    face = out @ (ends * np.sign(ends[2]) / np.linalg.norm(ends) * 0.64 + np.array([0, 0.77, 0])) > 0.80 * np.linalg.norm(out, axis=1)
    return (who < 5) & face & (far[:, 0] < 0.013) & (far[:, 1] < 0.013) & (far[:, :2].max(1) + 0.004 > far[:, :2].sum(1) / 2)


def heart_valve(name: str):
    """The flaps are loose pieces beside the walls."""

    def rule(b, v, f, mid, who):
        far = [cKDTree(b.get(f"leaflet of {k}")[0]).query(mid)[0] for k in (name, "tricuspid" if name == "mitral" else "mitral")]
        of = pieces_of(v, f)
        return (of > 0) & (np.bincount(of)[of] > 800) & (far[0] < far[1])

    return rule


def threads(b, v, f, mid, who):
    """Those that we drew are small loose pieces. The measured flaps have theirs too: a flap looks two ways, a thread looks all round."""
    of = pieces_of(v, f)
    small = np.bincount(of)[of] <= 800
    out = small.copy()
    n = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    ways = np.einsum("ij,ik->ijk", n, n) / np.maximum(np.linalg.norm(n, axis=1), 1e-15)[:, None, None]
    for p in np.unique(of[~small & (of > 0)]):
        at = np.where(of == p)[0]
        near = cKDTree(mid[at]).query_ball_point(mid[at], 0.0025)
        most = np.linalg.eigvalsh(np.stack([ways[at[k]].sum(0) for k in near]))
        out[at] = most[:, 2] / most.sum(1) < 0.72
    return out


def ring(kind: str):
    """What does not belong to the snail goes to the ring, or the hall, whose skin is nearest."""

    def rule(b, v, f, mid, who):
        near = np.abs(fields((mid - ear_canal(b, 1)[1]) * 1000)[:, 1:]).argmin(1)
        return (who != 0) & (near == ("hall", *RINGS).index(kind))

    return rule


def wire(kind: str):
    """The wires of the heart are loose pieces, in the order in which inside.py lays them down."""
    plain = "Wiring of the heartbeat"
    at = {"start": (1, 2), "relay": (2, 3), "paths": (3, 6), "bundle": (6, 7)}

    def rule(b, v, f, mid, who):
        of = laid_down(b, plain, v, f)
        if kind in at:
            return (of >= at[kind][0]) & (of < at[kind][1])
        near = room_of(b, mid, ("left ventricle", "right ventricle"))[1]
        whose = np.round(np.bincount(of, near) / np.maximum(np.bincount(of), 1)).astype(int)[of]
        return (of >= 7) & (whose == ("left", "right").index(kind))

    return rule


def band(plain: str, numbers: str):
    """What we drew as loose pieces, in the order in which its maker lays them down: "0 3-5" are the first one and the fourth to the sixth."""
    spans = [(w + "-" + w).split("-")[:2] for w in numbers.split()]
    return lambda b, v, f, mid, who: np.isin(laid_down(b, plain, v, f), [n for a, z in spans for n in range(int(a), int(z) + 1)])


def bag(plain: str, name: str):
    """The bag round a joint and the bands woven into it, told by the angle round the way through the joint."""

    def rule(b, v, f, mid, who):
        from joints import turning, wrapped

        _, path, _, bands = wrapped(b)[plain]
        p, _, u, w = turning(path)
        i = cKDTree(p).query(mid)[1]
        a = np.degrees(np.arctan2(((mid - p[i]) * w[i]).sum(1), ((mid - p[i]) * u[i]).sum(1)))
        on = {k: np.abs((a - at + 180) % 360 - 180) < half * 0.87 for k, (at, half) in bands.items()}
        return ~np.any(list(on.values()), axis=0) if name == "bag" else on[name]

    return rule


def kidney_basin(b, v, f, mid, who, low: bool = False):
    """Where the cups meet, and the pipe that leaves from there."""
    urine = who == 3
    end = mid[urine][:, 1].min()
    high = mid[urine][:, 1].max()
    inner = mid[:, 0] < np.percentile(mid[urine][:, 0], 62)
    level = end + (high - end) * 0.42
    return urine & ((mid[:, 1] < level) & (mid[:, 0] < np.percentile(mid[urine][:, 0], 45)) if low else inner & (mid[:, 1] >= level) & (mid[:, 1] < end + (high - end) * 0.68))


def fine_net(b, v, f, mid, who):
    """The threads on the sacs are the small loose pieces."""
    of = pieces_of(v, f)
    return np.isin(who, (3, 4)) & (np.bincount(of)[of] < 90)


def opening(s: float, wide: float, long: float):
    def rule(b, v, f, mid, who):
        low, high = v.min(0), v.max(0)
        s0 = low[2] + (high[2] - low[2]) * 0.476  # the middle of the way in lies here, on the length of the plate
        return (np.hypot(mid[:, 0] / wide, (mid[:, 2] - s0 - s) / long) < 1) & (mid[:, 1] > low[1] + 0.0085)

    return rule


HARD = ("Inside of a tooth",)  # painted without a passage from one colour to the next
ONLY = {"Throat": "lining"}  # the rules of this part speak only of what has this colour
OTHERS = {"Inside of the heart": ("ventricle", "atrium", "valve")}  # colours of a part that no line of the list names

RULES = {
    ("Tailbone and base of the spine", "sacrum"): lambda b, v, f, mid, who: mid[:, 1] >= 0.817,
    ("Tailbone and base of the spine", "coccyx"): lambda b, v, f, mid, who: mid[:, 1] < 0.817,
    ("Hip bone", "ilium"): hip(0), ("Hip bone", "ischium"): hip(1), ("Hip bone", "pubis"): hip(2),
    **{("Thigh bone", f"femur {k}"): femur(k) for k in ("head", "neck", "bumps", "shaft", "knee")},
    ("Knee cushions", "inner"): lambda b, v, f, mid, who: mid[:, 0] < 0.0735,
    ("Knee cushions", "outer"): lambda b, v, f, mid, who: mid[:, 0] >= 0.0735,
    **{("Large bowel", k): colon(k) for k in ("caecum", "ascending", "descending", "sigmoid")},
    ("First part of the small bowel", "bulb"): bow(40, 128), ("First part of the small bowel", "down"): bow(128, 222),
    ("First part of the small bowel", "level"): bow(222, 295),
    ("First part of the small bowel", "up"): lambda b, v, f, mid, who: ~bow(40, 295)(b, v, f, mid, who),
    **{("Stomach", k): stomach(k) for k in ("dome", "body", "outlet")},
    **{("Pancreas", k): pancreas(k) for k in ("head", "neck", "body", "tail")},
    ("Saliva glands", "parotid"): lambda b, v, f, mid, who: np.abs(mid[:, 0]) > 0.045,
    ("Eyes", "eye white"): eye("white"), ("Eyes", "eye nerve"): eye("nerve"),
    ("Heart", "right ventricle"): right_ventricle,
    **{("Heart", f"vessels {k}"): on_the_heart(k) for k in ("artery", "vein")},
    **{("Hearing bones and eardrum", f"hearing bone {k + 1}"): hearing_bone(k) for k in (1, 2)},
    ("Nail", "nail moon"): lambda b, v, f, mid, who: (who == 2) & (mid[:, 1] > np.median(mid[who == 0][:, 1])),
    ("Smallest blood vessels", "small artery"): lambda b, v, f, mid, who: mid[:, 0] - np.ptp(v[:, 0]) / 2 - v[:, 0].min() < -0.0090,
    ("Smallest blood vessels", "small vein"): lambda b, v, f, mid, who: mid[:, 0] - np.ptp(v[:, 0]) / 2 - v[:, 0].min() > 0.0090,
    ("Smallest blood vessels", "finest net"): lambda b, v, f, mid, who: np.abs(mid[:, 0] - np.ptp(v[:, 0]) / 2 - v[:, 0].min()) <= 0.0090,
    **{("Inside of the heart", f"room {n}"): heart_room(n) for n in ROOMS},
    ("Inside of the heart", "wall between"): between,
    **{("Inside of the heart", f"valve {n}"): heart_valve(n) for n in ("mitral", "tricuspid")},
    ("Inside of the heart", "threads"): threads,
    **{("Inner ear", f"ring {n}"): ring(n) for n in ("hall", *RINGS)},
    **{("Wiring of the heartbeat", f"wire {n}"): wire(n) for n in ("start", "paths", "relay", "bundle", "left", "right")},
    ("Inside of the kidney", "basin"): kidney_basin,
    ("Inside of the kidney", "pipe"): lambda *x: kidney_basin(*x, low=True),
    ("Air sacs of the lung", "net on the sacs"): fine_net,
    **{(k, "bags"): lambda b, v, f, mid, who, k=k: (laid_down(b, k, v, f) % 3 == 0) & (who == 1) for k in ("Finger joint bands", "Toe joint bands")},
    **{(f"{k} joint bands", n): bag(f"{k} joint bands", n) for k, names in (("Shoulder", "bag front top"), ("Elbow", "bag inner outer"), ("Wrist", "bag palm back inner outer"), ("Hip", "bag front low back")) for n in names.split()},
    ("Vulva", "low end"): lambda b, v, f, mid, who: (who == 2) & (mid[:, 2] < 0.080),
    ("Vulva", "urine opening"): opening(0.0050, 0.0021, 0.0026),
    ("Vulva", "birth opening"): opening(-0.0095, 0.0056, 0.0066),
    ("Bile ducts", "main bile duct"): lambda b, v, f, mid, who: (who == 1) & (mid[:, 1] < b.get("^cystic duct$")[0][:, 1].min() + 0.002),
    ("Skin", "hair"): hair_root,
    ("Ears", "ear canal"): lambda b, v, f, mid, who: (who == 0) & (np.abs(mid[:, 0]) < 0.0580),
    ("Thyroid", "right lobe"): lambda b, v, f, mid, who: mid[:, 0] < -0.0085,
    ("Thyroid", "left lobe"): lambda b, v, f, mid, who: mid[:, 0] > 0.0085,
    ("Thyroid", "isthmus"): lambda b, v, f, mid, who: np.abs(mid[:, 0]) <= 0.0085,
    **{("Throat", k): throat(k) for k in ("upper", "middle", "lower")},
    **{("Nerves of the spine", f"nerve {level}"): spine_nerve(k) for k, level in enumerate(LEVELS)},
    **{("Air rooms of the face", k): rooms(k) for k in ("forehead", "cheek", "sieve", "behind")},
}  # fmt: skip


def rule(plain: str, words: str):
    """The line that `rule <words>` in details.txt asks for. Loose pieces of our own are told by their numbers alone."""
    return band(plain, words[5:]) if words.startswith("band ") else RULES[plain, words]
