"""Medicines A: tablets, bottles, blister, drops, patch, inhaler."""
from kit import *
from kit import _arc, _finish


# ---------------------------------------------------------------- private helpers
def _round_rect(w, h, r):
    """Rounded rectangle outline (x, z)."""
    out = []
    for cx, cz, a0 in ((w / 2 - r, h / 2 - r, 0), (r - w / 2, h / 2 - r, 90), (r - w / 2, r - h / 2, 180), (w / 2 - r, r - h / 2, 270)):
        out += [(cx + r * math.cos(a), cz + r * math.sin(a)) for a in _arc(a0, a0 + 90, 8)]
    return out


def _plate(w, h, t, r, colour, warp, back=None, step=0.06):
    """Soft rounded sheet facing the viewer, bent by warp(x, y, z) -> (x, y, z). back = colour of the far side."""
    o = slab(_round_rect(w, h, r), t, t * 0.46, colour=colour)
    o.data.resolution_u = 1
    o = apply(o)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    for axis, size in (((1, 0, 0), w), ((0, 0, 1), h)):
        n = max(int(size / step), 2)
        for i in range(1, n):
            co = [a * (size * i / n - size / 2 + 0.0007) for a in axis]
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=axis)
    for f in bm.faces:
        f.material_index = int(back is not None and f.calc_center_median().y > 0.01)
    for v in bm.verts:
        v.co = warp(*v.co)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    bm.free()
    if back:
        o.data.materials.append(mat(back))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def _wrap(R):
    """Warp for a label that hugs a cylinder of radius R."""
    return lambda x, y, z: ((R - y) * math.sin(x / R), -(R - y) * math.cos(x / R), z)


def _curl(start, angle, radius):
    """Warp that lifts everything past `start` along direction `angle` (degrees, in x z) towards the viewer."""
    dx, dz = math.cos(math.radians(angle)), math.sin(math.radians(angle))

    def f(x, y, z):
        s = x * dx + z * dz - start
        if s <= 0:
            return (x, y, z)
        a = s / radius
        along = (radius + y) * math.sin(a) - s
        return (x + along * dx, y - (radius + y) * (1 - math.cos(a)), z + along * dz)

    return f


def _wave(o, ribs, depth, r0):
    """Press soft ribs into a lathe (before it is moved): full depth at radius r0, none on the axis."""
    for v in o.data.vertices:
        r = math.hypot(v.co.x, v.co.y)
        if r > 1e-4:
            k = 1 + depth / r0 * min(r / r0, 1) ** 6 * math.cos(ribs * math.atan2(v.co.y, v.co.x))
            v.co.x, v.co.y = v.co.x * k, v.co.y * k
    return o


def _ribbed(r, h, loc, colour, ribs=16, depth=0.024):
    """Screw cap with soft grip ribs, axis z."""
    b = 0.07
    prof = [(0, -h / 2), (r - b, -h / 2)] + [(r - b + b * math.cos(a), b - h / 2 + b * math.sin(a)) for a in _arc(-90, 0)] + \
           [(r - b + b * math.cos(a), h / 2 - b + b * math.sin(a)) for a in _arc(0, 90)] + [(r * 0.6, h / 2), (0, h / 2)]
    return _wave(lathe(prof, loc, colour), ribs, depth, r)


def _tablet(r, t, colour, loc, rot, line=0.0):
    """Domed round tablet with a pressed score line."""
    d = lathe([(0, -t / 2), (r * 0.66, -t / 2), (r, -t * 0.36), (r, t * 0.36), (r * 0.66, t / 2), (0, t / 2)], colour=colour, smooth_profile=True)
    d = cut(d, cyl(r * 0.13, r * 2.6, (0, 0, t / 2 + r * 0.03), colour, (90, 0, line), bevel=0), soften=0.015)
    return group([d], loc, rot)


