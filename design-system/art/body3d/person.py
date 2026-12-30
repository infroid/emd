"""The two people of the body map: a friendly face, eyes, hair and light clothes, out of Anny (Naver Labs, Apache-2.0, shapes CC0).

    python -I person.py <work> [f|m ...]

Never use Anny's part named "smplx": that one is not for commercial use. Reads what fit.py wrote, writes <work>/person_<f|m>.npz: a net of
the skin and the rim of the lips for carry.py, and the finished pieces (skin, eyes, hair, clothes) with their colours. Metres, y up, front to z, x+ to their left.
"""

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import bpy  # noqa: E402
import numpy as np  # noqa: E402
from scipy.interpolate import CubicSpline  # noqa: E402
from scipy.ndimage import gaussian_filter  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402

BOTH = {"proportions": 0.75, "age": 0.6, "weight": 0.47, "african": 0.12, "asian": 0.33, "caucasian": 0.55}
WHO = {
    "f": {"gender": 1.0, "height": 0.5, "muscle": 0.45, "cupsize": 0.35, "firmness": 0.7, **BOTH},
    "m": {"gender": 0.0, "height": 0.42, "muscle": 0.5, "cupsize": 0.5, "firmness": 0.5, **BOTH},
}
PAIRS = {
    "eye-scale-incr": 1.0, "eye-height1-incr": 0.35, "eye-height2-incr": 0.45, "eye-height3-incr": 0.35, "eye-bag-incr": -0.6, "cheek-volume-incr": 0.5,
}  # fmt: skip
FACE = {
    "mouth-angles-up": 0.9, "mouth-dimples-out": -0.3, "nose-volume-incr": -0.5, "head-fat-incr": 0.25, "mouth-laugh-lines-out": -0.4,
    "nose-hump-incr": -0.4, "head-age-incr": -0.6, "neck-scale-horiz-incr": -0.2, "forehead-trans-forward": 0.1,
    "head-scale-vert-incr": 0.35, "head-scale-horiz-incr": 0.55, "head-scale-depth-incr": 0.35,
}  # fmt: skip
SMILE = {"mouthSmileLeft": 0.42, "mouthSmileRight": 0.42, "cheekSquintLeft": 0.25, "cheekSquintRight": 0.25}
OWN = {
    "f": {"nose-scale-horiz-incr": -0.4, "chin-width-incr": -0.35, "mouth-scale-horiz-incr": 0.15, "chin-prominent-incr": -0.1, "eyebrows-angle-up": 0.2},
    "m": {"nose-scale-horiz-incr": -0.25, "nose-scale-vert-incr": -0.15, "chin-bones-incr": -0.2, "mouth-scale-horiz-incr": 0.2},
}
LOOK = {
    "f": {"skin": "#CE9670", "lip": "#C96F68", "blush": "#DE8168", "hair": "#4A3230", "iris": "#7A4B2C", "top": "#B9A9EA", "low": "#7F6CC9"},
    "m": {"skin": "#C08A63", "lip": "#B06A5C", "blush": "#CE7A60", "hair": "#3B2B2A", "iris": "#6B4329", "top": "#A9C3EC", "low": "#5E73B8"},
}
GROUPS = ["body", "head", "eye_cavity.R", "eye_cavity.L", "mouth_cavity", "eye_front.L", "eye_back.L", "eye_front.R", "eye_back.R", "tongue", "hand.L", "hand.R", "foot.L", "foot.R"]


def linear(h: str) -> np.ndarray:
    c = np.array([int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)])
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def ramp(a: float, z: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - a) / (z - a), 0, 1)
    return t * t * (3 - 2 * t)


