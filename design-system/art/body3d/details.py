"""The details of the parts: the bones of the wrist, the four heads of the thigh muscle, the chambers of the heart. On its own page one touches them.

    python -I details.py <downloads> <work> [name ...]        reads details.txt, writes <work>/details/<part>.npz

No shape is made here. Each triangle of a true form is told what it belongs to: to the measured piece that lies nearest. Where the archives hold
only the whole, a rule from the textbook draws the line (rules.py), and README.md says which.
"""

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402, F401  brings bpy, which has to come first
import numpy as np  # noqa: E402
from inner import RENAMED, brain_nodes, laid  # noqa: E402
from names import OWN_RIGHT, bare, named, side  # noqa: E402
from organs import Man, her_pelvis  # noqa: E402
from rules import HARD, ONLY, OTHERS, rule  # noqa: E402
from scipy.sparse import coo_matrix  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402
from ship import near_only, slug  # noqa: E402
from sources import Glb  # noqa: E402
from tissue import REAL  # noqa: E402

LIST = Path(__file__).with_name("details.txt")
FAR = 0.008  # what lies further from every named piece of an organ than this has no name of its own
FULL = ("Brain", "Lungs", "Liver")  # these are divided without a rest, as bones, muscles and vessels are


def wanted_list() -> dict[tuple[str, str], list[tuple[str, str, str]]]:
    out: dict = {}
    for line in LIST.read_text(encoding="utf-8").splitlines():
        if line.startswith("["):
            layer, _, plain = line.strip("[]").partition(" ")
            now = out.setdefault((layer, plain), [])
        elif line and not line.startswith("#"):
            now.append(tuple(x.strip() for x in line.split(" ; ")))
    return out


def strewn(v: np.ndarray, f: np.ndarray, many: int) -> np.ndarray:
    """Points strewn evenly over a net."""
    r, a, b, c = np.random.default_rng(1), v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    room = np.linalg.norm(np.cross(b - a, c - a), axis=1)
    i, x, y = r.choice(len(f), many, p=room / room.sum()), *r.random((2, many, 1))
    x, y = np.where(x + y > 1, 1 - x, x), np.where(x + y > 1, 1 - y, y)
    return a[i] + (b[i] - a[i]) * x + (c[i] - a[i]) * y


class Finder:
    def __init__(self, man: Man) -> None:
        self.man, self.files = man, {}
        self.bare = [bare(n) for n in man.low]
        self.where = {"p": her_pelvis(man)}

    def of_part(self, layer: str, plain: str, at: str) -> list[int]:
        """The measured pieces that make up a part, as true.py puts them together. For an organ all of them."""
        if layer == "organs":
            return [i for i, a in enumerate(self.man.about) if a["kind"] not in ("muscle", "skin", "left out")]
        kinds = {"bones": ("bone", "tooth"), "muscles": ("muscle",), "vessels": ("artery", "vein")}[layer]
        out = []
        for i, a in enumerate(self.man.about):
            if a["kind"] in kinds and named(a["name"], a["kind"])[0] == plain:
                x = self.man.take([i])[0][:, 0].mean()
                if not at or side(plain, a["name"], x) in ("", at):
                    out.append(i)
        if plain == "Skull":
            out += [i for i, n in enumerate(self.man.low) if n.endswith("tooth") or n.startswith("mandible")]
        return out

    def points(self, how: str, among: list[int], v: np.ndarray) -> np.ndarray | None:
        """Points on the pieces that `how` names, in the space of the part."""
        file, _, words = how.partition(":") if re.match(r"(f|p|f-\w+):", how) else ("", "", how)
        if not file:
            ids = [i for i in among if re.search(words, self.man.low[i]) or re.search(words, self.bare[i])]
            return np.concatenate([strewn(*self.man.take([i]), 1500) for i in ids]) if ids else None
        if file in "fp":
            net = self.man.atlas("f", words)
            return strewn(self.where["p"](net[0]) if file == "p" else net[0], net[1], 6000)
        if file == "f-brain" and np.abs(v.mean(0)).max() > 0.2:  # an inner part lies in the man, the whole brain round the middle of its page
            self.files.setdefault("get", brain_nodes(self.man))
            return strewn(*self.files["get"](words), 6000)
        g = self.files.setdefault(file, Glb(self.man.src / "hra" / f"{file}.glb"))
        name = lambda n: f"Allen_{RENAMED.get(n[6:-2], n[6:-2])}{n[-2:]}" if n.startswith("Allen") else n  # noqa: E731
        got = [strewn(*g.mesh(i), 3000) for i, x in enumerate(g.nodes) if "mesh" in x and re.search(words, name(x["name"]))]
        return np.concatenate(got) if got else None

    def moved(self, how: str, points: list, v: np.ndarray, f: np.ndarray) -> list:
        """Pieces of the other atlas lie elsewhere: all of them together are laid on the part."""
        if how.startswith("f-") and np.abs(v.mean(0)).max() < 0.2:
            every = np.concatenate([p for p in points if p is not None])
            off = (v.min(0) + v.max(0)) / 2 - (every.min(0) + every.max(0)) / 2
            tree = cKDTree(v)
            for _ in range(20):
                d, j = tree.query(every + off)
                near = d < np.quantile(d, 0.6)
                off = off + (v[j[near]] - (every + off)[near]).mean(0)
            return [None if p is None else p + off for p in points]
        if how.startswith("f:"):
            to = laid(np.concatenate(points)[::3], strewn(v, f, 9000))
            return [to(p) for p in points]
        return points


