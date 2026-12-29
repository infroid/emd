"""Draws a finished .glb the way the app's own shader does, without the app. For checking shapes and for the sheet.

    python -I look.py <body.glb> <out.png> [turn=0] [see=0..1] [only=heart,lungs] [focus=heart] [zoom=1] [at=0.55] [size=600x1200]
"""

import json
import struct
import sys

import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from PIL import Image

SHEET = np.array([0xF1, 0xF1, 0xF3]) / 255


def to_linear(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def to_screen(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def read(path: str) -> dict[str, dict[str, np.ndarray]]:
    data = open(path, "rb").read()
    n = struct.unpack("<I", data[12:16])[0]
    j, b = json.loads(data[20 : 20 + n]), memoryview(data)[28 + n :]

    def get(i):
        a = j["accessors"][i]
        k = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[a["type"]]
        x = np.frombuffer(b, {5126: "<f4", 5123: "<u2", 5125: "<u4"}[a["componentType"]], a["count"] * k, j["bufferViews"][a["bufferView"]]["byteOffset"])
        return x.reshape(-1, k) / (65535 if a.get("normalized") else 1)

    out: dict[str, dict[str, np.ndarray]] = {}
    for m in j["meshes"]:
        p = m["primitives"][0]
        out[m["name"]] = {"v": get(p["attributes"]["POSITION"]), "n": get(p["attributes"]["NORMAL"]), "c": get(p["attributes"]["COLOR_0"]), "f": get(p["indices"]).reshape(-1, 3).astype(int)}
    limbs, figure = out.pop("limbs"), out["figure"]
    many = len(figure["v"])
    out["figure"] = {k: np.concatenate([figure[k], limbs[k] + (many if k == "f" else 0)]) for k in figure}
    return out


def cast(parts, eye, ways):
    """The nearest front of each ray: distance, normal, colour, which part."""
    v = np.concatenate([p["v"] for p in parts])
    n = np.concatenate([p["n"] for p in parts])
    c = np.concatenate([p["c"] for p in parts])
    off = np.cumsum([0, *(len(p["v"]) for p in parts)])
    f = np.concatenate([p["f"] + o for p, o in zip(parts, off)])
    who = np.repeat(np.arange(len(parts)), [len(p["f"]) for p in parts])
    s = EmbreeScene()
    TriangleMesh(s, v[f].astype(np.float32))
    r = s.run(np.broadcast_to(eye, ways.shape).astype(np.float32).copy(), ways.astype(np.float32), output=True)
    hit = r["primID"] >= 0
    t = f[np.maximum(r["primID"], 0)]
    a, b = r["u"][:, None], r["v"][:, None]
    mix = lambda x: x[t[:, 0]] * (1 - a - b) + x[t[:, 1]] * a + x[t[:, 2]] * b
    m = mix(n)
    return hit, r["tfar"], m / np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9), mix(c), who[np.maximum(r["primID"], 0)]


KEY = np.array([-0.451, 0.621, 0.641])
BACK = np.array([0.838, -0.270, 0.473])


def light(c, n, w, skin=False):
    """The same few sums as in clay.fmat and skin.fmat."""
    lit = (np.clip((n @ KEY) * 0.5 + 0.5, 0, 1) ** 1.5)[:, None]
    back = (np.clip(n @ BACK, 0, 1) ** 2)[:, None]
    edge = ((1 - np.clip(-(n * w).sum(1), 0, 1)) ** 3)[:, None]
    if skin:
        return c * (np.array([0.44, 0.43, 0.52]) * (1 - lit) + 1.16 * lit + np.array([0.05, 0.045, 0.08]) * back) + 0.03 * edge
    half = KEY - w
    half = half / np.linalg.norm(half, axis=1, keepdims=True)
    shine = np.clip((n * half).sum(1), 0, 1)[:, None]
    glow = (lit * (1 - lit) * 4) ** 2
    sums = np.array([0.30, 0.26, 0.34]) * (1 - lit) + np.array([1.16, 1.12, 1.10]) * lit
    sums = sums + np.array([0.16, 0.13, 0.22]) * back + np.array([0.13, 0.045, 0.04]) * glow
    return c * sums + 0.05 * shine**8 + 0.17 * shine**48 + np.array([0.085, 0.08, 0.09]) * edge


def draw(parts, turn=0.0, see=0.0, only=None, focus=None, zoom=1.0, at=0.53, size=(600, 1200), quality=2):
    w, h = size[0] * quality, size[1] * quality
    tall = np.ptp(parts["figure"]["v"][:, 1])
    a = np.radians(turn)
    m = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    mid = parts["figure"]["v"]
    mid = mid[(np.abs(mid[:, 0]) < 0.12) & (mid[:, 1] > 0.6 * tall) & (mid[:, 1] < 0.8 * tall)][:, 2]
    centre = np.array([0, tall * at, (mid.min() + mid.max()) / 2])
    turned = {k: {**p, "v": (p["v"] - centre) @ m.T, "n": p["n"] @ m.T} for k, p in parts.items()}
    eye = np.array([0, 0, 6.0])
    half = tall * 0.55 / zoom
    y, x = np.meshgrid(np.linspace(half, -half, h), np.linspace(-half, half, w) * w / h, indexing="ij")
    ways = np.stack([x.ravel(), y.ravel(), np.full(w * h, -6.0)], 1)
    ways /= np.linalg.norm(ways, axis=1, keepdims=True)
    img = np.repeat(to_linear(SHEET)[None], w * h, 0)
    names = [k for k in parts if k != "figure" and (not only or k in only)]
    if names and see > 0 or only:
        hit, _, n, c, who = cast([turned[k] for k in names], eye, ways)
        col = c[:, :3] * c[:, 3:]
        if focus:
            quiet = who != names.index(focus)
            grey = to_linear(np.array([0xDD, 0xD8, 0xE8]) / 255) * (0.35 + 0.65 * np.clip(c[:, :3].max(1, keepdims=True) * 2.2, 0, 1))
            col = np.where(quiet[:, None], col * 0.15 + grey * 0.85 * c[:, 3:], col)
        img[hit] = light(col, n, ways)[hit]
    if not only or "figure" in only:
        hit, _, n, c, _ = cast([turned["figure"]], eye, ways)
        face = np.clip(-(n * ways).sum(1), 0, 1)
        glass = 0.05 + 0.95 * (1 - face) ** 2.2
        alpha = 1 - see * c[:, 3] * (1 - glass)
        img = np.where(hit[:, None], img * (1 - alpha[:, None]) + light(c[:, :3], n, ways, True) * alpha[:, None], img)
    img = to_screen(img).reshape(h, w, 3)
    img = img.reshape(size[1], quality, size[0], quality, 3).mean((1, 3))
    return (img * 255 + 0.5).astype(np.uint8)


if __name__ == "__main__":
    o = dict(x.split("=") for x in sys.argv[3:])
    one = draw(
        read(sys.argv[1]), float(o.get("turn", 0)), float(o.get("see", 0)), o["only"].split(",") if "only" in o else None, o.get("focus"),
        float(o.get("zoom", 1)), float(o.get("at", 0.53)), tuple(int(k) for k in o.get("size", "600x1200").split("x")),
    )  # fmt: skip
    Image.fromarray(one).save(sys.argv[2])