def anny_person(sex: str, pose: np.ndarray) -> dict[str, np.ndarray]:
    """Anny in the pose of the measured man, and where its lips and cheeks are."""
    import anny
    import torch
    from anny.face_segmentation import get_face_segmentation_mask

    maker = sys.modules[anny.create_fullbody_model.__module__]
    plain = maker.Anny
    maker.Anny = lambda **k: plain(**{**k, "facial_actions": "all"})  # the older call has no word for a smile
    model = anny.create_fullbody_model(all_phenotypes=True, local_changes="all")
    maker.Anny = plain
    kind = model.template_vertices.dtype
    local = {**{f"{s}-{k}": x for k, x in PAIRS.items() for s in "lr"}, **FACE, **OWN[sex]}

    def pose_with(more: dict[str, float]) -> tuple[np.ndarray, np.ndarray]:
        t = lambda d: {k: torch.tensor([x], dtype=kind) for k, x in d.items()}  # noqa: E731
        o = model(pose_parameters=torch.tensor(pose, dtype=kind), phenotype_kwargs=t(WHO[sex]), local_changes_kwargs=t({**local, **more}), facial_actions=t(SMILE), return_bone_ends=True)
        return tuple(o[k][0].detach().numpy().astype(float) for k in ("vertices", "bone_heads"))

    v, bones = pose_with({})
    faces = model.faces.numpy()
    part = np.zeros(len(faces), int)
    for i, name in enumerate(GROUPS):
        part[np.asarray(get_face_segmentation_mask(model, [name]))] = i
    floor = v[:, 2].min()
    turn = lambda p: np.c_[p[:, 0], p[:, 2] - floor, -p[:, 1]]  # noqa: E731

    def moved(more: dict[str, float]) -> np.ndarray:
        d = np.linalg.norm(pose_with(more)[0] - v, axis=1)
        return d / d.max()

    lips = np.maximum(moved({"mouth-lowerlip-volume-incr": 1.0}), moved({"mouth-upperlip-volume-incr": 1.0}))
    cheeks = np.maximum(moved({"l-cheek-volume-incr": 1.0}), moved({"r-cheek-volume-incr": 1.0}))
    # Which points are arm: the bone that moves them most.
    owner = np.array(model.bone_labels)[model.vertex_bone_indices.numpy()[np.arange(len(v)), model.vertex_bone_weights.numpy().argmax(1)]]
    arm = np.array([w.startswith(("upperarm", "lowerarm", "wrist", "finger", "metacarpal")) for w in owner])
    return {"arm": arm, "v": turn(v), "f": faces, "part": part, "bones": turn(bones), "labels": np.array(model.bone_labels), "lips": lips, "cheeks": cheeks}


