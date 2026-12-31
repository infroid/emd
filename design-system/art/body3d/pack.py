"""The files the app reads. Their reader is app/packages/emd_body3d/lib/src/body_net.dart.

'EMB2', then six whole numbers: points, triangles, bytes of the list, bytes of the places, what the file holds, bytes of the corners. Then:
the list of parts (JSON) | places: tenths of a millimetre, each as the step from the last | ways out: octahedron, 2 bytes, and if the file
holds them: colour: roots, 3 bytes, and shade, 1 byte | place on the picture: 2 x 2 bytes | tissue: wet, grain, net, lobes, fibres, 5 bytes |
across the fibres (2 x) in twentieths and along them in halves of a millimetre, as steps | corners: how far below the highest point so far.
"""

import json

import numpy as np

STEP = 0.0001
PICTURE, COLOUR, TISSUE, FIBRES = 1, 2, 4, 8


def small(x: np.ndarray) -> bytes:
    """Whole numbers, small ones short: seven bits a byte, the sign in the lowest bit."""
    u = np.where(x < 0, -2 * x - 1, 2 * x).astype(np.uint64)
    out, keep = np.zeros((len(u), 5), np.uint8), np.zeros((len(u), 5), bool)
    for i in range(5):
        now, rest = u >> np.uint64(7 * i), u >> np.uint64(7 * (i + 1))
        out[:, i] = (now & np.uint64(127)).astype(np.uint8) | np.where(rest > 0, 128, 0).astype(np.uint8)
        keep[:, i] = (now > 0) | (i == 0)
    return out[keep].tobytes()


def steps(x: np.ndarray, unit: float) -> bytes:
    return small(np.diff(np.round(x / unit).astype(np.int64), axis=0, prepend=np.zeros((1, x.shape[1]), int)).ravel())


def stand(turn: float = 0.0, tilt: float = 0.0) -> np.ndarray:
    """How a part stands on its own page: turned so that his left comes to the front, then its top tipped to the front. Degrees."""
    a, t = np.radians((turn, tilt))
    return np.array([[1, 0, 0], [0, np.cos(t), -np.sin(t)], [0, np.sin(t), np.cos(t)]]) @ np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])


def in_order(v, f):
    """Neighbours follow each other: the phone draws that faster, and it packs smaller. Gives the order of the points and the new triangles."""
    q = v[f].mean(1)
    q = ((q - q.min(0)) / max(np.ptp(q, axis=0).max(), 1e-9) * 1023).astype(np.int64)
    key = np.zeros(len(q), np.int64)
    for b in range(10):
        for a in range(3):
            key |= ((q[:, a] >> b) & 1) << (3 * b + a)
    f = f[np.argsort(key, kind="stable")]
    used, first = np.unique(f.ravel(), return_index=True)
    order = used[np.argsort(first)]
    new = np.empty(len(v), int)
    new[order] = np.arange(len(order))
    return order, new[f]


def packed(v, f, n, parts, colour=None, shade=None, uv=None, tissue=None, fibres=None) -> bytes:
    """Colours in linear light 0 to 1, places in metres, fibres in metres."""
    m = n / np.maximum(np.abs(n).sum(1, keepdims=True), 1e-9)
    o, low = m[:, :2].copy(), m[:, 2] < 0
    o[low] = (1 - np.abs(m[low][:, 1::-1])) * np.where(m[low][:, :2] >= 0, 1, -1)
    places, ways, more, holds = steps(v, STEP), np.clip(np.round(o * 127), -127, 127).astype(np.int8).tobytes(), b"", 0
    if colour is not None:
        holds |= COLOUR
        a = np.ones(len(v)) if shade is None else shade
        more += np.c_[np.clip(np.round(np.sqrt(np.clip(colour, 0, 1)) * 63), 0, 63) * 4, np.clip(np.round(a * 63), 0, 63) * 4].astype(np.uint8).tobytes()
    if uv is not None:
        holds |= PICTURE
        more += np.clip(np.round(uv * 65535), 0, 65535).astype("<u2").tobytes()
    if tissue is not None:
        holds |= TISSUE
        more += (np.clip(np.round(tissue * 51), 0, 51) * 5).astype(np.uint8).tobytes()
    if fibres is not None:
        holds |= FIBRES
        more += steps(fibres * 1000 * [1, 1, 0.1], 0.05)
    flat = f.ravel()
    corners = small(np.maximum.accumulate(np.r_[-1, flat[:-1]]) + 1 - flat)
    text = json.dumps(parts, separators=(",", ":"), ensure_ascii=False).encode()
    head = b"EMB2" + np.array([len(v), len(f), len(text), len(places), holds, len(corners)], "<u4").tobytes()
    return head + text + places + ways + more + corners
