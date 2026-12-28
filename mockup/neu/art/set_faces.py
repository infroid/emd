"""Sixteen busts that stand in for photos. Faceless, one frame for all, told apart by hair, skin, glasses and beard.
Their clothes are white and the violets of the app."""
from kit import *

VIEW = (0, 5)
HEAD = 0.40  # height of the middle of the head
FRAME = (0.02, 0.23, 1.44)  # middle (right, up) and side of the picture; the shoulders run out of it
SIDES = (-1, 1)
BODY = [(0, -1.5), (0.66, -1.5), (0.68, -0.95), (0.64, -0.46), (0.52, -0.22), (0.30, -0.08), (0.16, -0.02), (0, 0.0)]


# ---------------------------------------------------------------- frame and materials
def face(fn):
    """Register fn as face-<name>, always cut to the same FRAME."""

    def build():
        fn()
        _crop()

    art("face-" + fn.__name__, VIEW)(build)
    return fn


def _crop():
    """render() frames what it can measure: hide every part from that (not from the picture) and leave two
    corners of the frame, so all heads have the same size and place."""
    for o in [o for o in bpy.data.objects if o.type in ("MESH", "CURVE")]:
        o = apply(o)
        o.vertex_groups.new(name="none")
        m = o.modifiers.new("Unmeasured", "MASK")
        m.vertex_group, m.show_render = "none", False
    az, el = (math.radians(a) for a in VIEW)
    right = Vector((math.cos(az), math.sin(az), 0))
    up = Vector((-math.sin(az) * math.sin(el), math.cos(az) * math.sin(el), math.cos(el)))
    me = bpy.data.meshes.new("frame")
    r, u, s = FRAME
    me.from_pydata([right * (r + d * s / 2) + up * (u + d * s / 2) for d in SIDES], [], [])
    bpy.context.collection.objects.link(bpy.data.objects.new("frame", me))


def _mix(a, b, t):
    """A shade between two palette colours (skin tones, stubble), as a colour name for the kit."""
    name = f"{a}-{b}{round(t * 100)}"
    if f"{name}-clay" not in bpy.data.materials:
        ca, cb = (mat(c).node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value[:] for c in (a, b))
        m = mat(a).copy()
        m.name = f"{name}-clay"
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = [x + (y - x) * t for x, y in zip(ca, cb)]
    return name


def _tone(deep):
    return _mix("skin", "skin_deep", deep)


def _grey():
    return _mix("stone", "ink", 0.18)


def _prism(outline, y0, y1, k0=1.0, k1=1.0):
    """A shape [(x, z), ...] with softened corners, drawn out from y0 to y1 and k times as large at each end."""
    pts = [Vector(p) for p in outline]
    for _ in range(3):
        pts = [q for a, b in zip(pts, pts[1:] + pts[:1]) for q in (a.lerp(b, 0.2), a.lerp(b, 0.8))]
    me, n = bpy.data.meshes.new("shape"), len(pts)
    me.from_pydata([(x * k, y, z * k) for y, k in ((y0, k0), (y1, k1)) for x, z in pts], [],
                   [range(n), range(2 * n - 1, n - 1, -1)] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)])
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("shape", me)
    bpy.context.collection.objects.link(o)
    return o


def _clip(o, outline, back=0.0, colour=None, smooth=12, detail=0.01, extra=()):
    """Keep only what lies behind a shape seen from the front, down to the depth `back`. extra = parts to melt into it."""
    o, shape = apply(o), _prism(outline, -1.2, back)
    m = o.modifiers.new("Clip", "BOOLEAN")
    m.operation, m.object, m.solver = "INTERSECT", shape, "EXACT"
    o = apply(o)
    bpy.data.objects.remove(shape)
    return fuse([o, *extra], colour, smooth, detail)


def _mirror(half):
    """Close a right half [(x, z), ...], top to bottom, into a whole outline."""
    return half + [(-x, z) for x, z in reversed(half) if x > 0]


# ---------------------------------------------------------------- body and clothes
def _torso(colour, w=1.0, grow=0.0):
    g = 1 + grow
    return lathe(BODY, (0, 0, 0.6 * grow), colour, scale=(w * g, 0.72 + grow, g), smooth_profile=True)