def rounder(v: np.ndarray, f: np.ndarray, extra: np.ndarray, levels: int) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """The net of four-sided faces, rounded. `extra` are numbers per point that go along."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new("m")
    me.from_pydata(v.tolist(), [], f.tolist())
    which = me.attributes.new("which", "INT", "FACE")
    which.data.foreach_set("value", np.arange(len(f), dtype=np.int32))
    for k in range(extra.shape[1]):
        me.attributes.new(f"x{k}", "FLOAT", "POINT").data.foreach_set("value", extra[:, k].astype(np.float32))
    o = bpy.data.objects.new("m", me)
    bpy.context.collection.objects.link(o)
    s = o.modifiers.new("s", "SUBSURF")
    s.levels = s.render_levels = levels
    out = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    out.calc_loop_triangles()
    p, t, at, k = np.empty(len(out.vertices) * 3), np.empty(len(out.loop_triangles) * 3, int), np.empty(len(out.loop_triangles), int), np.empty(len(out.polygons), int)
    out.vertices.foreach_get("co", p)
    out.loop_triangles.foreach_get("vertices", t)
    out.loop_triangles.foreach_get("polygon_index", at)
    out.attributes["which"].data.foreach_get("value", k)
    x = np.empty((extra.shape[1], len(out.vertices)), np.float32)
    for i in range(extra.shape[1]):
        out.attributes[f"x{i}"].data.foreach_get("value", x[i])
    return p.reshape(-1, 3), t.reshape(-1, 3), k[at], x.T.astype(float)


def normals(v: np.ndarray, t: np.ndarray) -> np.ndarray:
    n = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
    out = np.zeros_like(v)
    for i in range(3):
        np.add.at(out, t[:, i], n)
    return out / np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-15)


def piece(v: np.ndarray, f: np.ndarray, c: np.ndarray, n: np.ndarray | None = None) -> dict[str, np.ndarray]:
    used, back = np.unique(f, return_inverse=True)
    n = normals(v, f) if n is None else n
    return {"v": v[used], "f": back.reshape(-1, 3), "n": n[used], "c": np.broadcast_to(c, v.shape)[used]}


def together(*many: dict[str, np.ndarray]) -> dict[str, np.ndarray]:
    off = np.cumsum([0, *(len(m["v"]) for m in many)])
    return {**{k: np.concatenate([m[k] for m in many]) for k in "vnc"}, "f": np.concatenate([m["f"] + o for m, o in zip(many, off)])}


def eyeball(middle: np.ndarray, radius: float, way: np.ndarray, iris: str, back: bool = False) -> dict[str, np.ndarray]:
    """A round eye whose rings run about the line of sight, so pupil and iris have clean edges."""
    a = np.radians(np.r_[0, 4, 8, 10.6, 11.4, 14, 19, 24, 28.4, 30, 31.6, 37, 45, 52, 65, 80, 96, *((112, 128, 144, 160, 174) if back else ())])
    b = np.linspace(0, 2 * np.pi, 48, endpoint=False)
    p = np.stack([np.sin(a)[:, None] * np.cos(b), np.sin(a)[:, None] * np.sin(b), np.cos(a)[:, None] * np.ones(48)], -1)
    right = np.cross([0, 1.0, 0], way)
    right /= np.linalg.norm(right)
    p = p.reshape(-1, 3) @ np.stack([right, np.cross(way, right), way])
    i, j = np.meshgrid(np.arange(len(a) - 1), np.arange(48), indexing="ij")
    q = np.stack([i * 48 + j, (i + 1) * 48 + j, (i + 1) * 48 + (j + 1) % 48, i * 48 + (j + 1) % 48], -1).reshape(-1, 4)
    own, dark, white = linear(iris), linear("#1D1414"), linear("#FBF7F4")
    deg = np.degrees(a)[:, None]
    c = np.where(deg < 10.8, dark, np.where(deg < 29, own * (0.85 + 1.25 * ramp(11, 26, deg)), np.where(deg < 31, own * 0.45, white * (1 - 0.10 * ramp(40, 80, deg)))))
    ring = np.repeat(c[:, None], 48, 1).reshape(-1, 3)
    v = middle + p * radius * (1 + 0.035 * np.exp(-((np.repeat(np.degrees(a), 48) / 27) ** 2)))[:, None]
    ball = piece(v, np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]), ring, p)
    # The spot of light that makes an eye look awake.
    spot = way + right * -0.20 + np.cross(way, right) * 0.23
    spot /= np.linalg.norm(spot)
    s1 = np.cross([0, 1.0, 0], spot)
    s1 /= np.linalg.norm(s1)
    s2 = np.cross(spot, s1)
    k = np.linspace(0, 2 * np.pi, 20, endpoint=False)
    rim = spot * 1.046 + 0.082 * (np.cos(k)[:, None] * s1 + np.sin(k)[:, None] * s2)
    dot = np.r_[[spot * 1.052], rim]
    fan = np.stack([np.zeros(20, int), np.arange(20) + 1, (np.arange(20) + 1) % 20 + 1], 1)
    return together(ball, piece(middle + dot * radius, fan, linear("#FFFFFF") * 1.15, np.repeat(spot[None], 21, 0)))


def tube(path: np.ndarray, wide: np.ndarray, flat: np.ndarray, up: np.ndarray, colour: str, sides: int = 10) -> dict[str, np.ndarray]:
    """A soft strip along a path: brows and lashes. `up` is the way out of the face at each point."""
    along = np.gradient(path, axis=0)
    along /= np.linalg.norm(along, axis=1, keepdims=True)
    side = np.cross(along, up)
    side /= np.linalg.norm(side, axis=1, keepdims=True)
    up = np.cross(side, along)
    k = np.linspace(0, 2 * np.pi, sides, endpoint=False)
    p = path[:, None] + side[:, None] * (np.cos(k) * wide[:, None])[..., None] + up[:, None] * (np.sin(k) * flat[:, None])[..., None]
    n = len(path)
    i, j = np.meshgrid(np.arange(n - 1), np.arange(sides), indexing="ij")
    q = np.stack([i * sides + j, i * sides + (j + 1) % sides, (i + 1) * sides + (j + 1) % sides, (i + 1) * sides + j], -1).reshape(-1, 4)
    t = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    v = p.reshape(-1, 3)
    nn = normals(v, t)
    if ((v - np.repeat(path, sides, 0)) * nn).sum() < 0:
        t, nn = t[:, ::-1], -nn
    return piece(v, t, linear(colour), nn)


class Head:
    """The face as numbers: where the eyes sit, and the surface to lay things on."""

    def __init__(self, d: dict[str, np.ndarray]) -> None:
        self.v, self.f, self.part = d["v"], d["f"], d["part"]
        self.top = self.v[:, 1].max()
        skin = self.f[np.isin(self.part, [0, 1])]
        ids = np.unique(skin)
        self.front = ids[(self.v[ids, 1] > self.top - 0.26)]
        self.eyes = {}
        for side, groups in (("L", (5, 6)), ("R", (7, 8))):
            p = self.v[np.unique(self.f[np.isin(self.part, groups)])]
            middle = np.linalg.lstsq(np.c_[2 * p, np.ones(len(p))], (p**2).sum(1), rcond=None)[0][:3]
            self.eyes[side] = (middle, float(np.linalg.norm(p - middle, axis=1).mean()))

    def lid(self, side: str) -> np.ndarray:
        """The rim of the eyelids: the points that skin and eye cavity share, in order round the eye."""
        inner = np.unique(self.f[self.part == GROUPS.index(f"eye_cavity.{side}")])
        both = np.intersect1d(inner, np.unique(self.f[self.part == 1]))
        p, m = self.v[both], self.eyes[side][0]
        return p[np.argsort(np.arctan2(p[:, 1] - m[1], (p[:, 0] - m[0]) * (1 if side == "L" else -1)))]


def on_face(skin: dict[str, np.ndarray], x: np.ndarray, y: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Points on the front of the face at these places, and the way out there."""
    v, n = skin["v"], skin["n"]
    ok = (n[:, 2] > 0.2) & (v[:, 1] > v[:, 1].max() - 0.2)
    d, i = cKDTree(v[ok][:, :2]).query(np.c_[x, y], k=6)
    w = 1 / (d + 1e-5)
    w /= w.sum(1, keepdims=True)
    nn = (n[ok][i] * w[..., None]).sum(1)
    return np.c_[x, y, (v[ok][i, 2] * w).sum(1)], nn / np.linalg.norm(nn, axis=1, keepdims=True)


