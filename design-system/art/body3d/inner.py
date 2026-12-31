"""Small and inner parts that the two atlases do hold: glands, lobes and chambers of the brain, valves, ducts, appendix, the vessels of the womb,
the ligaments of the knee. They lie inside larger parts, so most of them only show when someone asks for them.

rest.py calls it. Everything lies in the measured man's space. A maker gives: key, (plain name, medical name, layer, net, how), and `how` says
`pair` (his left one, the right one is its mirror image), `hidden` (only shown when asked for), `her` or `his`.
"""

import re

import clay3d as clay
import numpy as np
from clay3d import linear, ramp
from layers import ways
from organs import TISSUE, Made, Man, boxed, brain, dots, ears, her_pelvis, merged, simple
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree
from sources import Glb

# At the end of the brain's list the names have slipped by one or more places. Told by where the pieces lie and how large they are.
RENAMED = {
    "optic_radiation": "posteroventral_putamen", "posteroventral_putamen": "paracingulate_gyrus", "atrium_of_lateral_ventricle": "rostral_gyrus", "paracingulate_gyrus": "frontomarginal_gyrus",
    "rostral_gyrus": "frontal_pole", "frontomarginal_gyrus": "perirhinal_gyrus", "frontal_pole": "optic_radiation", "perirhinal_gyrus_rostral_part_of_FuGt": "atrium_of_lateral_ventricle",
}  # fmt: skip
# Shown on the whole brain, the rest of it pale. The measured man's brain is cut into these regions already.
OUTSIDE = {
    "front_lobe": ("Front lobe of the brain", "Frontal lobe", "(frontal|precentral|orbital) gyrus", "brain"),
    "top_lobe": ("Top lobe of the brain", "Parietal lobe", "(postcentral|angular|supramarginal) gyrus|parietal lobule", "brain"),
    "side_lobe": ("Side lobe of the brain", "Temporal lobe", "(temporal|fusiform|parahippocampal) gyrus", "brain"),
    "back_lobe": ("Back lobe of the brain", "Occipital lobe", "^(left|right) occipital lobe", "brain"),
    "cerebellum": ("Little brain", "Cerebellum", "^cerebellum$", "cerebellum"),
}  # fmt: skip
INSIDE = {
    "belt": ("Belt fold of the brain", "Cingulate gyrus", "cingulate_gyrus", "brain", "turn=62"),
    "island": ("Island of the brain", "Insula", "insular_gyri_L|limen_insula_L", "brain", "pair"),
    "stem": ("Brain stem", "Midbrain, pons, medulla oblongata", "pons|medulla_oblongata_[LR]|cerebral_peduncle|colliculus|inferior_olive|pretectal|midbrain_tegmentum|pontine", "stem", ""),
    "bridge": ("Bridge between the brain halves", "Corpus callosum", "corpus_callosum", "white", "turn=62"),
    "chambers": ("Chambers of the brain", "Ventricles", "ventricle|cerebral_aqueduct", "canal", "turn=40"),
    "thalamus": ("Relay centre of the brain", "Thalamus", "of_thalamus|Allen_thalamus|ventral_posterior|geniculate", "deep", ""),
    "hypothalamus": ("Control centre of the brain", "Hypothalamus", "Allen_hypothalamus|HTH_", "deep", ""),
    "hippocampus": ("Memory centre of the brain", "Hippocampus", "_of_hippocampus_L", "deep", "pair"),
    "amygdala": ("Alarm centre of the brain", "Amygdala", "amygdaloid_complex_L|anterior_amygdaloid_area_L|Allen_lateral_nucleus_L|(basal|cortical)_nucleus_L", "deep", "pair"),
    "ganglia": ("Movement centres of the brain", "Basal ganglia", "of_caudate|_putamen|globus_pallidus|accumbens", "deep", ""),
}  # fmt: skip


def plain_net(v: np.ndarray, f: np.ndarray, colour: str) -> Made:
    m = Made.__new__(Made)
    m.v, m.f, m.n, m.c = v, f, ways(v, f), np.repeat(linear(TISSUE[colour])[None], len(v), 0)
    return m


