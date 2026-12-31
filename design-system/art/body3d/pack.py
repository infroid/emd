"""The files the app reads. Their reader is app/packages/emd_body3d/lib/src/body_net.dart.

'EMB3', then six whole numbers: points, triangles, bytes of the list, what the file holds, bytes of the way, bytes of the known corners. Then:
the list of parts (JSON), and one row after the other: the way over the net | known corners | places, x, y and z, in tenths of a millimetre |
ways out, an octahedron, 2 rows | and if the file holds them: colour, roots, and shade, 4 rows in 63 steps | place on the picture, 2 rows |
tissue: wet, grain, net, lobes, fibres, 5 rows in 51 steps | across the fibres, 2 rows in twentieths, and along them in halves of a millimetre.

The way goes from triangle to triangle over the edge they share, so a triangle costs two bits instead of three numbers. Of a point only the
difference from what its neighbours say is kept: nothing gets lost, and the files are half as large as with steps from point to point.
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


def the_way(f: np.ndarray, count: int):
    """From triangle to triangle over their edges. Gives the points in the order they are met, for each what lies round it (two points of the edge
    and the one across, or one, or none: -1), the steps, the known corners, and the triangles in the points' new numbers.

    The reader keeps the same books: which edges still wait for a neighbour. BORDER: none comes. NEW: with a new point. NEXT, BEFORE: with the
    point to which, or from which, an open edge leads. KNOWN: with another one, told by how far back it is. START: a piece begins."""
    border, new, next_, before, known, start = range(6)
    corners, at = f.tolist(), {}
    for i, (a, b, c) in enumerate(corners):
        for edge, x in (((a, b), c), ((b, c), a), ((c, a), b)):
            at.setdefault(edge, []).append((i, x))
    done, number = [False] * len(corners), [-1] * count
    order, near, way, far, faces, wait = [], [], bytearray(), [], [], []
    leads, comes = [[] for _ in range(count)], [[] for _ in range(count)]

    def add(a, b, c):
        faces.append((number[a], number[b], number[c]))
        for p, q, x in ((a, b, c), (b, c, a), (c, a, b)):
            if q in leads[p]:
                leads[p].remove(q)
                comes[q].remove(p)
            elif p not in leads[q]:
                leads[q].append(p)
                comes[p].append(q)
                wait.append((q, p, x))

    def meet(x, a, b, c):
        near.append((a, b, c))
        number[x] = len(order)
        order.append(x)

    for i, face in enumerate(corners):
        if done[i]:
            continue
        done[i] = True
        way.append(start)
        for x in face:
            far.append(0 if number[x] < 0 else len(order) - number[x])
            if number[x] < 0:
                meet(x, len(order) - 1, -1, -1)
        add(*face)
        while wait:
            u, v, across = wait.pop()
            if v not in leads[u]:
                continue
            j, x = next((t for t in at.get((u, v), ()) if not done[t[0]]), (-1, -1))
            if j < 0:
                way.append(border)
                leads[u].remove(v)
                comes[v].remove(u)
                continue
            done[j] = True
            if number[x] < 0:
                way.append(new)
                meet(x, number[u], number[v], number[across])
            elif leads[v] and leads[v][-1] == x:
                way.append(next_)
            elif comes[u] and comes[u][-1] == x:
                way.append(before)
            else:
                way.append(known)
                far.append(len(order) - number[x])
            add(u, v, x)
    if len(order) != count:
        raise ValueError(f"{count - len(order)} points belong to no triangle")
    return np.array(order), np.array(near), bytes(way), np.array(far), np.array(faces)


def octahedron(n: np.ndarray) -> np.ndarray:
    m = n / np.maximum(np.abs(n).sum(1, keepdims=True), 1e-9)
    o, low = m[:, :2].copy(), m[:, 2] < 0
    o[low] = (1 - np.abs(m[low][:, 1::-1])) * np.where(m[low][:, :2] >= 0, 1, -1)
    return np.floor(o * 127 + 0.5).astype(np.int64)


def whole(x, steps: int) -> np.ndarray:
    return np.clip(np.round(x * steps), 0, steps).astype(np.int64)


def packed(v, f, n, parts, colour=None, shade=None, uv=None, tissue=None, fibres=None) -> bytes:
    """Colours in linear light 0 to 1, places in metres, fibres in metres. The points of a part have to follow each other, and so its triangles."""
    order, near, way, far, faces = the_way(f, len(v))
    one, edge = near[:, 1] < 0, near[:, 1] >= 0
    one[0] = False
    a, b, c = near[edge].T
    rows, holds = [way, small(far)], 0

    def add(x, flat):
        """Flat: like the two of the edge. Else as if the next triangle went on like the last."""
        x, guess = x[order], np.zeros((len(v), x.shape[1]), np.int64)
        guess[one] = x[near[one, 0]]
        guess[edge] = (x[a] + x[b]) >> 1 if flat else x[a] + x[b] - x[c]
        rows.extend(small(row) for row in (x - guess).T)

    places = np.round(v / STEP).astype(np.int64)
    add(places, flat=False)
    p, bare = places[order].astype(float), np.zeros((len(v), 3))
    for k in range(3):
        np.add.at(bare, faces[:, k], np.cross(p[faces[:, 1]] - p[faces[:, 0]], p[faces[:, 2]] - p[faces[:, 0]]))
    rows.extend(small(row) for row in ((octahedron(n[order]) - octahedron(bare) + 127) % 255 - 127).T)
    if colour is not None:
        holds |= COLOUR
        add(np.c_[whole(np.sqrt(np.clip(colour, 0, 1)), 63), whole(np.ones(len(v)) if shade is None else shade, 63)], flat=True)
    if uv is not None:
        holds |= PICTURE
        add(whole(uv, 65535), flat=False)
    if tissue is not None:
        holds |= TISSUE
        add(whole(tissue, 51), flat=True)
    if fibres is not None:
        holds |= FIBRES
        add(np.round(fibres * 1000 * [1, 1, 0.1] / 0.05).astype(np.int64), flat=False)
    text = json.dumps(parts, separators=(",", ":"), ensure_ascii=False).encode()
    return b"EMB3" + np.array([len(v), len(f), len(text), holds, len(way), len(rows[1])], "<u4").tobytes() + text + b"".join(rows)