def face(sex: str, head: Head, skin: dict[str, np.ndarray]) -> dict[str, np.ndarray]:
    look, made = LOOK[sex], []
    for side, sign in (("L", 1), ("R", -1)):
        middle, radius = head.eyes[side]
        way = np.array([-0.03 * sign, -0.02, 1.0])
        made.append(eyeball(middle, radius * 1.0, way / np.linalg.norm(way), look["iris"]))
        rim = head.lid(side)
        out = (rim[:, 0] - middle[0]) * sign
        upper = rim[(rim[:, 1] > np.interp(out, [out.min(), out.max()], [rim[out.argmin(), 1], rim[out.argmax(), 1]]) - 0.0004)]
        upper = upper[np.argsort((upper[:, 0]) * sign)]
        k = np.r_[0, np.cumsum(np.linalg.norm(np.diff(upper, axis=0), axis=1))]
        keep = np.r_[True, np.diff(k) > 1e-4]
        s = np.linspace(0, k[-1], 24)
        path = CubicSpline(k[keep], upper[keep])(s)
        up = path - middle
        up /= np.linalg.norm(up, axis=1, keepdims=True)
        t = np.linspace(0, 1, 24)
        thick = (0.0011 if sex == "f" else 0.0008) * np.sin(np.pi * np.clip(0.08 + t * 0.86, 0, 1)) ** 0.6 * (0.6 + 0.7 * t)
        lift = 0.0007 + (0.0010 if sex == "f" else 0.0002) * t**2
        made.append(tube(path + up * lift[:, None], thick, thick, up, "#2A1B1B"))
        # Brows: one soft stroke, higher at its outer third.
        x = middle[0] + sign * np.linspace(-0.0165, 0.0215, 22)
        arch = (0.0032 if sex == "f" else 0.0020) * np.sin(np.pi * np.clip((t[:: 1][:22] * 0.95) ** 1.35, 0, 1))
        y = middle[1] + (0.0215 if sex == "f" else 0.0205) + arch - 0.0022 * np.linspace(0, 1, 22) ** 3
        path, up = on_face(skin, x, y)
        path = np.c_[path[:, :2], np.convolve(np.pad(path[:, 2], 2, "edge"), np.ones(5) / 5, "valid")]
        k = np.linspace(0, 1, 22)
        broad = (0.0020 if sex == "f" else 0.0028) * (ramp(-0.05, 0.12, k) * (1 - 0.75 * ramp(0.45, 1.0, k)))
        made.append(tube(path + up * 0.0002, broad, broad * 0.55, up, look["hair"]))
    return together(*made)


