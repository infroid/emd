"""What no free model holds, drawn by us after the textbook in the measured man's space. face.py, wires.py and lymph.py hold the rest of it.

Every part here is marked `ours`. Where something stands among measured neighbours, the neighbours say how large it is and where.
"""

import numpy as np
from drawn import Guide
from face import face_muscles
from halved import half_head, rooms
from joints import capillaries, joints, linings
from lymph import lymph
from organs import Made, Man, merged
from shapes import Drum, along, flesh, leaf, ramp, spindle
from things import ear_tube, eye_inside, folds, glands, inner_ear, marrow, nail, outlet, skin, tear_drain, tongue
from wires import arm_nerves, face_nerves, head_nerves, head_veins, leg_nerves, neck_nerves, ovary_vessels, trunk_nerves


def belly_wall(b: Man) -> dict:
    """The two flat muscles under the outer one at the side of the belly, and the square one beside the spine."""
    d = Drum(b, "external oblique$|rib$|costal cartilage|hip bone$|^sacrum$|lumbar vertebra$|iliocostalis lumborum|longissimus thoracis", 0.84, 1.14, melted=(5, 4))
    angle = np.array([34, 45, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150])  # 0 in front, 90 at his left
    crest = np.array([0.872, 0.884, 0.905, 0.930, 0.950, 0.957, 0.959, 0.956, 0.949, 0.944, 0.944, 0.944])
    ribs = np.array([1.100, 1.092, 1.052, 1.022, 1.012, 1.013, 1.013, 1.017, 1.028, 1.040, 1.046, 1.046])

    def wall(turn: bool, deep: float, thick: float, back: float) -> Made:
        u, t = np.meshgrid(np.linspace(0, 1, 34), np.linspace(0, 1, 34), indexing="ij")
        if turn:  # its fibres run level, from behind to the front
            a = back + (31 - back) * t
            low, high = np.interp(a, angle, crest), np.interp(a, angle, ribs) + 0.016
            y, red = low + (high - low) * u, ramp(0.05, 0.22, t) * ramp(0.02, 0.24, 1 - t)
        else:  # from the hip up and forward to the ribs
            a = back + (32 - back) * u - 9 * t * (1 - u)
            low, high = np.interp(a, angle, crest), np.interp(a, angle, ribs) + 0.004
            y, red = low + (high - low) * t, ramp(0, 0.10, t) * ramp(0, 0.10, 1 - t) * ramp(0, 0.14, 1 - u) * ramp(0, 0.10, u)
        h = thick * (0.35 + 0.65 * np.sqrt(np.sin(np.pi * u) * np.sin(np.pi * t)).clip(0, 1)) * (1 + 0.05 * np.cos(2 * np.pi * 9 * u))
        return leaf(d.at(a, y, -deep), d.at(a, y, -deep - h), flesh(red))

    u, t = np.meshgrid(np.linspace(0, 1, 16), np.linspace(0, 1, 22), indexing="ij")
    x = (0.036 + 0.004 * t) * (1 - u) + (along([0.084, 0.076, 0.066], t)) * u
    y = 0.950 + 0.004 * u + (0.094 - 0.018 * u) * t
    z = 0.040 + 0.012 * u - 0.012 * t
    h = 0.013 * (0.25 + 0.75 * np.sin(np.pi * u) ** 0.6) * (0.35 + 0.65 * np.sin(np.pi * t) ** 0.6)
    square = leaf(np.stack([x, y, z + h / 2], -1), np.stack([x, y, z - h / 2], -1), flesh(ramp(0, 0.12, t) * ramp(0, 0.12, 1 - t)))
    m = "muscles"
    return {
        "inner_side": ("Inner side belly muscle", "Internal oblique", m, wall(False, 0.0060, 0.0050, 130), "ours pair"),
        "deep_belly": ("Deepest belly muscle", "Transversus abdominis", m, wall(True, 0.0120, 0.0036, 134), "ours pair"),
        "square": ("Square muscle of the lower back", "Quadratus lumborum", m, square, "ours pair"),
    }


def small_muscles(b: Man) -> dict:
    """The two inner chewing muscles, and the short toe lifter on the back of the foot."""
    outer_ = merged(
        spindle([(0.0200, 1.5010, 0.1160), (0.0330, 1.5020, 0.1060), (0.0445, 1.4990, 0.0960)], 0.0060),
        spindle([(0.0190, 1.4890, 0.1170), (0.0330, 1.4930, 0.1050), (0.0440, 1.4965, 0.0950)], 0.0075),
    )
    inner_ = spindle([(0.0185, 1.4960, 0.1100), (0.0240, 1.4760, 0.1080), (0.0290, 1.4610, 0.1060), (0.0315, 1.4500, 0.1040)], 0.0095, 0.45)
    g = Guide(b)
    heel = g.middle("left calcaneus") + [0.008, 0.024, 0.030]
    toes = []
    for w in ("big toe", "second toe", "third toe", "fourth toe"):
        end = g.middle(f"proximal phalanx of left {w}") + [0, 0.010, 0]
        toes.append(spindle([heel, heel * 0.62 + end * 0.38 + [0, 0.016, 0], heel * 0.25 + end * 0.75 + [0, 0.010, 0], end], 0.0046, 0.22, 0.6, 12, 20))
    return {
        "chew_in": ("Inner chewing muscles", "Medial and lateral pterygoid", "muscles", merged(outer_, inner_), "ours pair turn=-150"),
        "toe_lift": ("Short toe lifter", "Extensor digitorum brevis", "muscles", merged(*toes), "ours pair"),
    }


DRAWN = (
    face_muscles, belly_wall, small_muscles, face_nerves, head_nerves, neck_nerves, arm_nerves, trunk_nerves, leg_nerves, head_veins, ovary_vessels, lymph,
    capillaries, joints, linings, eye_inside, folds, glands, half_head, inner_ear, ear_tube, marrow, nail, outlet, rooms, skin, tear_drain, tongue,
)  # fmt: skip
