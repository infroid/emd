"""How each tissue looks on the page that shows one part alone: its natural colour, and the numbers for the skin that tissue.fmat works out."""

import numpy as np
from clay3d import linear
from organs import TISSUE

# colour, wet, grain (fine mottling), net (fine red vessels), lobes (small pits between them), fibres
REAL = {
    "brain": ("#E3B3A2", 0.8, 0.5, 0.55, 0, 0), "cerebellum": ("#D29A88", 0.7, 0.5, 0.3, 0, 0.3), "stem": ("#EBD3B8", 0.6, 0.4, 0.2, 0, 0.4),
    "nerve": ("#EBD49A", 0.4, 0.3, 0, 0, 0.8), "eye_muscle": ("#C96F62", 0.5, 0.4, 0, 0, 1), "gland": ("#E2B184", 0.5, 0.5, 0.2, 1, 0),
    "gum": ("#DB7F7C", 0.9, 0.4, 0.2, 0, 0), "tooth": ("#F7F0E0", 1, 0.12, 0, 0, 0), "tongue": ("#D2706C", 0.7, 0.9, 0, 0.5, 0),
    "tonsil": ("#CF7C70", 0.7, 0.6, 0.2, 0.7, 0), "cartilage": ("#D3DEE2", 0.6, 0.15, 0, 0, 0), "epiglottis": ("#E5C08F", 0.6, 0.2, 0.1, 0, 0),
    "thyroid": ("#B9564A", 0.7, 0.4, 0.5, 0.6, 0), "thymus": ("#E8C79A", 0.5, 0.4, 0.2, 1, 0), "airway": ("#E6C3B4", 0.6, 0.3, 0.3, 0, 0.2),
    "ring": ("#D9E2E4", 0.6, 0.15, 0, 0, 0), "lung": ("#DE9490", 0.55, 0.45, 0.15, 0.42, 0), "ventricle": ("#A93A34", 0.75, 0.45, 0.35, 0, 0.55),
    "atrium": ("#9C4043", 0.75, 0.5, 0.3, 0, 0.35), "artery": ("#D65247", 0.75, 0.2, 0.1, 0, 0.3), "vein": ("#5069BA", 0.75, 0.2, 0.1, 0, 0.25),
    "diaphragm": ("#B5524A", 0.5, 0.4, 0, 0, 1), "tendon": ("#EFE3D0", 0.5, 0.2, 0, 0, 1), "gullet": ("#C97F6D", 0.6, 0.35, 0.2, 0, 0.8),
    "stomach": ("#D98C7B", 0.85, 0.3, 0.6, 0, 0.25), "liver": ("#843A2C", 0.9, 0.55, 0.08, 0.18, 0), "bile": ("#6F8F45", 0.9, 0.35, 0.25, 0, 0),
    "pancreas": ("#E0AD74", 0.55, 0.35, 0.2, 1, 0), "spleen": ("#74324A", 0.85, 0.5, 0.1, 0.15, 0), "small": ("#E3A08C", 0.9, 0.25, 0.6, 0, 0),
    "duodenum": ("#DB9478", 0.85, 0.25, 0.5, 0, 0), "large": ("#D68F78", 0.8, 0.3, 0.45, 0, 0), "taenia": ("#EBC1A6", 0.6, 0.2, 0.1, 0, 0.8),
    "appendix": ("#C9665A", 0.8, 0.3, 0.3, 0, 0), "kidney": ("#93402F", 0.85, 0.45, 0.18, 0.1, 0), "ureter": ("#EBD0B0", 0.6, 0.2, 0.1, 0, 0.6),
    "adrenal": ("#D9A23F", 0.5, 0.4, 0.1, 0.7, 0), "bladder": ("#DDA58A", 0.75, 0.3, 0.5, 0, 0.4), "womb": ("#C9736B", 0.75, 0.35, 0.4, 0, 0.35),
    "cervix": ("#C4605C", 0.8, 0.3, 0.3, 0, 0), "tube": ("#DD9184", 0.75, 0.3, 0.4, 0, 0.3), "ovary": ("#EAD0B6", 0.6, 0.5, 0.2, 0.4, 0),
    "vagina": ("#D07D77", 0.7, 0.3, 0.3, 0, 0.4), "band": ("#EFDCC8", 0.5, 0.2, 0.1, 0, 0.8), "prostate": ("#C7806A", 0.6, 0.4, 0.3, 0.4, 0),
    "vesicle": ("#DDB08C", 0.6, 0.3, 0.2, 0.8, 0), "testis": ("#EAD3BE", 0.6, 0.3, 0.5, 0, 0), "breast_fat": ("#EFC873", 0.6, 0.3, 0.1, 1, 0),
    "lobe": ("#D98379", 0.6, 0.4, 0.2, 1, 0), "duct": ("#EBC8A8", 0.6, 0.2, 0, 0, 0.4), "ear": ("#D39A77", 0.35, 0.35, 0.1, 0, 0),
    "drum": ("#E6C6B4", 0.8, 0.2, 0.4, 0, 0.2), "canal": ("#AFC6DD", 0.7, 0.1, 0, 0, 0), "cochlea": ("#E0B264", 0.6, 0.2, 0, 0, 0),
    "bone": ("#EADFC6", 0.25, 0.42, 0, 0, 0.25), "white": ("#F6F1EA", 1, 0.1, 0.18, 0, 0), "iris": ("#6B3F22", 1, 0.3, 0, 0, 0), "pupil": ("#0E0A0A", 1, 0, 0, 0, 0),
    "deep": ("#C48F86", 0.7, 0.5, 0.35, 0, 0.1), "valve": ("#EFDCC3", 0.85, 0.2, 0.05, 0, 0.4), "omentum": ("#E9BC5C", 0.8, 0.35, 0.35, 0.7, 0), "lining": ("#D9807C", 0.95, 0.3, 0.45, 0, 0),
    "node": ("#A9BD82", 0.65, 0.4, 0.25, 0.4, 0), "lymph": ("#8DBB9C", 0.75, 0.2, 0.1, 0, 0.3), "skin": ("#C98F6C", 0.3, 0.6, 0, 0.12, 0), "true_skin": ("#DE9C88", 0.6, 0.45, 0.4, 0, 0.3),
    "fat": ("#EFCB6A", 0.75, 0.3, 0.12, 0.9, 0), "hair": ("#2C1D16", 0.6, 0.2, 0, 0, 1), "nail": ("#EBC6BC", 1, 0.08, 0, 0, 0.35), "marrow": ("#8E2F30", 0.85, 0.7, 0.3, 0.5, 0),
    "ligament": ("#E4D6B8", 0.5, 0.2, 0, 0, 1), "sweat": ("#B9CBD8", 0.7, 0.2, 0, 0, 0.2), "resting": ("#E4DEDA", 0.5, 0.15, 0, 0, 0),
}  # fmt: skip
DRAWN = {"nerve": "#F3C64B", "stem": "#F6D67E", "artery": "#F27F7B", "vein": "#8F97EA"}  # the stronger colours of drawn.py for thin lines
NAMES = [*TISSUE, *DRAWN]
SOFT, TRUE = np.array([linear(h) for h in (*TISSUE.values(), *DRAWN.values())]), np.array([linear(REAL[k][0]) for k in NAMES])
LOOK = np.array([REAL[k][1:] for k in NAMES], float)


def far(c: np.ndarray) -> np.ndarray:
    """How far each painted colour is from the colour of each tissue."""
    return np.linalg.norm(np.sqrt(c)[:, None] - np.sqrt(SOFT)[None], axis=2)


def tissue(c: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """The true colour and look for painted colours. Between two tissues, both."""
    d = far(c)
    k = np.argsort(d, 1)[:, :2]
    w = 1 / (np.take_along_axis(d, k, 1) + 0.004) ** 4
    w /= w.sum(1, keepdims=True)
    return (TRUE[k] * w[..., None]).sum(1), (LOOK[k] * w[..., None]).sum(1)


def tone(name: str, n: int) -> tuple[np.ndarray, np.ndarray]:
    return np.repeat(linear(REAL[name][0])[None], n, 0), np.repeat(np.array(REAL[name][1:], float)[None], n, 0)