def _fan(colour, loc, rot):
    """Pleated end of a twist wrapper, opening along +z."""
    o = lathe([(0, -0.10), (0.13, -0.10), (0.13, 0.04), (0.30, 0.26), (0.47, 0.50), (0.49, 0.57), (0.42, 0.58), (0.24, 0.36), (0, 0.22)], colour=colour, smooth_profile=True)
    _wave(o, 8, 0.055, 0.47)
    return _finish(o, colour, loc=loc, rot=rot, scale=(1, 0.72, 1))


def _leaf(size, loc, colour, turn=0.0):
    """Plump almond leaf with softly pointed ends, facing the viewer; turn = degrees up from flat."""
    n = 20
    up = [(-math.cos(math.pi * i / n) * 0.5, 0.27 * math.sin(math.pi * i / n) ** 1.5) for i in range(n + 1)]
    pts = [(size * x, size * z) for x, z in up + [(x, -z) for x, z in up[-2:0:-1]]]
    return slab(pts, 0.12, 0.05, loc, colour, (0, -turn, 0))


# ---------------------------------------------------------------- objects
@art("tablet")
def tablet():
    _tablet(0.86, 0.56, "porcelain", (-0.16, 0.18, 0.14), (60, 0, 12), -52)
    _tablet(0.52, 0.38, "violet", (0.52, -0.62, -0.46), (44, 16, 4), -62)


@art("syrup")
def syrup():
    lathe([(0, -1.0), (0.50, -1.0), (0.58, -0.92), (0.58, 0.14), (0.50, 0.32), (0.24, 0.46), (0.22, 0.66), (0, 0.66)], colour="violet_soft", finish="glass", smooth_profile=True)
    _ribbed(0.33, 0.38, (0, 0, 0.74), "violet", 16)
    group([_plate(0.90, 0.68, 0.07, 0.10, "porcelain", _wrap(0.595))], (0, 0, -0.42), (0, 0, -18))
    lathe([(0, 0), (0.26, 0), (0.34, 0.50), (0.26, 0.50), (0.22, 0.36), (0, 0.36)], (0.66, -0.52, -1.0), "porcelain", smooth_profile=True)
    cyl(0.25, 0.05, (0.66, -0.52, -0.60), "honey", bevel=0.01, finish="gloss")


@art("pillbottle")
def pillbottle():
    lathe([(0, -1.0), (0.54, -1.0), (0.60, -0.93), (0.60, 0.34), (0.52, 0.44), (0, 0.44)], colour="honey", finish="glass", smooth_profile=True)
    _ribbed(0.64, 0.42, (0, 0, 0.62), "porcelain", 24)
    group([_plate(1.0, 0.72, 0.07, 0.10, "porcelain", _wrap(0.615))], (0, 0, -0.32), (0, 0, -18))
    group([pill(0.19, 0.66, (0, 0, 0), "porcelain"), lathe([(0, 0.0), (0.205, 0.0), (0.205, 0.14)] + [(0.205 * math.cos(a), 0.14 + 0.205 * math.sin(a)) for a in _arc(0, 90)], colour="violet")], (0.62, -0.62, -0.81), (0, 80, 20))
    _tablet(0.27, 0.22, "violet_soft", (-0.02, -0.92, -0.84), (28, 0, 0), 60)


@art("lozenge")
def lozenge():
    parts = [ball(0.70, (0, 0, 0), "rose_soft", (1.10, 0.70, 0.90), finish="gloss"), torus(0.42, 0.05, (0, -0.42, 0), "rose_pale", (90, 0, 0), (1.12, 0.92, 1)),
             _fan("violet_pale", (0.70, 0, 0), (0, 90, 0)), _fan("violet_pale", (-0.70, 0, 0), (0, -90, 0))]
    group(parts, rot=(0, -24, 0))


@art("suppository")
def suppository():
    def torpedo(g):
        return [(0, -0.92 - g), (0.28 + g, -0.92 - g), (0.38 + g, -0.78), (0.40 + g, 0.05), (0.37, 0.50), (0.22, 0.90), (0.08, 1.08), (0, 1.08)]

    shell = torpedo(0.07)
    parts = [lathe(torpedo(0), (0, -0.20, 0.06), "porcelain", smooth_profile=True),
             lathe(shell[:3] + [(0.48, -0.06), (0.47, 0.06), (0.40, 0.10), (0, 0.08)], (0, -0.20, 0.05), "violet_soft", smooth_profile=True, finish="glass"),
             _plate(1.50, 1.90, 0.18, 0.28, "violet_soft", lambda x, y, z: (x + 0.09, y + 0.12, z - 0.22))]
    group(parts, rot=(0, 16, 0))