def lips_closed(rim: np.ndarray) -> dict[str, np.ndarray]:
    """A dark sheet between the lips, so that nothing from inside shows through the smile. `rim` is where lip becomes mouth."""
    x = np.linspace(rim[:, 0].min() + 0.0004, rim[:, 0].max() - 0.0004, 41)
    near = np.abs(rim[:, 0][None] - x[:, None]) < 0.0022
    high, low, deep = (np.array([f(rim[k, a]) for k in near]) for f, a in ((np.max, 1), (np.min, 1), (np.mean, 2)))
    high, low, deep = (np.convolve(np.pad(a, 2, "edge"), np.ones(5) / 5, "valid") for a in (high, low, deep))
    rows = [np.c_[x, y, deep - 0.0003] for y in (high + 0.0012, (high + low) / 2, low - 0.0012)]
    i = np.arange(40)
    quads = np.concatenate([np.stack([i + 41 * (r + 1), i + 1 + 41 * (r + 1), i + 1 + 41 * r, i + 41 * r], 1) for r in range(2)])
    return piece(np.concatenate(rows), np.concatenate([quads[:, :3], quads[:, [0, 2, 3]]]), linear("#8A4640"))


def cloth(f: clay.Form, level: float, cuts: list[np.ndarray], triangles: int, colour: str, body: clay.Form) -> dict[str, np.ndarray]:
    """What lies `level` over the calmed body and ends at `cuts`, with a soft hem."""
    phi = f.phi - level
    r = 0.006
    for c in cuts:
        h = np.clip(0.5 - 0.5 * (phi - c) / r, 0, 1)
        phi = phi * (1 - h) + c * h + r * h * (1 - h)
    x = clay.Form(gaussian_filter(phi, 0.6), f.low, f.step)
    v, t = clay.skin(x, triangles * 2)
    deep = body.at(v[t].mean(1)) < -0.004  # what nobody sees, inside the body
    t = t[~deep]
    used, back = np.unique(t, return_inverse=True)
    v, t = clay.fewer(v[used], back.reshape(-1, 3), triangles)
    return piece(v, t, linear(colour), x.normal(v))


def clothes(sex: str, d: dict[str, np.ndarray], v: np.ndarray, t: np.ndarray) -> dict[str, np.ndarray]:
    bone = {k: d["bones"][i] for i, k in enumerate(d["labels"])}
    step = 0.003
    tall = v[:, 1].max()
    room = clay.block(v[(v[:, 1] > 0.33 * tall) & (v[:, 1] < 0.86 * tall)], step, 0.03)
    body = clay.form(v, t, step, 0.0, 0.6, room)
    p = np.stack(np.meshgrid(*(np.arange(n) * step + room[0][k] for k, n in enumerate(room[1])), indexing="ij"), -1).astype(np.float32)
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    # The cloth does not follow every hollow: the distances are melted first, more at the front of the chest.
    calm = clay.Form(np.minimum(gaussian_filter(body.phi, 4.5) + 0.0015, body.phi + 0.0), room[0], step)
    waist, hip = 0.60 * tall, bone["upperleg01.L"][1]

    def across(a: np.ndarray, b: np.ndarray, share: float, only: np.ndarray) -> np.ndarray:
        """Beyond this part of the bone from a to b nothing is left."""
        w = (b - a) / np.linalg.norm(b - a)
        return np.where(only, (p - (a + (b - a) * share)) @ w.astype(np.float32), -1.0)

    out = []
    arm = np.zeros(room[1], bool)
    close = body.phi < 0.03
    arm[close] = d["arm"][cKDTree(d["v"]).query(p[close], workers=-1)[1]]
    arms = [across(bone[f"upperarm01.{s}"], bone[f"lowerarm01.{s}"], 0.42 if sex == "f" else 0.52, arm & ((x > 0) == (s == "L"))) for s in "LR"]
    neck = (bone["neck01"] + bone["neck02"]) / 2
    neck_at = neck + [0, -0.012, 0.022 if sex == "f" else 0.014]
    hole = (0.082 if sex == "f" else 0.072) - np.sqrt((x / 1.0) ** 2 + ((y - neck_at[1]) / (1.0 if sex == "f" else 0.8)) ** 2 + ((z - neck_at[2]) / 1.1) ** 2)
    chin = y - (neck[1] + 0.02)
    hem = hip + 0.035
    out.append(cloth(calm, 0.0075, [*arms, hole, chin, hem - y], 9000, LOOK[sex]["top"], body))
    legs = [across(bone[f"upperleg01.{s}"], bone[f"lowerleg01.{s}"], 0.50 if sex == "f" else 0.62, (x > 0) if s == "L" else (x <= 0)) for s in "LR"]
    trunk = np.where(arm, 0.01, -1.0)
    out.append(cloth(calm, 0.0060, [*legs, y - waist, trunk], 8000, LOOK[sex]["low"], body))
    return together(*out)


