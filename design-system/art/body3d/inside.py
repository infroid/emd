"""Organs opened, so that one sees their rooms: heart, kidney, tooth, voice box and lung.

What was measured inside stays as measured. What we add after the textbook says so in its docstring.
"""

import clay3d as clay
import numpy as np
from clay3d import ramp
from organs import Made, Man, merged, simple
from scipy.ndimage import distance_transform_edt, gaussian_filter
from scipy.spatial import cKDTree
from shapes import blob, cord, lumps, melt, net, rod, spline, tint, turned
from things import noise

HEART = {  # its rooms, and what stands in them: measured words, colour
    "left ventricle": "^cavity of left ventricle", "right ventricle": "^cavity of right ventricle", "left atrium": "^cavity of left atrium", "right atrium": "^cavity of right atrium",
}  # fmt: skip


def block_of(v: np.ndarray, step: float, room: float) -> tuple:
    low = v.min(0) - room
    return low, tuple(np.ceil((v.max(0) + room - low) / step).astype(int) + 1)


def points_of(space: tuple, step: float) -> np.ndarray:
    return np.stack(np.meshgrid(*(np.arange(n) * step + space[0][k] for k, n in enumerate(space[1])), indexing="ij"), -1)


def faced(x: clay.Form, many: int, at: float, out: np.ndarray, zone, high: float = 0.0010) -> tuple[np.ndarray, np.ndarray]:
    """The skin of a cut body, with fewer triangles, but no line of its cut face lost: `zone(points)` numbers what lies in the face.
    While triangles are taken away, each zone stands higher than the one before it. Afterwards the face is flat again."""
    v, f = clay.skin(x, 10**9)
    on = v @ out > at - x.step * 1.2
    v[on] += np.outer(zone(v[on]) * high, out)
    v, f = clay.fewer(v, f, many)
    over = np.maximum(v @ out - at, 0)
    return v - np.outer(over, out), f