@art("supplement")
def supplement():
    lathe([(0, -1.0), (0.64, -1.0), (0.72, -0.92), (0.72, 0.26), (0.62, 0.42), (0, 0.42)], colour="mint", smooth_profile=True)
    _ribbed(0.66, 0.36, (0, 0, 0.58), "porcelain", 24)
    leaf = [_leaf(0.66, (0.02, -0.76, 0.02), "mint", 38), pill(0.036, 0.62, (-0.08, -0.81, -0.06), "mint_soft", (0, 52, 0))]
    group([_plate(1.12, 0.84, 0.07, 0.12, "porcelain", _wrap(0.74)), *leaf], (0, 0, -0.28), (0, 0, -20))
    pill(0.18, 0.60, (0.52, -0.80, -0.82), "honey", (0, 82, 24), "gloss")
    pill(0.18, 0.60, (-0.02, -1.02, -0.82), "honey", (0, 86, -30), "gloss")


@art("eyedrop")
def eyedrop():
    eye = [_leaf(0.84, (0, -0.50, 0), "violet_soft"), cyl(0.17, 0.10, (0, -0.56, 0), "porcelain", (90, 0, 0), 0.04), cyl(0.09, 0.10, (0, -0.60, 0), "violet_deep", (90, 0, 0), 0.04)]
    b = [lathe([(0, -0.72), (0.44, -0.72), (0.52, -0.62), (0.52, 0.14), (0.44, 0.30), (0.24, 0.38), (0, 0.38)], colour="porcelain", smooth_profile=True),
         group(eye, (0, 0, -0.20), (0, 0, 14)),
         _ribbed(0.31, 0.26, (0, 0, 0.46), "violet", 14),
         lathe([(0, 0.55), (0.22, 0.55), (0.19, 0.72), (0.10, 0.90), (0.08, 0.98), (0, 0.98)], colour="violet_pale", smooth_profile=True)]
    group(b, (0.25, 0, 0.35), (0, -140, 0))
    lathe([(0, -0.24), (0.15, -0.22), (0.23, -0.05), (0.12, 0.16), (0.02, 0.32), (0, 0.32)], (-0.42, 0, -0.80), "violet_soft", finish="gloss", smooth_profile=True)


@art("patch")
def patch():
    f = _curl(0.50, 45, 0.17)
    o = [_plate(2.3, 0.88, 0.13, 0.40, "violet_soft", f, "violet_pale", 0.045), _plate(0.72, 0.64, 0.12, 0.12, "porcelain", lambda x, y, z: (x, y - 0.08, z))]
    o += [ball(0.055, (x, -0.065, z), "violet") for x, z in ((-0.86, -0.17), (-0.86, 0.17), (-0.60, -0.17), (-0.60, 0.17), (0.50, 0.12), (0.56, -0.19), (0.80, -0.20))]
    group(o, rot=(-10, -32, 0))


@art("inhaler")
def inhaler():
    body = fuse([box((0.76, 0.66, 1.15), 0.26, (0.25, 0, 0.0)), box((1.05, 0.60, 0.54), 0.20, (-0.22, 0, -0.52), rot=(0, -10, 0))], "violet")
    body = cut(body, box((0.40, 0.38, 0.32), 0.12, (-0.74, 0, -0.61), rot=(0, -10, 0)), soften=0.02)
    group([body, box((0.10, 0.42, 0.36), 0.04, (-0.55, 0, -0.58), "violet_deep", (0, -10, 0)), cyl(0.27, 0.62, (0.25, 0, 0.72), "stone", bevel=0.09)], rot=(0, 0, 24))