def _layer(outline, colour, grow=0.03, w=1.0, back=0.0):
    """A piece of cloth on the body."""
    return _clip(_torso(colour, w, grow), outline, back)


def _on(x, y, out=0.03, w=1.0):
    """A point just above the shoulders or chest."""
    d = math.hypot(x / w, y / 0.72)
    rs = [(0, 0.0), (0.16, -0.03), (0.30, -0.09), (0.52, -0.24), (0.62, -0.46), (0.67, -0.80), (9, -0.80)]
    for (a, za), (b, zb) in zip(rs, rs[1:]):
        if d <= b:
            break
    return (x * (1 + out), y * (1 + out) - out * 0.5, za + (zb - za) * (d - a) / (b - a) + out)


def _coat(top, w=1.0, scope="violet"):
    """White coat, open on a coloured top, with a stethoscope."""
    _torso("white", w)
    _layer([(-0.20, 0.1), (0.20, 0.1), (0.17, -1.0), (-0.09, -1.0)], top, 0.015, w)
    for s in SIDES:
        _layer([(s * x, z) for x, z in ((0.10, 0.1), (0.27, 0.1), (0.38, -0.20), (0.28, -0.25), (0.33, -0.32), (0.14, -0.85), (0.03, -0.85), (0.14, -0.2))], "white", 0.085, w)
    o = 0.10
    tube([(0, 0.17, 0.05), (-0.20, 0.06, 0.05), _on(-0.32, -0.17, o, w), _on(-0.30, -0.33, o, w), _on(-0.27, -0.42, o, w), _on(-0.25, -0.48, o, w)], 0.034, scope)
    tube([(0, 0.17, 0.05), (0.20, 0.06, 0.05), _on(0.32, -0.17, o, w), _on(0.30, -0.33, o, w)], 0.034, scope)
    cyl(0.088, 0.07, _on(0.295, -0.36, o + 0.01, w), "violet_soft", (78, 0, 26), 0.025)


def _collar(colour):
    torus(0.185, 0.048, (0, 0.0, -0.035), colour, (10, 0, 0), (1, 0.92, 1))


def _neckline(skin, deep=0.24, w=1.0, x=0.19):
    _layer(_mirror([(x, 0.1), (x * 0.95, -deep * 0.45), (x * 0.6, -deep * 0.85), (0, -deep)]), skin, 0.012, w)


def _sari(colour, border, w=1.0):
    """Drape over her left shoulder, two folds and a border."""
    _layer([(0.12, 0.2), (0.62, 0.2), (0.90, -0.9), (-0.9, -0.9), (-0.9, -0.62), (-0.30, -0.34), (0.02, -0.12)], colour, 0.035, w, 0.35)
    _layer([(0.26, 0.2), (0.62, 0.2), (0.90, -0.9), (-0.4, -0.9), (0.02, -0.42), (0.20, -0.16)], colour, 0.06, w, 0.35)
    _layer([(0.12, 0.2), (0.19, 0.2), (0.09, -0.14), (-0.27, -0.40), (-0.9, -0.70), (-0.9, -0.60), (-0.31, -0.32), (0.01, -0.09)], border, 0.055, w, 0.35)


# ---------------------------------------------------------------- head, hair, glasses, beard. Middle of the head = 0
def _head(skin, *parts, scale=1.0):
    """Neck, head and ears, and everything worn on the head: parts are functions that build around the origin."""
    cyl(0.13, 0.34, (0, 0.02, 0.02), skin, bevel=0.02)

    def build():
        ball(0.34, (0, 0, 0), skin, (0.96, 0.96, 1.08))
        for s in SIDES:
            ball(0.075, (s * 0.325, 0.02, -0.02), skin, (0.6, 1, 1.2))
        for part in parts:
            part()

    group(new_objects(build), (0, 0, HEAD), scale=scale)


def _at(az, el, out=1.0):
    """A point on the head: az from the face (0) to the side (90), el up."""
    a, e = math.radians(az), math.radians(el)
    return (0.326 * out * math.cos(e) * math.sin(a), -0.326 * out * math.cos(e) * math.cos(a), 0.367 * out * math.sin(e))


