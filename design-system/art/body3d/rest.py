"""The rest, so that nothing is missing: small and inner parts that were measured (inner.py),
what we draw after the textbook (outer.py, bands.py), organs opened (inside.py), and what the app never shows on the figure (quiet.py).

    python -I rest.py <downloads> <work> [maker ...]        writes <work>/rest.npz and rest.json

Each part comes twice: whole, for the page that shows it alone (true.py), and light, for the body (layers.py).
"""

import json
import multiprocessing
import re
import sys
import time
import traceback
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import bands  # noqa: E402
import inner  # noqa: E402
import inside  # noqa: E402
import numpy as np  # noqa: E402
import outer  # noqa: E402
import quiet  # noqa: E402
import sacs  # noqa: E402
from drawn import mirrored  # noqa: E402
from inner import cut  # noqa: E402
from organs import Made, Man, merged, simple  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402
from shapes import tint  # noqa: E402

LIGHT = {"organs": 800, "bones": 900, "muscles": 700, "vessels": 700, "nerves": 700, "lymph": 1500}
MAKERS = {m.__name__: m for m in (*inner.MEASURED, *outer.DRAWN, *inside.OPENED, *bands.BANDS, sacs.sacs, *quiet.QUIET)}
SPINE = "(thoracic|lumbar|cervical) vertebra$|^atlas$|^axis$|^sacrum$|intervertebral disk"
BESIDE = {  # a thin part says little alone: on its page the measured bones or vessels beside it stand there too, pale
    "chew_in": "^mandible$",
    "chain": SPINE, "web": SPINE.replace("|cervical", "").replace("|^atlas$|^axis$", ""), "lymph_main": SPINE, "lymph_belly": "^(abdominal aorta|inferior vena cava)$|lumbar vertebra$|(eleventh|twelfth) thoracic vertebra$|common iliac artery$",
    "lymph_chest": "^(trachea|sternum)$|manubrium|(main|lobar) bronchus|^arch of aorta|ascending aorta|^descending thoracic aorta$", "lymph_right": "^right (first|second) rib$|^right clavicle$|(first|second) thoracic vertebra$|(sixth|seventh) cervical vertebra$",
    "eleven": "^left (clavicle|scapula)$|cervical vertebra$|^atlas$|^axis$", "neck_skin": "^left clavicle$|cervical vertebra$|^atlas$|^axis$", "lymph_neck": "^left clavicle$|cervical vertebra$|^atlas$|^axis$|^mandible$",
    "axillary": "^left (humerus|scapula)$", "blade_n": "^left (humerus|scapula|clavicle)$", "arm_skin": "^left (humerus|radius|ulna)$", "lymph_arm": "^left (humerus|radius|ulna|scapula|clavicle)$", "lymph_elbow": "^left (humerus|radius|ulna)$",
    "lymph_armpit": "^left (humerus|scapula|clavicle|first rib|second rib|third rib|fourth rib|fifth rib)$",
    "leg_web": "^left hip bone$|^sacrum$|lumbar vertebra$", "groin": "^left hip bone$|^sacrum$|lumbar vertebra$", "gluteal": "^left (hip bone|femur)$|^sacrum$", "pudendal": "^left hip bone$|^sacrum$", "lymph_pelvis": "^left hip bone$|^sacrum$|(fourth|fifth) lumbar vertebra$", "lymph_groin": "^left (hip bone|femur)$",
    "thigh_skin": "^left (hip bone|femur)$", "back_skin": "^left (hip bone|femur)$", "sural": "^left (femur|tibia|fibula|calcaneus|talus)$", "lymph_leg": "^left (femur|tibia|fibula|patella|calcaneus|talus|hip bone)$", "lymph_knee": "^left (femur|tibia|fibula)$",
    "sac_shoulder": "^left (humerus|scapula|clavicle)$", "sac_elbow": "^left (humerus|radius|ulna)$", "sac_hip": "^left (hip bone|femur)$", "sac_knee": "^left (femur|tibia|fibula|patella)$", "sac_heel": "^left (calcaneus|talus|tibia|fibula)$|^left calcaneal tendon$",
    "lip_shoulder": "^left scapula$", "lip_hip": "^left hip bone$", "spine_back": SPINE + "|^occipital bone$",
}  # fmt: skip
MAN: list[Man] = []


def beside(man: Man, there: np.ndarray, words: str, many: int = 9000, room: float = 0.0) -> Made:
    """The bones or vessels beside the points of a part, pale, a little longer than the part and closed where they are cut."""
    v, f = man.get(words)
    room = room or 0.030 + 0.10 * np.ptp(there[:, 1])
    low, high = np.maximum(v.min(0), [-9, there[:, 1].min() - room, -9]), np.minimum(v.max(0), [9, there[:, 1].max() + room, 9])
    step = max(0.0009, float((np.prod(high - low) / 7e6) ** (1 / 3)))
    at = low - 5 * step
    x = clay.form(v, f, step, 0.0005, 0.8, (at, tuple(np.ceil((high - low) / step).astype(int) + 11)), 0.003)
    y = at[1] + np.arange(x.phi.shape[1]) * step
    x.phi[:] = np.maximum(x.phi, np.maximum(low[1] - y, y - high[1])[None, :, None])
    out = Made.__new__(Made)
    out.v, out.f = clay.skin(x, many)
    out.n, out.c = x.normal(out.v), np.repeat(tint("resting")[None], len(out.v), 0)
    return out