def hair(sex: str, head: Head, v: np.ndarray, t: np.ndarray) -> dict[str, np.ndarray]:
    """Hair as one soft shape with a few strands in it."""
    step, top = 0.0016, head.top
    near = v[v[:, 1] > top - 0.24]
    near = near[np.abs(near[:, 0]) < 0.12]
    room = clay.block(near, step, 0.05)
    skull = clay.form(v, t, step, 0.0, 1.0, room)
    p = np.stack(np.meshgrid(*(np.arange(n) * step + room[0][k] for k, n in enumerate(room[1])), indexing="ij"), -1)
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    eye = (head.eyes["L"][0] + head.eyes["R"][0]) / 2
    ear = v[(v[:, 1] < eye[1] + 0.02) & (v[:, 1] > eye[1] - 0.05) & (v[:, 1] > top - 0.24)]
    ear = ear[np.argsort(ear[:, 0])[-60:]].mean(0)
    middle = np.array([0, eye[1] + 0.035, ear[2] + 0.012])
    ax = np.abs(x)
    fore = z - ear[2]
    # The hairline: high over the forehead, down in front of the ear, round behind it to the neck.
    front_y = eye[1] + (0.066 if sex == "f" else 0.068) - 0.55 * np.maximum(ax - 0.030, 0) - 6.5 * np.maximum(ax - 0.045, 0) ** 2
    side_y = eye[1] - (0.012 if sex == "f" else 0.004)
    back_y = eye[1] - (0.080 if sex == "f" else 0.068)
    line = front_y + (side_y - front_y) * ramp(0.055, 0.018, fore)
    behind = ramp(0.004, -0.030, fore)
    line = line + (back_y - line) * behind
    inside = line - y  # above the line is hair
    lap = np.sqrt((np.maximum(np.abs(ax - ear[0] + 0.004) - 0.018, 0)) ** 2 + ((y - ear[1]) / 1.25) ** 2 + (z - ear[2] - 0.002) ** 2)
    inside = np.maximum(inside, 0.0275 - lap)  # room for the ear
    up = ramp(eye[1] - 0.03, top, y)
    if sex == "f":
        part_x = 0.022
        side = np.where(x > part_x, 1.0, -1.0)
        angle = np.arctan2(y - middle[1] + 0.02, -(z - middle[2]) + 0.10) * 26 + side * ax * 60
        thick = 0.0075 + 0.0085 * up + 0.0011 * np.sin(angle) - 0.0050 * np.exp(-((x - part_x) / 0.0035) ** 2) * ramp(middle[2] - 0.02, middle[2] + 0.03, z)
        phi = skull.phi - thick
    else:
        angle = np.arctan2(x - 0.03, z - middle[2] + 0.16) * 60 + (y - middle[1]) * 90
        quiff = np.exp(-(((x - 0.008) / 0.050) ** 2) - ((z - eye[2] + 0.012) / 0.032) ** 2) * ramp(eye[1] + 0.05, eye[1] + 0.09, y)
        thick = 0.0050 + 0.0130 * ramp(eye[1] + 0.03, top, y) + 0.0085 * quiff + 0.0012 * np.sin(angle) * up
        phi = skull.phi - thick
    r = 0.007
    h = np.clip(0.5 - 0.5 * (phi - inside) / r, 0, 1)
    phi = phi * (1 - h) + inside * h + r * h * (1 - h)
    if sex == "f":
        back = near[near[:, 1] > eye[1] - 0.05][:, 2].min()
        at = np.array([0, eye[1] - 0.030, back - 0.014])
        q = p - at
        swirl = np.sqrt((q[..., 0] / 1.12) ** 2 + (q[..., 1]) ** 2 + (q[..., 2] / 0.86) ** 2)
        bun = swirl - 0.034 - 0.0013 * np.sin(np.arctan2(q[..., 1], q[..., 0]) * 3 + swirl * 330 + q[..., 2] * 150)
        k = 0.010
        h = np.clip(0.5 + 0.5 * (bun - phi) / k, 0, 1)
        phi = bun * (1 - h) + phi * h - k * h * (1 - h)
    f = clay.Form(gaussian_filter(phi, 0.8), room[0], step)
    pv, pt = clay.skin(f, 24000)
    deep = skull.at(pv[pt].mean(1)) < -0.003
    pt = pt[~deep]
    used, back_ = np.unique(pt, return_inverse=True)
    pv, pt = clay.fewer(pv[used], back_.reshape(-1, 3), 11000)
    tone = linear(LOOK[sex]["hair"]) * (0.85 + 0.5 * ramp(eye[1], top, pv[:, 1]))[:, None]
    return piece(pv, pt, tone, f.normal(pv))