def _run(points, r, step=0.035):
    """A lock of hair for blob(): balls along a smooth line. r = one radius or one per point."""
    rs = r if hasattr(r, "__len__") else [r] * len(points)
    q = [Vector((*p, a)) for p, a in zip(points, rs)]
    q = [q[0] * 2 - q[1], *q, q[-1] * 2 - q[-2]]
    out = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        n = max(2, int((c - b).length / step))
        for i in range(n + 1):
            t = i / n
            p = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
            out.append((tuple(p[:3]), p[3]))
    return out


CAP = [((0, 0.07, 0.10), 0.345, (1.02, 0.95, 0.92))]
BACK = [((0, 0.075, 0.05), 0.355, (1.02, 0.96, 1.0))]


def _hair(*parts, colour="ink", smooth=4):
    return lambda: blob([b for p in parts for b in p], colour, smooth=smooth, detail=0.024)


def _parted(at=0, r=0.09, down=-5):
    """Two swoops from a parting to the temples."""
    return BACK + [b for s in SIDES for b in _run([_at(at + s * 6, 66, 0.98), _at(at * 0.6 + s * 38, 48, 0.98), _at(s * 66, 22), _at(s * 80, down, 1.02)], [r, r * 1.05, r * 0.95, r * 0.9])]


def _fringe(r, el=38):
    """Straight cut across the forehead."""
    return BACK + [((0, -0.02, 0.20), 0.235, (1.05, 1, 0.75))] + _run([_at(-70, el - 11), _at(-40, el - 2), _at(0, el), _at(40, el - 2), _at(70, el - 11)], r)


def _glasses(colour="ink"):
    def build():
        for s in SIDES:
            torus(0.112, 0.024, _at(s * 25, 1, 1.09), colour, (90, 0, s * 20), (1.06, 1, 1))
            tube([_at(s * 47, 4, 1.10), _at(s * 70, 4, 1.09), _at(s * 92, 4, 1.07)], 0.018, colour)
        tube([_at(-6, 4, 1.12), _at(0, 6, 1.13), _at(6, 4, 1.12)], 0.02, colour)

    return build


def _beard(colour="ink", grow=1.07, smooth=12):
    """Short beard: the lower part of a slightly larger head, and sideburns up into the hair."""

    def build():
        jaw = _mirror([(0, -0.16), (0.08, -0.15), (0.17, -0.20), (0.24, -0.17), (0.29, -0.09), (0.42, -0.04), (0.42, -0.5)])
        out = grow - 0.05 / 0.326
        burns = [ball(b, p) for s in SIDES for p, b in _run([_at(s * 79, 22, out), _at(s * 78, 2, out), _at(s * 72, -18, out), _at(s * 62, -34, out)], 0.05)]
        _clip(ball(0.34, (0, 0, 0), colour, (0.96 * grow, 0.96 * grow, 1.08 * grow)), jaw, 0.0, colour, smooth, extra=burns)

    return build


# ---------------------------------------------------------------- doctors
@face
def amita():
    _coat("violet", 0.94, "violet_deep")
    locks = [b for s in SIDES for b in _run([_at(s * 80, 0, 1.02), (s * 0.35, 0.0, -0.25), (s * 0.35, -0.10, -0.45), (s * 0.30, -0.24, -0.62)], [0.09, 0.12, 0.12, 0.08])]
    _head(_tone(0.1), _hair(_parted(), locks, [((0, 0.22, -0.2), 0.27)]))


@face
def meera():
    _coat("violet_soft", 0.94)
    _head(_tone(0.45), _hair(_parted(12)), _hair([((-0.02, 0.10, 0.44), 0.165, (1.12, 1, 0.85))]), _glasses())


@face
def rina():
    _coat("violet_pale", 0.94)
    bob = [b for s in SIDES for b in _run([_at(s * 72, 30), _at(s * 84, 0, 1.06), (s * 0.36, 0.0, -0.20), (s * 0.31, -0.06, -0.36)], [0.10, 0.11, 0.125, 0.10])]
    _head("skin", _hair(_fringe(0.085), bob, [((0, 0.17, -0.14), 0.30, (1.05, 0.9, 0.9))]))