def heart_inside(b: Man) -> dict:
    """The measured heart, opened through the middle of the two valves between its rooms. The threads that hold these valves and one of the
    small muscles that pull them are ours."""
    step = 0.0010
    wall = {k: b.get(f"^wall of {k}") for k in ("ventricle", "left atrium", "right atrium")}
    space = block_of(np.concatenate([w[0] for w in wall.values()]), step, 0.012)
    p = points_of(space, step)
    solid = {k: clay.form(*w, step, 0.0, 0.9, space, 0.004).phi for k, w in wall.items()}
    rooms = {k: clay.form(*b.get(w), step, 0.0, 0.9, space, 0.003).phi for k, w in HEART.items()}
    doors = {"mitral": ("left atrium", "left ventricle"), "tricuspid": ("right atrium", "right ventricle")}
    leaves = {k: b.get(f"leaflet of {k}") for k in doors}
    m, t = (leaves[k][0].mean(0) for k in ("mitral", "tricuspid"))
    air = np.minimum.reduce(list(rooms.values()))
    for k, (above, below) in doors.items():  # between two rooms stands only their valve
        way = np.maximum(rooms[above], rooms[below])
        ring = leaves[k][0][np.argsort(cKDTree(b.get(HEART[above])[0]).query(leaves[k][0])[0])[: len(leaves[k][0]) // 5]]
        print("   ", k, "gap mm", np.round(1000 * way[np.linalg.norm(p - ring.mean(0), axis=-1) < 0.004].min(), 1), "ring", np.round(1000 * np.ptp(ring, axis=0)))
        air = melt(air, np.maximum(way - 0.0065, np.linalg.norm(p - ring.mean(0), axis=-1) - 0.0125), 0.003)
    flesh = np.minimum.reduce(list(solid.values()))
    for r in rooms.values():  # a room has a wall everywhere, also where the measured one is thinner than the grid
        flesh = np.minimum(flesh, r - 0.0016)
    flesh = np.maximum(flesh, -air)
    across = (m - t) / np.linalg.norm(m - t)
    level = np.cross(across, [0, 1.0, 0])
    level *= np.sign(level[2]) / np.linalg.norm(level)
    up = np.cross(level, across)
    up *= np.sign(up[1])
    n = level * np.cos(0.87) + up * np.sin(0.87)
    face = (p - (m + t) / 2) @ n

    deep = b.get(HEART["left ventricle"])[0]
    long = deep[np.linalg.norm(deep - m, axis=1).argmax()] - m
    ours = [m + long * k - n * d - across * 0.007 for k, d in ((0.40, 0.009), (0.52, 0.015), (0.74, 0.026))]  # the second muscle of the left room was not measured
    knob = np.maximum(np.minimum(np.minimum(rod(p.reshape(-1, 3), ours[0], ours[1], 0.0030, 0.0050), rod(p.reshape(-1, 3), ours[1], ours[2], 0.0050, 0.0075)).reshape(p.shape[:3]), clay.form(*b.get("papillary muscle of"), step, 0.0, 0.7, space, 0.0).phi), np.minimum.reduce([solid["ventricle"], rooms["left ventricle"], rooms["right ventricle"]]))  # they stand out of the cut a little
    x = clay.Form(np.minimum(np.maximum(melt(flesh, knob, 0.0015), face), np.maximum(knob, face - 0.005)), space[0], step)
    v, f = clay.skin(x, 34000)
    look = lambda phi: clay.Form(phi, space[0], step).at(v)  # noqa: E731
    c = tint("atrium") + (tint("ventricle") - tint("atrium")) * ramp(-0.0015, 0.0015, look(np.minimum(solid["left atrium"], solid["right atrium"])) - look(solid["ventricle"]))[:, None]
    near = ramp(0.0020, 0.0004, look(knob))[:, None]
    parts, knobs = [net(v, f, c * (1 - near) + tint("cervix") * near, x.normal(v))], {}
    for k, side in (("mitral", "left"), ("tricuspid", "right")):
        fine = 0.0005
        small = block_of(leaves[k][0], fine, 0.003)
        y = clay.form(*leaves[k], fine, 0.0002, 0.7, small, 0.0)
        y.phi = np.maximum(y.phi, (points_of(small, fine) - (m + t) / 2) @ n - 0.0022)
        v, f = clay.skin(y, 3600)
        parts.append(net(v, f, tint("valve"), y.normal(v)))
        knobs[k] = (leaves[k][0], np.concatenate([b.get(f"papillary muscle of {side}")[0], *([ours[0] + np.random.default_rng(5).normal(size=(60, 3)) * 0.0012] if side == "left" else [])]), b.get(HEART[doors[k][0]])[0])
    r = np.random.default_rng(4)
    for leaf_, knob, above in knobs.values():
        far = cKDTree(above).query(leaf_)[0]
        rim = leaf_[(far > np.percentile(far, 72)) & (((leaf_ - (m + t) / 2) @ n) < 0.0015)]
        tips = knob[(cKDTree(leaf_).query(knob)[0] < 0.016) & (((knob - (m + t) / 2) @ n) < 0.004)]
        for q in rim[r.choice(len(rim), min(22, len(rim)), replace=False)] if len(tips) else []:
            z = tips[np.linalg.norm(tips - q, axis=1).argsort()[r.integers(0, 6)]]
            parts.append(cord([q, (q + z) / 2 + r.normal(size=3) * 0.0004, z], 0.00032, 0.00050, "tendon", 6))
    turn, tilt = np.degrees(np.arctan2(n[0], n[2])), np.degrees(np.arcsin(n[1]))
    pale = net(parts[0].v, parts[0].f, tint("resting"), parts[0].n)
    where = f"turn={turn:.0f} tilt={tilt:.0f}"
    return {
        "heart_inside": ("Inside of the heart", "Chambers and valves of the heart", "organs", merged(*parts), f"hidden 1200 {where}"),
        "heart_wires": ("Wiring of the heartbeat", "Cardiac conduction system", "organs", merged(pale, *wires(b, m, t, n)), f"ours hidden 700 {where}"),
    }


def wires(b: Man, m: np.ndarray, t: np.ndarray, n: np.ndarray) -> list[Made]:
    """The starter knot at the mouth of the upper vein, the relay knot above the wall between the main rooms, and what runs from there along both sides
    of that wall to the tip and up the outer walls. It lies on the measured rooms."""
    left, right, hall = (b.get(HEART[k])[0] for k in ("left ventricle", "right ventricle", "right atrium"))
    trees = {k: cKDTree(q) for k, q in (("l", left), ("r", right), ("h", hall))}
    rooms = {"l": left, "r": right, "h": hall}

    def lie(k: str, q: np.ndarray, many: int = 26) -> np.ndarray:
        """A line laid on the wall of a room."""
        q = np.atleast_2d(q)
        if len(q) > 1:
            q = spline(q, np.linspace(0, 1, many))
        q = rooms[k][trees[k].query(q, k=6)[1]].mean(1)
        q = q + (rooms[k].mean(0) - q) * (0.0010 / np.linalg.norm(rooms[k].mean(0) - q, axis=1))[:, None]
        if len(q) > 1:
            q = gaussian_filter(q, (1.6, 0), mode="nearest")
            q = q[np.r_[True, np.linalg.norm(np.diff(q, axis=0), axis=1) > 1e-4]]
        return q

    vein = b.get("^superior vena cava")[0]
    mouth = vein[vein[:, 1] < vein[:, 1].min() + 0.004].mean(0)
    back = -n  # into the half that stays
    high = hall[((hall - (m + t) / 2) @ n < -0.0060) & (hall[:, 0] < mouth[0] + 0.004)]
    start = lie("h", high[np.linalg.norm(high - mouth, axis=1).argmin()])[0]
    tip = left[np.linalg.norm(left - m, axis=1).argmax()]
    crest = (m + t) / 2 - back * 0.0004  # just out of the cut, so that one sees it run in the wall
    off = (hall - crest) @ n
    relay = hall[(off < -0.0005) & (off > -0.0045)]  # in the floor of the right upper room beside the wall to the left one, where the cut goes through
    relay = relay[np.linalg.norm(relay - crest, axis=1).argmin()]
    relay = relay - n * ((relay - crest) @ n - 0.0008)
    down = lie("h", start * 0.85 + relay * 0.15)[0] - start
    down /= np.linalg.norm(down)
    low = crest + (tip - crest - n * ((tip - crest) @ n)) * 0.35 - relay
    low /= np.linalg.norm(low)
    shared = relay + low * 0.018  # as long as the bundle of a grown heart (StatPearls NBK531498)
    out = [lumps([(start - down * 0.002, start + down * 0.008, 0.0024, 0.0012, "nerve")], 0.001, 0.0004, 1200), lumps([(relay, relay + low * 0.0035, 0.0025, 0.0017, "nerve")], 0.001, 0.0004, 1000)]
    for bow in (-0.012, 0.0, 0.012):  # through the wall of the right upper room to the relay
        a = np.linspace(0, 1, 9)[:, None]
        q = start * (1 - a) + relay * a + np.sin(np.pi * a) * (np.cross(relay - start, n) / np.linalg.norm(relay - start) * bow + back * 0.012)
        out.append(cord([start, *lie("h", q)[1:-1], relay], 0.0008, 0.0008, "nerve", 7, 26))
    out.append(cord([relay, relay + low * 0.009, shared], 0.0016, 0.0014, "nerve", 9))
    wall = np.cross(tip - crest, n)
    wall *= np.sign(wall @ (m - t)) / np.linalg.norm(wall)  # from the right room to the left one
    for k, s, spread in (("l", 1, (0.004, 0.012, 0.020)), ("r", -1, (0.005, 0.014))):
        a = np.linspace(0.14, 0.90, 9)[:, None]
        for deep in spread:
            q = crest + (tip - crest) * a + wall * s * 0.004 + back * deep * np.minimum(a * 3, 1)
            path = lie(k, q)
            out.append(cord([shared, *path], 0.0012, 0.0006, "nerve", 7, 40))
            for i in np.linspace(len(path) * 0.35, len(path) - 1, 4).astype(int):  # and up the outer wall, ever finer
                for f_ in (0.5, 1.0):
                    far = path[i] + wall * s * 0.034 * f_ + back * (0.004 + 0.010 * f_) - (tip - crest) * 0.10 * f_
                    c = np.linspace(0, 1, 6)[:, None]
                    up = lie(k, path[i] * (1 - c) + far * c + back * 0.008 * np.sin(np.pi * c))
                    if len(up) > 2:
                        out.append(cord(up, 0.00050, 0.00022, "nerve", 5, 18))
    return out


# ---- kidney ----


def kidney_inside(b: Man) -> dict:
    """His left kidney of the Human Reference Atlas, opened lengthwise. Bark, columns and pyramids are measured, the cups that catch the urine are ours."""
    v = b.atlas("m", "VH_M_kidney_capsule_L")[0]
    mid = v.mean(0)
    long, side = frame(v)
    side *= np.sign(side @ (mid - b.atlas("m", "VH_M_renal_pelvis_L")[0].mean(0)))  # away from the middle of the body
    turn = np.stack([side, long, np.cross(side, long)])
    get = lambda word: (lambda m: ((m[0] - mid) @ turn.T, m[1]))(b.atlas("m", word))  # noqa: E731
    step = 0.0006
    space = block_of(get("VH_M_kidney_capsule_L")[0], step, 0.003)
    p = points_of(space, step)
    bark, columns, cones = (clay.form(*get(f"VH_M_{w}"), step, 0.0003, 0.7, space, 0.0).phi for w in ("outer_cortex_of_kidney_L", "renal_column_L", "renal_pyramid_L_"))
    at, wide = int(round((CUT - space[0][2]) / step)), int(0.0040 / step)
    whole = clay.Form(np.minimum(np.minimum(bark, columns), cones), space[0], step)
    whole = clay.filled(whole, 0.0012)
    half = clay.Form(np.maximum(whole.phi, p[..., 2] - CUT), space[0], step)
    cones = np.where(p[..., 2] > CUT - 0.004, np.minimum(cones, cones[:, :, at - wide : at + wide].min(2)[:, :, None]), cones)  # a cone that lies close to the cut shows in it


    def ways_to(q: np.ndarray) -> np.ndarray:
        flat = np.stack([q[:, 0], q[:, 1], np.minimum(q[:, 2], CUT - step)], 1)
        return np.stack([clay.Form(x, space[0], step).at(flat) - more for x, more in ((bark, 0.0), (columns, 0.0), (cones, 0.0006))], 1)

    q, f = faced(half, 32000, CUT, np.array([0, 0, 1.0]), lambda q: ways_to(q).argmin(1))
    zone = ways_to(q)
    w = np.exp(-(zone - zone.min(1, keepdims=True)) / 0.00012)
    q[:, 2] += 0.0006 * ramp(0.0005, -0.0003, zone[:, 2]) * (q[:, 2] > CUT - step)
    m = net(q, f, (w / w.sum(1, keepdims=True)) @ np.array([tint("kidney"), tint("stomach"), tint("spleen")]))
    tips = []
    for k in "abcdefghi":
        cone, tip = get(f"VH_M_renal_pyramid_L_{k}")[0].mean(0), get(f"VH_M_renal_papilla_L_{k}")[0].mean(0)
        tips.append((tip, (tip - cone) / np.linalg.norm(tip - cone)))
    tips = [x for x in sorted(tips, key=lambda x: -x[0][1]) if x[0][2] < CUT + 0.007]
    pool, rods = np.array([-0.0175, -0.0060, CUT - 0.0030]), []
    for some in np.array_split(np.arange(len(tips)), 3):
        meet = np.mean([tips[i][0] + tips[i][1] * 0.008 for i in some], 0) * 0.55 + pool * 0.45
        meet[2] = CUT - 0.0015
        rods.append((meet, pool, 0.0026, 0.0048, "ureter"))
        for i in some:
            tip, way = tips[i]
            tip = tip * [1, 1, 0] + [0, 0, np.clip(tip[2], CUT - 0.0025, CUT - 0.0005)]
            rods += [(tip + way * 0.0005, tip + way * 0.0030, 0.0044, 0.0026, "ureter"), (tip + way * 0.0030, meet, 0.0019, 0.0024, "ureter")]
    down = [pool, [-0.0290, -0.0150, CUT - 0.003], [-0.0335, -0.0300, CUT - 0.003], [-0.0345, -0.0620, CUT - 0.003]]
    rods += [(a, z, ra, rz, "ureter") for a, z, ra, rz in zip(down[:-1], down[1:], (0.0058, 0.0040, 0.0026), (0.0040, 0.0026, 0.0025))]
    out = [m, lumps(rods, 0.0022, 0.0005, 8000)]
    for colour, y, z, thick in (("artery", 0.0075, -0.0045, 0.0026), ("vein", 0.0010, 0.0010, 0.0036)):
        gate = np.array([-0.0220, y, CUT + z])
        out.append(cord([[-0.0440, y - 0.002, CUT + z], [-0.0330, y - 0.0005, CUT + z], gate], thick, thick * 0.9, colour, 14))
        rims = [(a[0] + c[0]) / 2 - (a[1] + c[1]) * 0.007 for a, c in zip(tips[:-1], tips[1:])]
        for some in np.array_split(np.array(rims), 2):  # upper and lower arm, then up in the columns, between two cones
            arm = gate * 0.45 + np.r_[some.mean(0)[:2], CUT + z] * 0.55
            out.append(cord([gate - [0.002, 0, 0], gate * 0.5 + arm * 0.5 + [0, 0, 0.0004], arm], thick * 0.75, thick * 0.55, colour, 10))
            for rim in some:
                rim[2] = min(rim[2], CUT - 0.0005)
                out.append(cord([arm, arm * 0.45 + rim * 0.55 + [0.001, 0, 0.0004], rim], thick * 0.5, thick * 0.2, colour, 8))
    m = merged(*out)
    here = b.get("^left kidney$")[0]
    long, side = frame(here)
    side *= np.sign(side[0])
    size = np.ptp(here @ long) / np.ptp(get("VH_M_kidney_capsule_L")[0][:, 1])
    back = np.stack([side, long, np.cross(side, long)])
    m.v, m.n = m.v * size @ back + here.mean(0), m.n @ back
    return {"kidney_inside": ("Inside of the kidney", "Cortex, pyramids, calyces and pelvis of the kidney", "organs", m, "hidden 1200 turn=8 tilt=8")}


CUT = 0.0030  # metres before the middle of the kidney


def frame(v: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """The long way of a body, upwards, and its next one."""
    ways = np.linalg.eigh(np.cov((v - v.mean(0)).T))[1].T[::-1]
    return ways[0] * np.sign(ways[0][1]), ways[1].copy()


# ---- tooth ----


def tooth_inside(b: Man) -> dict:
    """The measured first large tooth of his left lower jaw, cut lengthwise through both roots. What fills it, its bed and its gum are ours."""
    v, f = b.get("^left lower first secondary molar tooth$")
    home = v.mean(0)
    lowest = v[v[:, 1] < np.percentile(v[:, 1], 12)]
    ends = [q[q[:, 1].argmin()] for q in (lowest[lowest[:, 2] < home[2]], lowest[lowest[:, 2] >= home[2]])]
    crown = v[v[:, 1] > v[:, 1].max() - 0.006].mean(0)
    up = crown - (ends[0] + ends[1]) / 2
    up /= np.linalg.norm(up)
    along = ends[1] - ends[0]
    along -= up * (along @ up)
    along /= np.linalg.norm(along)
    turn = np.stack([np.cross(up, along), up, along])  # to his left, up, to the front
    v = (v - crown) @ turn.T
    step = 0.00012
    low, high = v.min(0), v.max(0)
    space = (np.array([-0.0075, low[1] - 0.0055, -0.0118]), tuple(np.ceil(np.array([0.0145, high[1] - low[1] + 0.0065, 0.0236]) / step).astype(int)))
    tooth = clay.form(v, f, step, 0.0, 1.0, space, 0.0).phi
    p = points_of(space, step)
    y, neck = p[..., 1], high[1] - 0.0072 + 0.0012 * np.cos(p[..., 2] / 0.0050 * np.pi)
    glaze = np.interp(y - neck, [-0.0002, 0.0012, 0.0040, 0.0072], [0.0, 0.0010, 0.0020, 0.0023])
    canals, face = [], tooth[int(round(-space[0][0] / step))]
    for s in (-1, 1):  # down the middle of each root
        points = []
        for h in np.linspace(low[1] + 0.0008, neck.min() - 0.0010, 7):
            z = np.where(face[int(round((h - space[0][1]) / step))] < 0)[0] * step + space[0][2]
            z = z[z * s > 0]
            points.append([0, h, z.mean() if len(z) else s * 0.0025])
        canals.append(np.array(points) * [1, 1, 0.92])
    q, floor = p.reshape(-1, 3), neck.min() - 0.0002
    pulp = rod(q, [0, floor, canals[0][-1][2] * 0.8], [0, floor, canals[1][-1][2] * 0.8], 0.0011, 0.0011)
    for s, way in zip((-1, 1), canals):
        for a, z, ra, rz in zip(way[:-1], way[1:], np.linspace(0.00022, 0.00055, 6), np.linspace(0.00028, 0.00075, 6)):
            pulp = melt(pulp, rod(q, a, z, ra, rz), 0.0004)
        pulp = melt(pulp, rod(q, [0, floor, way[-1][2] * 0.85], [0, floor + 0.0026, s * 0.0026], 0.0010, 0.00035), 0.0010)
    pulp = pulp.reshape(tooth.shape)
    bed = np.maximum(np.abs(p[..., 2]) - 0.0108, np.abs(p[..., 0]) - 0.0064)
    ridge = neck.min() - 0.0016 - 0.0012 * np.cos(p[..., 2] / 0.0108 * np.pi)
    foot = low[1] - 0.0045 - y
    bone = np.maximum(np.maximum(bed + 0.0009, y - ridge), foot)
    gum = np.maximum(np.maximum(bed, y - ridge - 0.0026 - 0.0012 * ramp(0.0042, 0.0004, tooth)), foot)
    grain = np.abs(noise(q, 0.0016, 3) * 0.6 + noise(q, 0.0009, 5) * 0.4).reshape(tooth.shape)
    sponge = ramp(0.05, 0.16, grain) * ramp(-0.0006, -0.0016, np.maximum(bone, 0.0012 - tooth))
    inside = distance_transform_edt(tooth < 0) * step
    maps = [np.stack([clay.Form(x, space[0], step).phi[int(round(-space[0][0] / step))]] * 2) for x in (tooth, bone, sponge, pulp, glaze - inside)]
    at = [clay.Form(m, np.array([-step, space[0][1], space[0][2]]), step) for m in maps]
    look = lambda q: [m.at(q * [0, 1, 1] - [step / 2, 0, 0]) for m in at]  # noqa: E731

    def zone(q: np.ndarray) -> np.ndarray:
        teeth, jaw, spongy, soft, enamel = look(q)
        bed_ = np.where(jaw > 0, 0, np.where(spongy > 0.5, 1, 2))
        return np.where(teeth > 0.0003, bed_, np.where(teeth > 0, 3, np.where(soft < 0, 6, np.where(enamel > 0, 5, 4))))

    half = clay.Form(np.maximum(np.minimum(tooth, np.minimum(gum, bone)), p[..., 0]), space[0], step)
    names = ("gum", "marrow", "bone", "tendon", "epiglottis", "tooth", "lining")
    v, t = faced(half, 42000, 0.0, np.array([1.0, 0, 0]), zone, 0.0004)
    kind, on = zone(v), v[:, 0] > -step * 1.2
    shell = clay.Form(tooth, space[0], step).at(v) < 0.0002
    kind = np.where(on, kind, np.where(shell, np.where(v[:, 1] > high[1] - 0.0078, 5, 4), 0))
    out = [net(v, t, np.array([tint(n) for n in names])[kind], half.normal(v))]
    for way in canals:  # an artery, a vein and a nerve climb through each root
        for k, colour in enumerate(("artery", "vein", "nerve")):
            o = np.array([0, 0, (k - 1) * 0.00026])
            path = [np.array([0.0, low[1] - 0.0042, way[0][2]]) + o * 1.8, np.array([0.0, low[1] - 0.0006, way[0][2]]) + o, *(w + o * k_ for w, k_ in zip(way[1::2], (0.8, 1.2, 1.6))), np.array([0, floor, way[-1][2] * 0.85]) + o * 2.2, np.array([0, floor + 0.0014, way[-1][2] * 0.85]) + o * 3]
            out.append(cord(path, 0.00016, 0.00009, colour, 7, 30))
    m = merged(*out)
    m.v += home
    return {"tooth_inside": ("Inside of a tooth", "Enamel, dentine, pulp, root", "organs", m, "ours hidden 900 turn=72 tilt=10")}


# ---- voice ----


def vocal_cords(b: Man) -> dict:
    """The two folds that sound, seen from above in the ring of the voice box. Gristle and the cord in each fold are measured, the skin over them is ours."""
    v = b.get("^left vocal ligament$")[0]
    back, front = v[v[:, 2] < v[:, 2].min() + 0.001].mean(0), v[v[:, 2] > v[:, 2].max() - 0.001].mean(0)
    x = -0.0007  # the middle of his voice box
    parts = []
    for s in (1, -1):
        a, z = np.array([s * (back[0] - x), back[1], back[2]]), np.array([s * 0.0004, front[1], front[2]])
        out = lambda q, wide, up: q + np.array([s * wide, up, -1.25 * wide if q is z else 0])  # noqa: B023, E731
        fold = [(a, z, 0.0009, 0.0007, "tendon"), (out(a, 0.0022, -0.0006), out(z, 0.0020, -0.0006), 0.0013, 0.0011, "valve"), (out(a, 0.0045, -0.0016), out(z, 0.0040, -0.0016), 0.0018, 0.0014, "lining"), (out(a, 0.0030, -0.0040), out(z, 0.0028, -0.0040), 0.0016, 0.0012, "lining")]
        parts.append(lumps(fold, 0.0012, 0.00022, 5000))
        parts.append(lumps([(out(a, 0.0040, 0.0046), out(z, 0.0034, 0.0046), 0.0013, 0.0010, "gum"), (out(a, 0.0062, 0.0040), out(z, 0.0056, 0.0040), 0.0018, 0.0014, "gum")], 0.0010, 0.00025, 3000))
    m = merged(*parts)
    m.v[:, 0] += x
    gristle = merged(simple(b.get("^cricoid cartilage$"), "cartilage", 5000, 0.0005, 0.0002, 0.9), simple(b.get("(arytenoid|corniculate) cartilage$"), "epiglottis", 3000, 0.0003, 0.0002, 0.8))
    shield = simple(b.get("^thyroid cartilage"), "resting", 6000, 0.0006, 0.0002, 0.9)
    return {"vocal_cords": ("Vocal cords", "Vocal folds", "organs", merged(m, gristle, shield), "ours hidden 900 turn=0 tilt=62")}


# ---- lung ----


def air_sacs(b: Man) -> dict:
    """The end of the smallest airway with its bunches of air sacs, a hundred times as large as life. One bunch is open."""
    r = np.random.default_rng(12)
    stem = [np.array(q) for q in ([0, 0.0330, 0], [0.0004, 0.0230, 0.0004], [0, 0.0150, 0])]
    rods = [(stem[0], stem[1], 0.0021, 0.0020, "airway"), (stem[1], stem[2], 0.0020, 0.0018, "airway")]
    bunches = [np.array(q) for q in ([-0.0135, 0.0030, 0.0010], [0.0125, 0.0050, -0.0020], [0.0010, -0.0085, 0.0025])]
    for q in bunches:
        rods.append((stem[2], stem[2] * 0.45 + q * 0.55, 0.0017, 0.0015, "airway"))
    out, ends = [lumps(rods, 0.0010, 0.00035, 6000)], []
    for k in range(9):  # muscle round the airway
        y = 0.0310 - 0.0018 * k
        out.append(turned(np.c_[0.00205 + 0.00035 * np.cos(np.linspace(0, 2 * np.pi, 9)), 0.00045 * np.sin(np.linspace(0, 2 * np.pi, 9))], [0.0002, y, 0.0002], [0, 1, 0.08 * (-1) ** k], [1, 0, 0], "eye_muscle", many=28))
    for k, q in enumerate(bunches):
        n, i = 30, np.arange(30) + 0.5
        h, a = 1 - 2 * i / n, np.pi * (1 + 5**0.5) * i
        way = np.stack([np.sqrt(1 - h**2) * np.cos(a), h, np.sqrt(1 - h**2) * np.sin(a)], 1)
        balls = q + way * 0.0066 * [1, 1.05, 0.92] + r.normal(size=(n, 3)) * 0.0003
        size = 0.0026 + r.uniform(-0.0002, 0.0003, n)
        open_ = k == 2

        def phi(p, balls=balls, size=size, q=q, open_=open_):
            d = np.stack([np.linalg.norm(p - c, axis=1) - s for c, s in zip(balls, size)], 1)
            skin_ = np.minimum(d.min(1), np.linalg.norm(p - q, axis=1) - 0.0060)
            if not open_:
                return skin_
            room = np.minimum(d.min(1) + 0.00042, np.linalg.norm(p - q, axis=1) - 0.0048)
            return np.maximum(np.maximum(skin_, -room), (p - q) @ np.array([0.0, 0.25, 0.97]) - 0.0012)

        out.append(blob(phi, lambda p: np.repeat(tint("lung")[None], len(p), 0), q - 0.0105, q + 0.0105, 0.00026, 9000, soft=0.6))
        for c, s in zip(balls, size):  # a net of the finest vessels lies on every sac
            up = (c - q) / np.linalg.norm(c - q)
            if open_ and up[2] > 0.1:
                continue
            u = np.cross(up, r.normal(size=3))
            u /= np.linalg.norm(u)
            w = np.cross(up, u)
            for j, side in enumerate((-0.40, 0.40, -0.40, 0.40)):  # threads that cross each other, not all in one point
                g, h = (u, w) if j < 2 else (w, u)
                wave = 0.18 * np.sin(np.linspace(0, 5, 6) + j + len(ends))
                way = [up + g * np.tan(t) * 0.75 + h * (side + e) for t, e in zip(np.linspace(-0.95, 0.95, 6), wave)]
                out.append(cord([c + q_ / np.linalg.norm(q_) * (s + 0.00008) for q_ in way], 0.00016, 0.00016, "artery" if (j + len(ends)) % 2 else "vein", 4, 7))
            ends.append(c)
    for colour, s in (("vein", -1), ("artery", 1)):  # one brings the blood, one takes it away
        way = [np.array([s * 0.0042, 0.0330, -0.0012]), np.array([s * 0.0040, 0.0210, -0.0020]), np.array([s * 0.0030, 0.0135, -0.0034])]
        out.append(cord(way, 0.0011, 0.0009, colour, 12))
        for q in bunches:
            goal = q + np.array([s * 0.002, 0.0074, -0.0030])
            out.append(cord([way[-1], way[-1] * 0.5 + goal * 0.5 + [0, 0.0012, -0.001], goal, q + np.array([s * 0.0030, 0.0082, 0.0020]), q + np.array([s * 0.0052, 0.0045, 0.0062])], 0.0008, 0.0004, colour, 8))
    m = merged(*out)
    lung = b.get("^left main bronchus$|left (upper|lower) lobar bronchus|left superior lobar bronchus")[0]
    m.v = m.v * 0.8 + lung.mean(0) + [0.040, -0.02, 0]
    return {"air_sacs": ("Air sacs of the lung", "Alveoli", "organs", m, "ours hidden 1200 turn=-12 tilt=6")}


OPENED = (heart_inside, kidney_inside, tooth_inside, vocal_cords, air_sacs)
