"""The line where one detail of a part ends and the next begins.

details.py gives each triangle to one detail. Where two of them share one skin, such as the chambers of the heart, their line would run in steps
along the triangles, and that is seen as soon as one of them is lit. So crumbs go to what lies round them, and the triangles on the line are cut.
"""

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components


def welded(v: np.ndarray, f: np.ndarray) -> np.ndarray:
    """The triangles by places: two points in the same place count as one."""
    return np.unique(np.round(v, 6), axis=0, return_inverse=True)[1].ravel()[f]


def area(v: np.ndarray, f: np.ndarray) -> np.ndarray:
    return np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1) / 2


def beside(g: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Pairs of triangles that share an edge, and the two places of that edge."""
    edge = np.sort(np.concatenate([g[:, [0, 1]], g[:, [1, 2]], g[:, [2, 0]]]), 1)
    of = np.tile(np.arange(len(g)), 3)
    o = np.lexsort(edge.T)
    edge, of = edge[o], of[o]
    same = (edge[1:] == edge[:-1]).all(1)
    return of[:-1][same], of[1:][same], edge[1:][same]


def lumps(a: np.ndarray, b: np.ndarray, many: int) -> np.ndarray:
    return connected_components(coo_matrix((np.ones(len(a)), (a, b)), shape=(many, many)), directed=False)[1]


def without_crumbs(v: np.ndarray, f: np.ndarray, who: np.ndarray, share: float = 0.06, most: float = 2e-4, keep: dict | None = None) -> np.ndarray:
    """An island of a detail that is small beside its largest one goes to the detail round it. What stands alone stays what it is. `keep`: from
    which size on the islands of a detail stay, in square metres, for vessels that come and go on a wall."""
    g, room, who = welded(v, f), area(v, f), who.copy()
    a, b, edge = beside(g)
    at = np.empty((g.max() + 1, 3))
    at[g.ravel()] = v[f.ravel()]
    long = np.linalg.norm(at[edge[:, 0]] - at[edge[:, 1]], axis=1)
    for _ in range(4):
        same = who[a] == who[b]
        of = lumps(a[same], b[same], len(f))
        size, name = np.bincount(of, room), np.zeros(of.max() + 1, int)
        name[of] = who
        largest = np.zeros(who.max() + 2)
        np.maximum.at(largest, name + 1, size)
        limit = np.array([(keep or {}).get(k, min(share * largest[k + 1], most)) for k in range(-1, who.max() + 1)])
        small = size < limit[name + 1]
        x, y, l = np.r_[of[a[~same]], of[b[~same]]], np.r_[who[b[~same]], who[a[~same]]], np.r_[long[~same], long[~same]]
        mine = small[x] & (y >= 0)
        if not mine.any():
            break
        votes = coo_matrix((l[mine], (x[mine], y[mine])), shape=(len(size), who.max() + 1)).tocsr()
        touched = np.asarray(votes.sum(1)).ravel() > 0
        to = np.where(touched, np.asarray(votes.argmax(1)).ravel(), name)
        who = to[of]
    return who


def cut(v: np.ndarray, f: np.ndarray, who: np.ndarray, rows: dict, times: int = 3) -> tuple[np.ndarray, np.ndarray, np.ndarray, dict]:
    """Cuts the triangles along the lines between details. `rows` holds what else each point carries. At each place every detail has a share, which
    is evened out between neighbours; the line runs where two shares are equal. Loose pieces are not touched."""
    g, room, many = welded(v, f), area(v, f), who.max() + 2
    a, b, _ = beside(g)
    if not (who[a] != who[b]).any():
        return v, f, who, rows
    n = g.max() + 1
    share = coo_matrix((np.repeat(room, 3), (g.ravel(), np.repeat(who + 1, 3))), shape=(n, many)).toarray()
    share /= np.maximum(share.sum(1, keepdims=True), 1e-15)
    i, j = np.r_[g[:, 0], g[:, 1], g[:, 2]], np.r_[g[:, 1], g[:, 2], g[:, 0]]
    link = coo_matrix((np.ones(2 * len(i)), (np.r_[i, j], np.r_[j, i])), shape=(n, n)).tocsr()
    link.data[:] = 1
    every = np.maximum(np.asarray(link.sum(1)), 1)
    for _ in range(times):
        share = (share + link @ share / every) / 2
    place = np.bincount(g.ravel(), np.repeat(room, 3), n)
    had, weight = np.bincount(who + 1, room, many) * 3, np.ones(many)
    for _ in range(12):  # evened out, a thin detail would lose against a wide one: each keeps the room that it had
        has = np.bincount((share * weight).argmax(1), place, many)
        weight *= np.where(had > 0, (had + 1e-3 * had.max()) / (has + 1e-3 * had.max()), 1) ** 0.3
    share *= weight
    of = share.argmax(1)

    corner = of[g]
    mixed = (corner != corner[:, :1]).any(1)
    if not mixed.any():
        return v, f, corner[:, 0] - 1, rows
    new, out, names = [], [f[~mixed]], [corner[~mixed, 0]]
    made, take = {}, []  # the new points: which points of the old net they lie between, and how far

    def point(*mix) -> int:
        key = tuple(sorted(x for x, _ in mix))
        if key not in made:
            made[key] = len(v) + len(take)
            take.append(mix)
        return made[key]

    def between(p: int, q: int, gp: int, gq: int) -> int:
        if gp > gq:
            p, q, gp, gq = q, p, gq, gp
        x, y = of[gp], of[gq]
        one, two = share[gp, x] - share[gp, y], share[gq, y] - share[gq, x]
        t = float(np.clip(one / max(one + two, 1e-12), 0.1, 0.9))
        return point((p, 1 - t), (q, t))

    for t in np.where(mixed)[0]:
        p, q, k = f[t].tolist(), g[t].tolist(), corner[t].tolist()
        if len(set(k)) == 3:
            m = [between(p[x], p[(x + 1) % 3], q[x], q[(x + 1) % 3]) for x in range(3)]
            mid = point(*((x, 1 / 3) for x in p))
            for x in range(3):
                new += [((p[x], m[x], mid), k[x]), ((p[x], mid, m[x - 1]), k[x])]
            continue
        x = next(x for x in range(3) if k[x] != k[x - 1] and k[x] != k[x - 2])  # the corner that stands alone
        y, z = (x + 1) % 3, (x + 2) % 3
        r, s = between(p[x], p[y], q[x], q[y]), between(p[x], p[z], q[x], q[z])
        new += [((p[x], r, s), k[x]), ((r, p[y], p[z]), k[y]), ((r, p[z], s), k[y])]
    out.append(np.array([x for x, _ in new], int).reshape(-1, 3)), names.append(np.array([k for _, k in new], int))
    old = np.array([[x for x, _ in m] + [m[0][0]] * (3 - len(m)) for m in take])
    parts = np.array([[w for _, w in m] + [0.0] * (3 - len(m)) for m in take])

    def more(x: np.ndarray) -> np.ndarray:
        return np.concatenate([x, np.einsum("ij,ij...->i...", parts, x[old])]).astype(x.dtype)

    return more(v), np.concatenate(out), np.concatenate(names) - 1, {k: more(x) for k, x in rows.items()}