@face
def kavya():
    _coat("violet", 0.94)
    plait = [(-0.30, 0.10, -0.16), (-0.37, -0.15, -0.32), (-0.35, -0.38, -0.50), (-0.31, -0.50, -0.72), (-0.29, -0.54, -0.95)]
    links = [ball(0.078, (x + d * 0.048, y, z), "ink", (0.85, 0.95, 1.35), (0, -d * 40, 0)) for (x, y, z), _ in _run(plait, 0, 0.11) for d in SIDES]
    _head(_tone(0.65), _hair(_parted(-6), [((-0.12, 0.18, -0.10), 0.24)]))
    group([fuse(links, "ink", smooth=2, detail=0.014)], (0, 0, HEAD))


@face
def marcus():
    _coat("violet_pale", 1.04)
    _head(_tone(0.15), _hair(CAP, _run([_at(48, 46, 0.94), _at(15, 56, 0.95), _at(-25, 52, 0.96), _at(-62, 34, 0.96)], [0.07, 0.10, 0.10, 0.07])), _glasses())


@face
def vikram():
    _coat("violet_deep", 1.04)
    _head(_tone(0.3), _hair(CAP, _run([_at(-60, 34, 0.98), _at(-20, 52, 1.04), _at(25, 54, 1.04), _at(62, 34, 0.98)], [0.07, 0.12, 0.11, 0.07]), colour=_grey()), _beard(_grey()))


@face
def karthik():
    _coat("violet_soft", 1.04)
    _head("skin_deep", _hair(CAP, _run([_at(-62, 32, 0.97), _at(-30, 46), _at(10, 52, 1.02), _at(40, 46, 0.98)], [0.07, 0.12, 0.12, 0.08])), _beard())


@face
def arjun():
    _coat("violet_soft", 1.02, "violet_deep")
    tufts = [b for az, el, turn, tip in ((-66, 34, 22, 1.16), (-40, 46, 24, 1.26), (-12, 44, 26, 1.24), (20, 48, 26, 1.26), (46, 38, 16, 1.12), (-70, 66, 40, 1.34), (10, 70, 60, 1.36), (70, 62, 26, 1.28),
                                         (-120, 52, 28, 1.26), (130, 56, -24, 1.24), (180, 70, 40, 1.34), (-95, 28, 14, 1.14))
             for b in _run([_at(az, el, 0.92), _at(az + turn * 0.5, el + 5, (tip + 0.98) / 2), _at(az + turn, el + 3, tip)], [0.115, 0.095, 0.045])]
    _head(_tone(0.4), _hair(CAP, tufts, smooth=2))


# ---------------------------------------------------------------- everyday people
@face
def aarav():
    _torso("violet", 1.04)
    _collar("violet_soft")
    _head(_tone(0.25), _hair(CAP, [((-0.12, -0.12, 0.25), 0.17, (1.3, 1, 0.8)), ((0.16, -0.10, 0.24), 0.13, (1.2, 1, 0.8))]))


@face
def aanya():
    _torso("violet_soft", 0.92)
    skin = _tone(0.3)
    _neckline(skin, 0.24, 0.92)
    wave = [b for s in SIDES for b in _run([_at(s * 80, 0, 1.04), (s * 0.41, 0.02, -0.16), (s * 0.36, -0.04, -0.32), (s * 0.44, -0.10, -0.47), (s * 0.36, -0.20, -0.64)], [0.10, 0.13, 0.12, 0.13, 0.08])]
    _head(skin, _hair(_parted(-26, 0.10), wave, [((0, 0.22, -0.22), 0.30)]))


@face
def raj():
    _torso("violet_pale", 1.03)
    skin = _tone(0.5)
    _neckline(skin, 0.20, 1.03, 0.13)
    for s in SIDES:
        _layer([(s * x, z) for x, z in ((0.06, 0.1), (0.24, 0.1), (0.26, -0.08), (0.13, -0.22), (0.03, -0.20))], "violet_pale", 0.08, 1.03)
    top = _run([_at(56, 44, 0.95), _at(20, 58, 0.97), _at(-24, 56, 0.98), _at(-60, 38, 0.97)], [0.06, 0.09, 0.095, 0.07])
    _head(skin, _hair(CAP, top, colour=_grey()), _glasses())