def by_colour(c: np.ndarray, f: np.ndarray, lines: list, others: tuple = ("resting",), hard: bool = False) -> np.ndarray:
    """What a triangle is painted with. A colour that no line names has no detail. `hard`: no two colours run into each other, two corners decide."""
    kinds = [(i, n) for i, (how, *_) in enumerate(lines) if how.startswith("colour ") for n in how[7:].split("|")]
    others = [n for n in others if n not in [k for _, k in kinds]]
    tones = np.sqrt(np.array([clay.linear(REAL[n][0]) for n in [k for _, k in kinds] + others]))
    of = np.array([i for i, _ in kinds] + [-1] * len(others))
    if hard:
        a, b, d = of[cKDTree(tones).query(np.sqrt(np.clip(c, 0, 1)))[1]][f].T
        return np.where((b == d) & (a != b), b, a)
    near = np.linalg.norm(np.sqrt(np.clip(c, 0, 1))[f].mean(1)[:, None] - tones[None], axis=2)
    return of[near.argmin(1)]


def mixed(c: np.ndarray, f: np.ndarray, tone: str, tones: list[str]) -> np.ndarray:
    """How much of a tone is in the paint of each triangle, where these tones run into each other."""
    a = np.r_[np.array([clay.linear(REAL[n][0]) for n in tones]).T, np.ones((1, len(tones)))]
    return (np.linalg.pinv(a) @ np.c_[c[f].mean(1), np.ones(len(f))].T)[tones.index(tone)]


def calmed(who: np.ndarray, f: np.ndarray, many: int, times: int = 6) -> np.ndarray:
    """Each triangle listens to its neighbours, so that no crumbs of one detail lie in another."""
    n = f.max() + 1
    at = coo_matrix((np.ones(f.size), (np.repeat(np.arange(len(f)), 3), f.ravel())), shape=(len(f), n)).tocsr()
    for _ in range(times):
        votes = at @ (at.T @ coo_matrix((np.ones(len(f)), (np.arange(len(f)), who + 1)), shape=(len(f), many + 1)).tocsr())
        own = coo_matrix((np.full(len(f), 1.5), (np.arange(len(f)), who + 1)), shape=(len(f), many + 1)).tocsr()
        who = np.asarray((votes + own).argmax(1)).ravel() - 1
    return who


def details(find: Finder, path: Path, layer: str, plain: str, lines: list) -> None:
    z = np.load(path)
    v, f, at = z["v"], z["f"], json.loads(str(z["about"]))["side"]
    mid, how = v[f].mean(1), [x[0] for x in lines]
    own = ~near_only(z)[f].all(1)  # what stands beside it only for company has no name here
    who = np.full(len(f), -1)
    if any(h.startswith("colour ") for h in how):
        who = by_colour(z["c"], f, lines, ("resting", *OTHERS.get(plain, ())), plain in HARD)
    elif not all(h.startswith("rule ") for h in how):
        only = [re.match(r"in ([\w|]+): (.*)", h) for h in how]  # the paint says it is a vessel, the piece says which
        how = [m[2] if m else h for m, h in zip(only, how)]
        among = find.of_part(layer, plain, at)
        used = np.unique(f[own])
        points = find.moved(next(h for h in how if not h.startswith("rule ")), [None if h.startswith("rule ") else find.points(h, among, v) for h in how], v[used], np.searchsorted(used, f[own]))
        far = np.full((len(lines), len(f)), np.inf)
        for i, p in enumerate(points):
            if p is not None:
                far[i] = cKDTree(p).query(mid, workers=-1)[0]
            elif not how[i].startswith("rule "):
                print(f"    {plain}: nothing found for {how[i]}")
        for i, m in enumerate(only):
            if m:  # a fine vessel on the heart is as wide as its paint, and has the wall below it as its neighbour
                painted = mixed(z["c"], f, m[1], ["ventricle", "atrium", "artery", "vein"]) > 0.35
                far[i] = np.where(painted & (far[i] < 0.004), far[i] - 0.004, np.inf)
        who = np.where(far.min(0) < (FAR if layer == "organs" and plain not in FULL else 9), far.argmin(0), -1)
    held = by_colour(z["c"], f, [("colour " + ONLY[plain],)]) == 0 if plain in ONLY else np.full(len(f), True)
    for i, h in enumerate(how):
        if h.startswith("rule "):
            who[rule(plain, h[5:])(find.man, v, f, mid, who) & held] = [x[1] for x in lines].index(lines[i][1])
    who = np.where(own, calmed(who, f, len(lines)), -1)
    room = np.bincount(who[who >= 0], minlength=len(lines))
    names = [x[1:] for x in lines]
    again = np.array([x in names[:i] for i, x in enumerate(names)])  # a rule may speak once more of a detail that has a line already
    if (gone := (room == 0) & ~again).any():
        print(f"    {plain}: no triangle for {[names[i][0] for i in np.where(gone)[0]]}")
    who = np.where(who < 0, -1, (np.cumsum(~again) - 1)[who])
    names = [x for x, a in zip(names, again) if not a]
    np.savez(WORK / "details" / path.name, who=who, names=json.dumps(names, ensure_ascii=False))
    print(f"  {path.stem:44} {len(names):3}  {(who < 0)[own].mean():5.1%} without a name", flush=True)


if __name__ == "__main__":
    SRC, WORK = map(Path, sys.argv[1:3])
    (WORK / "details").mkdir(exist_ok=True)
    finder = Finder(Man(SRC, WORK))
    for (kind, part), rows in wanted_list().items():
        if sys.argv[3:] and part not in sys.argv[3:]:
            continue
        ends = ("", "_left", "_right") if part in OWN_RIGHT else ("", "_left")
        found = [p for e in ends if (p := WORK / "true" / f"{slug(kind, part)}{e}.npz").exists()]
        if not found:
            print(f"    no part is called {part}")
        for one in found:
            details(finder, one, kind, part, rows)