def lighter(m: dict[str, np.ndarray], head: np.ndarray, face: int = 20000, rest: int = 24000) -> dict[str, np.ndarray]:
    """Fewer triangles: the face keeps more than arms and legs. Colour and curve come from the fine skin."""
    made = []
    for which, many in ((head, face), (~head, rest)):
        used, back = np.unique(m["f"][which], return_inverse=True)
        v, f = clay.fewer(m["v"][used], back.reshape(-1, 3), many)
        d, i = cKDTree(m["v"][used]).query(v, k=4, workers=-1)
        w = 1 / (d + 1e-6)
        w /= w.sum(1, keepdims=True)
        c, n = ((m[k][used][i] * w[..., None]).sum(1) for k in "cn")
        made.append({"v": v, "f": f, "c": c, "n": n / np.linalg.norm(n, axis=1, keepdims=True)})
    return together(*made)


def person(sex: str, work: Path) -> None:
    d = anny_person(sex, np.load(work / "fit.npz")["pose"])
    head = Head(d)
    seen = ~np.isin(d["part"], [5, 6, 7, 8, 9])
    extra = np.c_[d["lips"], d["cheeks"]]
    v, t, from_, x = rounder(d["v"], d["f"][seen], extra, 2)
    part = d["part"][seen][from_]
    look = LOOK[sex]
    c = np.repeat(linear(look["skin"])[None], len(v), 0)
    lips = ramp(0.22, 0.55, x[:, :1])
    c = c * (1 - 0.8 * lips) + linear(look["lip"]) * 0.8 * lips
    eye = (head.eyes["L"][0] + head.eyes["R"][0]) / 2
    warm = 0.27 * ramp(0.15, 0.9, x[:, 1])
    warm = np.maximum(warm, 0.16 * np.exp(-(((v - [0, eye[1] - 0.045, v[:, 2].max()]) / [0.012, 0.012, 0.03]) ** 2).sum(1)))
    c = c * (1 - warm[:, None]) + linear(look["blush"]) * warm[:, None]
    dark = np.zeros(len(v), bool)
    dark[np.unique(t[part == 4])] = True
    c[dark] = linear("#8A4640")
    skin = {"v": v, "f": t, "c": c, "n": normals(v, t)}
    rim = v[np.intersect1d(t[part == 4], t[part == 1])]
    light = lighter(skin, np.isin(part, [1, 2, 3, 4]))
    parts = {"skin": light, "face": together(face(sex, head, skin), lips_closed(rim)), "hair": hair(sex, head, v, t[part != 4]), "clothes": clothes(sex, d, v, t[part != 4])}
    out = {f"{k}_{a}": m[a] for k, m in parts.items() for a in "vfnc"}
    np.savez(work / f"person_{sex}.npz", rim=rim, net_v=d["v"], net_f=d["f"], net_part=d["part"], bones=d["bones"], labels=d["labels"], eyes=np.array([[*m, r] for m, r in head.eyes.values()]), **out)
    print(sex, {k: len(m["f"]) for k, m in parts.items()}, "tall", round(float(np.ptp(v[:, 1])), 3), flush=True)


if __name__ == "__main__":
    for who in sys.argv[2:] or ["f", "m"]:
        person(who, Path(sys.argv[1]))