@face
def asha():
    _torso("violet_pale", 0.94)
    skin = _tone(0.35)
    _neckline(skin, 0.20, 0.94)
    _sari("violet", "violet_soft", 0.94)
    _head(skin, _hair(_parted(), colour=_grey()), _hair([((-0.16, 0.28, 0.30), 0.18, (1, 1, 0.92))], colour=_grey()))


@face
def ira():
    _torso("violet_soft", 0.74)
    for s in SIDES:
        _layer([(s * x, z) for x, z in ((0.0, 0.1), (0.2, 0.1), (0.27, -0.08), (0.17, -0.19), (0.02, -0.12))], "white", 0.07, 0.74)
    buns = [f for s in SIDES for f in (_hair([((s * 0.265, 0.05, 0.385), 0.115)]), lambda s=s: torus(0.085, 0.032, (s * 0.215, 0.05, 0.325), "violet", (0, s * 36, 0)))]
    _head(_tone(0.2), _hair(_fringe(0.065, 40)), *buns, scale=1.1)


@face
def sunita():
    _torso("white", 0.97)
    skin = _tone(0.75)
    _neckline(skin, 0.20, 0.97)
    _sari("violet_soft", "violet", 0.97)
    _head(skin, _hair(_parted()), _hair([((-0.26, 0.34, -0.20), 0.18)]))


@face
def rohan():
    _torso("white", 1.04)
    _collar("stone")
    brush = [b for a, h in ((-56, 0.0), (-30, 0.02), (0, 0.04), (30, 0.03), (56, 0.0)) for b in _run([_at(a, 42, 0.95), _at(a, 58, 1.03 + h), _at(a * 1.6, 76, 1.05 + h)], [0.055, 0.08, 0.10])]
    _head("skin", _hair([((0, 0.06, 0.08), 0.335, (1.0, 0.97, 0.92))], brush, smooth=3), _beard(_mix("skin", "ink", 0.35), 1.035, 8))


def _helmet():
    """Open helmet with a dark lining and the visor pushed up."""
    c = (0, 0.035, 0.05)
    for r, colour, d in ((0.435, "violet", 0), (0.40, "violet_deep", 0.025)):
        hole = [(x, z - d) for x, z in _mirror([(0, 0.20), (0.25 - d, 0.20), (0.33 - d, 0.0), (0.30 - d, -0.8)])]
        fuse([cut(ball(r, c, colour, (1, 1.06, 1.03)), _prism(hole, -0.9, 0.0, 2.2, 0.35), box((1.2, 1.2, 0.4), 0.05, (0, 0, -0.45 - d)), soften=0)], smooth=8, detail=0.012)
    visor = _clip(ball(0.50, c, "ink", (1, 1.06, 1.03)), _mirror([(0, 0.41), (0.22, 0.395), (0.36, 0.33), (0.45, 0.22), (0.45, 0.12), (0.30, 0.165), (0, 0.18)]), 0.0)
    visor.data.materials[0] = mat("ink", "gloss")
    group([visor], (0, 0, 0.02), (-8, 0, 0))
    for s in SIDES:
        cyl(0.07, 0.08, (s * 0.455, 0.0, 0.12), "white", (0, 90, 0), 0.03)
    tube([(-0.31, -0.10, -0.20), (-0.23, -0.20, -0.31), (0, -0.28, -0.365), (0.23, -0.20, -0.31), (0.31, -0.10, -0.20)], 0.028, "ink")


@face
def rider():
    _torso("violet", 1.06)
    _layer([(-0.9, -0.36), (0, -0.47), (0.9, -0.36), (0.9, -0.24), (0, -0.35), (-0.9, -0.24)], "white", 0.03, 1.06)
    lathe([(0.14, -0.10), (0.27, -0.10), (0.25, 0.04), (0.20, 0.06), (0.14, 0.0)], (0, 0.01, 0), "violet_deep", scale=(1, 0.92, 1), smooth_profile=True)
    _head(_tone(0.6), _helmet)