def raw(v: np.ndarray, f: np.ndarray, colour: str, many: int) -> Made:
    """A measured net as it is, only lighter."""
    _, first, same = np.unique(np.round(v / 1e-5).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    v, f = v[first], same.ravel()[f]
    f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
    if len(f) > many:
        v, f = clay.fewer(v, f, many)
    return plain_net(v, f, colour)


def cut(m: Made, stay: np.ndarray) -> Made:
    """Only the triangles that stay."""
    used, back = np.unique(m.f[stay], return_inverse=True)
    out = Made.__new__(Made)
    out.v, out.f, out.n, out.c = m.v[used], back.reshape(-1, 3), m.n[used], m.c[used]
    return out


def brain_parts(b: Man) -> dict:
    g = Glb(b.src / "hra" / "f-brain.glb")
    nodes = [(i, x["name"]) for i, x in enumerate(g.nodes) if "mesh" in x and x["name"].startswith("Allen")]
    net = {i: g.mesh(i) for i, _ in nodes}
    his = b.get("gyrus|lobule|^occipital lobe|cerebellum|medulla oblongata|^pons$")[0]
    outer = "gyrus|lobe|pole|cuneus|cerebell|vermis|medulla|pons|cortex|supraparietal"
    hers = np.concatenate([net[i][0] for i, n in nodes if re.search(outer, n)]).astype(float)
    to, out = boxed(hers, his), {}
    nodes = [(i, f"Allen_{RENAMED.get(n[6:-2], n[6:-2])}{n[-2:]}") for i, n in nodes]

    def get(words: str):
        vs, fs, seen = [], [], 0
        for i, n in nodes:
            if re.search(words, n):
                vs.append(to(net[i][0].astype(float))), fs.append(net[i][1] + seen)
                seen += len(vs[-1])
        assert vs, words
        return np.concatenate(vs), np.concatenate(fs)

    for k, (plain, latin, words, colour, how) in INSIDE.items():
        out[k] = (plain, latin, "organs", simple(get(words), colour, 5000, 0.0004 if how == "pair" else 0.0006, 0.0002, 1.1, 0.002), how + " hidden")
    m = out["ganglia"][3]
    piece = connected_components(coo_matrix((np.ones(m.f.size), (m.f.ravel(), np.roll(m.f, 1, 1).ravel())), shape=(len(m.v),) * 2), directed=False)[1]
    out["ganglia"] = (*out["ganglia"][:3], cut(m, (np.bincount(piece) > 0.1 * len(m.v))[piece[m.f[:, 0]]]), " hidden")
    whole = brain(b)["brain"]
    trees = {k: cKDTree(dots(b.get(x[2], "arter|vein|vermis of"), 0.002)) for k, x in OUTSIDE.items()} | {"": cKDTree(dots(b.get("cingulate gyrus|^pons$|^medulla|^midbrain|insula", "arter|vein"), 0.002))}
    far = np.stack([t.query(whole.v)[0] for t in trees.values()], 1)
    for i, (k, (plain, latin, _, colour)) in enumerate(OUTSIDE.items()):
        m = Made.__new__(Made)
        near = ramp(-0.0006, 0.0006, np.delete(far, i, 1).min(1) - far[:, i])[:, None]
        m.v, m.f, m.n, m.c = whole.v, whole.f, whole.n, linear(TISSUE[colour]) * near + linear(TISSUE["resting"]) * (1 - near)
        out[k] = (plain, latin, "organs", m, "hidden turn=125" if k == "back_lobe" else "hidden turn=62")
    return out


def laid(a: np.ndarray, b: np.ndarray, turns: int = 60):
    """Lays the points `a` on the points `b`: turned, sized and moved as a whole."""
    s, r, t = np.sqrt(b.var(0).sum() / a.var(0).sum()), np.eye(3), None
    t, tree = b.mean(0) - s * a.mean(0), cKDTree(b)
    for _ in range(turns):
        x = s * a @ r.T + t
        d, j = tree.query(x)
        w = d <= np.quantile(d, 0.85)
        p, q = a[w], b[j[w]]
        mp, mq = p.mean(0), q.mean(0)
        u, g, vt = np.linalg.svd((p - mp).T @ (q - mq))
        keep = np.array([1, 1, np.sign(np.linalg.det(u @ vt))])
        r = (u @ np.diag(keep) @ vt).T
        s = (g * keep).sum() / ((p - mp) ** 2).sum()
        t = mq - s * r @ mp
    print("    laid on, mm off:", (1000 * np.median(tree.query(s * a @ r.T + t)[0])).round(1), "size", s.round(3))
    return lambda p: s * p @ r.T + t


def knee(b: Man) -> dict:
    """Ligaments and the two cushions of the left knee. Both atlases have the bones, so the bones say where they go."""
    near = lambda v, mid, room: v[np.abs(v[:, 1] - mid) < room]
    fe, ti = b.get("^left femur$")[0], b.get("^left tibia$")[0]
    fe2, ti2 = b.atlas("f", "femur_L$")[0], b.atlas("f", "tibia_L$")[0]
    his = np.concatenate([near(fe, fe[:, 1].min(), 0.075), near(ti, ti[:, 1].max(), 0.075)])
    hers = np.concatenate([near(fe2, fe2[:, 1].min(), 0.070), near(ti2, ti2[:, 1].max(), 0.070)])
    pick = np.random.default_rng(1)
    to = laid(hers[pick.permutation(len(hers))[:6000]], his[pick.permutation(len(his))[:6000]])

    def get(words: str):
        v, f = b.atlas("f", words)
        return to(v), f

    bands = simple(get("cruciate_ligament_of_knee_L|left_tibial_collateral|fibular_collateral_ligament_L|anterolateral_ligament_of_knee_L|patellar_ligament_L"), "tendon", 6000, 0.0007, 0.0002, 0.9)
    cushion = simple(get("meniscus_L$"), "cartilage", 3500, 0.0006, 0.0002, 0.9)
    return {
        "knee_bands": ("Knee ligaments", "Cruciate, collateral and patellar ligaments", "bones", bands, "pair"),
        "knee_cushions": ("Knee cushions", "Menisci", "bones", cushion, "pair"),
    }


def womb_vessels(b: Man) -> dict:
    to, out = her_pelvis(b), {}
    for s in ("left", "right"):
        for word, latin, tone in (("artery", "Uterine artery", "artery"), ("vein", "Uterine vein", "vein")):
            v, f = b.atlas("f", f"{s}_uterine_{word}$")
            out[f"womb_{word}_{s[0]}"] = (f"Womb {word}", latin, "vessels", simple((to(v), f), tone, 2600, 0.0005, 0.0003, 0.7), f"her {s}")
    v, f = b.atlas("f", "broad_ligament$|round_ligament|uterosacral|cardinal_ligament|suspensory_ligament_of_ovary|ovarian_ligament")
    out["womb_bands"] = ("Ligaments of the womb", "Broad, round, cardinal and uterosacral ligaments", "organs", raw(to(v), f, "band", 9000), "her hidden")
    return out


def her_parts(b: Man) -> dict:
    to = her_pelvis(b)

    def get(*names: str):
        v, f = b.atlas("f", *names)
        return to(v), f

    womb, neck = get("body_of_uterus|fundus_of_uterus|cornua|wall_of_uterus|lower_uterine"), get("VH_F_cervix|cervicovaginal")
    space = clay.block(np.concatenate([womb[0], neck[0]]), 0.0008, 0.010)
    body = Made(clay.join([clay.form(*womb, 0.0008, 0.0003, 1.3, space, 0.004), clay.form(*neck, 0.0008, 0.0003, 1.2, space, 0.004)]), 9000, [(dots(womb), "womb"), (dots(neck), "cervix")], 0.002)
    left = lambda v, f: (v, f[v[f].mean(1)[:, 0] > 0])
    tubes = merged(simple(left(*get("ampulla_of_uterine|isthmus_of_fallopian|infundibulum")), "tube", 3600, 0.0005, 0.0006, 0.9, 0.002), simple(left(*get("fibria")), "tube", 3600, 0.0003, 0.0002, 0.7))
    return {
        "womb": ("Womb", "Uterus and cervix", "organs", body, "her hidden"),
        "tubes": ("Egg tube", "Uterine tube", "organs", tubes, "her pair hidden"),
        "ovaries": ("Ovary", "Ovary", "organs", simple(get("VH_F_left_ovary"), "ovary", 2600, 0.0004, 0.0003, 1.4), "her pair hidden"),
        "birth": ("Birth canal", "Vagina", "organs", simple(get("VH_F_vagina$"), "vagina", 3500, 0.0008, 0.0003, 1.2, 0.003), "her hidden"),
    }


def his_parts(b: Man) -> dict:
    fine = lambda words, colour, many, no=r"$^": simple(b.get(words, no), colour, many, 0.0006, 0.0003, 1.0, 0.002)
    return {
        "prostate": ("Prostate", "Prostate", "organs", fine("^prostate$", "prostate", 3500), "his hidden"),
        "seed_glands": ("Seed glands", "Seminal vesicles", "organs", fine("seminal vesicle$", "vesicle", 3500), "his hidden"),
        "seed_ducts": ("Seed ducts", "Deferent ducts", "organs", fine("deferent duct$", "duct", 5000), "his hidden"),
        "outlet_m": ("Urine outlet", "Urethra", "organs", merged(fine("^urethra$", "bladder", 2400), simple(b.get("^urinary bladder$"), "resting", 2400, 0.0011, 0.0, 1.3, 0.003)), "his hidden turn=60 file=organs_urine_outlet_his"),
        "seed_stores": ("Seed store", "Epididymis", "organs", fine("left epididymis$", "vesicle", 2600), "his pair hidden"),
    }


def belly(b: Man) -> dict:
    fine = lambda words, colour, many, step=0.0008, no=r"$^", close=0.0: simple(b.get(words, no), colour, many, step, 0.0003, 1.0, close)
    ducts = b.get("hepatic duct|cystic duct|bile duct|hepatic biliary tree|duct of caudate", "arter|vein")
    return {
        "duodenum": ("First part of the small bowel", "Duodenum", "organs", fine("^duodenum$", "duodenum", 6000, close=0.003), "hidden"),
        "appendix": ("Appendix", "Vermiform appendix", "organs", fine("^appendix$", "appendix", 2600, 0.0006), "hidden"),
        "rectum": ("Back passage", "Rectum and anal canal", "organs", fine("^rectum$", "large", 5000, close=0.003), "hidden"),
        "bile_ducts": ("Bile ducts", "Biliary tree", "organs", simple(ducts, "bile", 7000, 0.0007, 0.0007, 0.8, islands=False), "hidden"),
    }


def small(b: Man) -> dict:
    fine = lambda words, colour, many, step=0.0004, no=r"$^": simple(b.get(words, no), colour, many, step, 0.0002, 1.0, 0.001)
    return {
        "pituitary": ("Pituitary gland", "Hypophysis", "organs", fine("^pituitary gland$", "gland", 2600), "hidden"),
        "pineal": ("Sleep gland", "Pineal gland", "organs", fine("^pineal body$", "gland", 2000), "hidden"),
        "valves": ("Heart valves", "Aortic, pulmonary, mitral and tricuspid valves", "organs", raw(*b.get("(cusp|leaflet) of .*valve"), "valve", 9000), "hidden"),
    }


def ear_parts(b: Man) -> dict:
    """The ears of organs.py taken apart again: by the colour of each piece."""
    m, out = ears(b)["ears"], {}
    kind = np.stack([np.abs(m.c - linear(TISSUE[c])).sum(1) for c in ("ear", "drum", "bone", "canal", "cochlea")], 1).argmin(1)
    left = m.v[m.f].mean(1)[:, 0] > 0
    for k, plain, latin, which in (("inner_ear", "Inner ear", "Cochlea and semicircular canals", (3, 4)),):
        out[k] = (plain, latin, "organs", cut(m, left & np.isin(kind[m.f[:, 0]], which)), "pair hidden ours")
    return out


MEASURED = (brain_parts, knee, womb_vessels, her_parts, his_parts, belly, small, ear_parts)