def womb(man: Man) -> Made:
    """Her womb, tubes and ovaries, pale, for the vessels that go there."""
    to = inner.her_pelvis(man)

    def pale(names: str, many: int, step: float, more: float, soft: float) -> Made:
        v, f = man.atlas("f", names)
        return simple((to(v), f), "resting", many, step, more, soft, 0.003)

    tubes = pale("ampulla_of_uterine|isthmus_of_fallopian|infundibulum", 3000, 0.0005, 0.0006, 0.9)
    return merged(pale("body_of_uterus|fundus_of_uterus|cornua|wall_of_uterus|lower_uterine|VH_F_cervix", 3000, 0.0009, 0.0002, 1.2), tubes, pale("_ovary$", 1200, 0.0005, 0.0002, 1.2))


def light(m: Made, many: int) -> Made:
    pale = (np.abs(m.c - tint("resting")) < 1e-4).all(1)
    if pale.any():  # what it lies on is there already, in the body
        m = cut(m, ~pale[m.f].all(1))
    if len(m.f) <= many:
        return m
    out = Made.__new__(Made)
    out.v, out.f = clay.fewer(m.v, m.f, many)
    near = cKDTree(m.v).query(out.v)[1]
    out.n, out.c = m.n[near], m.c[near]
    return out


def run(name: str) -> dict:
    t, out = time.time(), {}
    try:
        for k, (plain, medical, layer, m, how) in MAKERS[name](MAN[0]).items():
            how = how.split()
            if k in BESIDE:
                m = merged(m, beside(MAN[0], m.v, BESIDE[k]))
            if re.match("(womb|ovary)_(artery|vein)", k):
                m = merged(m, womb(MAN[0]))
            about = {"name": plain, "medical": medical, "layer": layer, "maker": name, **{w: True for w in ("hidden", "ours", "quiet") if w in how}}
            if sex := next(({"her": "f", "his": "m"}[w] for w in how if w in ("her", "his")), ""):
                about["sex"] = sex
            if any(w.startswith(("turn=", "tilt=")) for w in how):  # so it stands on its page: turned to its left, tipped to the front
                about["turn"] = [next((float(w[5:]) for w in how if w.startswith(k)), 0) for k in ("turn=", "tilt=")]
            if file := next((w[5:] for w in how if w.startswith("file=")), ""):  # hers and his have one name
                about["file"] = file
            if "right" in how:  # measured by itself, not the left one turned round
                about["own"] = True
            many = next((int(w) for w in how if w.isdigit()), LIGHT[layer] // (2 if "pair" in how else 1))
            both = (("_l", "Left", m), ("_r", "Right", mirrored(m))) if "pair" in how else (("", next((w.capitalize() for w in how if w in ("left", "right")), ""), m),)
            for end, side, one in both:
                out[k + end] = (about | ({"side": side} if side else {}), one, light(one, many))
    except Exception:
        traceback.print_exc()
    print(f"{name:14} {time.time() - t:5.1f} s ", {k: (len(m.f), len(x.f)) for k, (_, m, x) in out.items() if not k.endswith("_r")}, flush=True)
    return {k: (a, *((x.v, x.f, x.n, x.c) for x in (m, small))) for k, (a, m, small) in out.items()}


if __name__ == "__main__":
    src, work = Path(sys.argv[1]), Path(sys.argv[2])
    MAN.append(Man(src, work))
    only = sys.argv[3:] or list(MAKERS)
    told, nets = {}, {}
    if sys.argv[3:] and (work / "rest.npz").exists():
        old = json.loads((work / "rest.json").read_text())
        told = {k: a for k, a in old.items() if a["maker"] not in only and a["maker"] in MAKERS}
        z = np.load(work / "rest.npz")
        nets = {x: z[x] for x in z.files if x.rsplit("_", 2)[0] in told}
    with multiprocessing.get_context("fork").Pool(4) as pool:
        for made in pool.imap_unordered(run, only):
            for k, (about, whole, small) in made.items():
                told[k] = about
                nets |= {f"{k}_whole_{a}": x for a, x in zip("vfnc", whole)} | {f"{k}_light_{a}": x for a, x in zip("vfnc", small)}
    np.savez(work / "rest.npz", **nets)
    (work / "rest.json").write_text(json.dumps(told, indent=0))
    print(len(told), "parts")
