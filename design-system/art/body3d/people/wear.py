"""Lays the net of Anny into the drawn figure: joints and fingers first, then the skin. carry.py brings the inside along with this net.

    python -I wear.py <work> f|m        writes <work>/person_<f|m>.npz

Never use Anny's part named "smplx": that one is not for commercial use.
"""

import json
import sys
from pathlib import Path

import anny
import numpy as np
import roma
import torch
from anny.face_segmentation import get_face_segmentation_mask
from scipy.sparse import coo_matrix
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from rays import normals  # noqa: E402

BOTH = {"proportions": 0.75, "age": 0.6, "weight": 0.47, "african": 0.12, "asian": 0.33, "caucasian": 0.55}
WHO = {
    "f": {"gender": 1.0, "height": 0.5, "muscle": 0.45, "cupsize": 0.35, "firmness": 0.7, **BOTH},
    "m": {"gender": 0.0, "height": 0.42, "muscle": 0.5, "cupsize": 0.5, "firmness": 0.5, **BOTH},
}
EYES = {"eye-scale-incr": 1.0, "eye-height1-incr": 0.35, "eye-height2-incr": 0.45, "eye-height3-incr": 0.35}
HEAD = {"head-fat-incr": 0.25, "neck-scale-horiz-incr": -0.2, "head-scale-vert-incr": 0.35, "head-scale-horiz-incr": 0.55, "head-scale-depth-incr": 0.35}
GROUPS = "body head eye_cavity.R eye_cavity.L mouth_cavity eye_front.L eye_back.L eye_front.R eye_back.R tongue hand.L hand.R foot.L foot.R".split()
TIPS = {"tip1": "finger1-3", "tip2": "finger2-3", "tip3": "finger3-3", "tip4": "finger4-3", "tip5": "finger5-3", "toe1": "toe1-2"}
BENDS = ("root", "upperarm01", "lowerarm01", "wrist", "finger", "metacarpal", "clavicle", "upperleg01", "lowerleg01", "foot", "spine", "neck", "head")
T = torch.float64


def start(sex, bend):
    """Anny in the pose of the measured man: net, which face belongs to what, bones, and which bones move a point."""
    m = anny.create_fullbody_model(all_phenotypes=True, local_changes="all")
    kind = m.template_vertices.dtype
    one = lambda d: {k: torch.tensor([x], dtype=kind) for k, x in d.items()}  # noqa: E731
    more = {**{f"{s}-{k}": x for k, x in EYES.items() for s in "lr"}, **HEAD}
    o = m(pose_parameters=torch.tensor(bend, dtype=kind), phenotype_kwargs=one(WHO[sex]), local_changes_kwargs=one(more), return_bone_ends=True)
    v, bones = (o[k][0].detach().numpy().astype(float) for k in ("vertices", "bone_heads"))
    f, floor = m.faces.numpy(), v[:, 2].min()
    turn = lambda p: np.c_[p[:, 0], p[:, 2] - floor, -p[:, 1]]  # noqa: E731
    part = np.zeros(len(f), int)
    for i, name in enumerate(GROUPS):
        part[np.asarray(get_face_segmentation_mask(m, [name]))] = i
    return turn(v), f, part, turn(bones), list(m.bone_labels), m.bone_parents, m.vertex_bone_indices.numpy(), m.vertex_bone_weights.numpy().astype(float)


def limb(name):
    """Bones that grow and bend together."""
    n = name.split(".")[0]
    kinds = {"finger1": "thumb", "finger": "finger", "metacarpal": "hand", "wrist": "hand", "toe": "foot", "pelvis": "spine", "root": "spine", "clavicle": "shoulder", "breast": "spine"}
    kinds |= {k: k for k in ("lowerarm", "upperarm", "upperleg", "lowerleg", "foot", "neck", "spine", "shoulder")}
    return next((g for k, g in kinds.items() if n.startswith(k)), "head")


class Doll:
    """The net with bones that can turn, and limbs that can become longer and wider."""

    def __init__(self, V, J, labels, parents, which, much):
        self.up = parents
        limbs = [limb(x) for x in labels]
        names = sorted(set(limbs))
        self.of = torch.tensor([names.index(x) for x in limbs])
        self.free = {b: k for k, b in enumerate(i for i, x in enumerate(labels) if x.startswith(BENDS))}
        self.order = []
        while len(self.order) < len(labels):
            self.order += [i for i in range(len(labels)) if i not in self.order and (parents[i] < 0 or parents[i] in self.order)]
        along = np.zeros((len(labels), 3))
        for i in range(len(labels)):
            kids = [j for j in range(len(labels)) if parents[j] == i]
            kids = [j for j in kids if limbs[j] == limbs[i]] or kids
            along[i] = J[kids[0]] - J[i] if kids else J[i] - J[parents[i]]
        self.along = torch.tensor(along / np.maximum(np.linalg.norm(along, axis=1, keepdims=True), 1e-9))
        self.J, self.V, self.which = torch.tensor(J), torch.tensor(V), torch.tensor(which)
        self.much = torch.tensor(much / much.sum(1, keepdims=True))
        zeros = lambda *n: torch.zeros(*n, dtype=T, requires_grad=True)  # noqa: E731
        self.turn, self.long, self.wide, self.place = zeros(len(self.free), 3), zeros(len(names)), zeros(len(names)), zeros(3)

    def pose(self):
        turns, s, q, one = roma.rotvec_to_rotmat(self.turn), self.long.exp()[self.of], self.wide.exp()[self.of], torch.eye(3, dtype=T)
        size = s[:, None, None] * (q[:, None, None] * one + (1 - q)[:, None, None] * self.along[:, :, None] * self.along[:, None, :])
        R, P = [None] * len(self.J), [None] * len(self.J)
        for i in self.order:
            r, p = turns[self.free[i]] if i in self.free else one, self.up[i]
            if p < 0:
                R[i], P[i] = r, self.J[i] * s[i] + self.place
            else:
                R[i], P[i] = R[p] @ r, P[p] + R[p] @ (size[p] @ (self.J[i] - self.J[p]))
        R, P = torch.stack(R), torch.stack(P)
        x = torch.einsum("vkij,vkj->vki", (R @ size)[self.which], self.V[:, None] - self.J[self.which]) + P[self.which]
        return (x * self.much[..., None]).sum(1), P


def other_hand(skin, wrist, inner):
    """Marks stand on the left hand only. The mirrored left hand is laid on the right one: gives that turn and place."""
    hand = lambda s: skin[(np.linalg.norm(skin - wrist * [s, 1, 1], axis=1) < 0.19) & (skin[:, 1] < wrist[1] + 0.01) & (s * skin[:, 0] > inner)]  # noqa: E731
    a, b = hand(1) * [-1, 1, 1], hand(-1)
    a, tree, R, t = a[:: max(1, len(a) // 6000)], cKDTree(b), np.eye(3), np.zeros(3)
    for _ in range(60):
        far, j = tree.query(a @ R.T + t)
        ok = far < np.quantile(far, 0.9)
        p, q = a[ok], b[j[ok]]
        u, _, vt = np.linalg.svd((p - p.mean(0)).T @ (q - q.mean(0)))
        R = (u @ np.diag([1, 1, np.sign(np.linalg.det(u @ vt))]) @ vt).T
        t = q.mean(0) - R @ p.mean(0)
    return lambda p: R @ (p * [-1, 1, 1]) + t


def near(tree, ways_out, x, n, many):
    """The nearest point of the drawn skin that looks the same way."""
    far, j = tree.query(x, k=many)
    far = np.where((ways_out[j] * n[:, None]).sum(2) > 0.5, far, 9)
    return far.min(1), j[np.arange(len(j)), far.argmin(1)]


def wear(work, sex, rounds=520):
    L, z = json.loads((HERE / "marks.json").read_text())[sex], np.load(work / f"{sex}_mesh.npz")
    skin, out, S, off = z["v"].astype(float), normals(z["v"].astype(float), z["f"]), float(z["scale"]), z["off"]
    metres = lambda p, s=0: np.array([L["mid"] + s * (p[0] - L["mid"]) if s else p[0], p[1], p[2]]) * S + off  # noqa: E731
    V, F, part, J, labels, parents, which, much = start(sex, np.load(work / "fit.npz")["pose"])
    doll = Doll(V, J, labels, parents, which, much)
    # where the joints go
    joints = [(labels.index(k + e), metres(p, s)) for k, p in L["joints"].items() for e, s in ([("", 0)] if k in ("head", "neck01") else [(".L", 1), (".R", -1)])]
    right = other_hand(skin, np.array(L["hand"]["wrist"]) / 100, L["hand_x"])
    both = lambda d: {k + e: way(np.array(p) / 100) for k, p in d.items() for e, way in ((".L", lambda p: p), (".R", right))}  # noqa: E731
    fingers = [(labels.index(k), p) for k, p in both(L["hand"]).items()]
    # and the points of the net that have a name
    head = np.unique(F[part == 1])
    H, line = V[head], np.abs(V[head][:, 0])
    nose = head[line < 0.006][H[line < 0.006][:, 2].argmax()]
    front = (line < 0.004) & (H[:, 2] > V[nose, 2] - 0.045)
    eyes = sorted((np.unique(F[part == k]) for k in (5, 7)), key=lambda e: -V[e, 0].mean())
    named = {"nose": [nose], "crown": [head[H[:, 1].argmax()]], "chin": [head[front][H[front][:, 1].argmin()]], "eye.L": eyes[0], "eye.R": eyes[1]}
    owner = which[np.arange(len(V)), much.argmax(1)]
    for tip, bone in TIPS.items():
        for e in (".L", ".R"):
            own = np.where(owner == labels.index(bone + e))[0]
            far = np.linalg.norm(V[own] - J[labels.index(bone + e)], axis=1)
            named[tip + e] = own[far > np.quantile(far, 0.9)]
    points = [(named[k + e], metres(p, s)) for k, p in L["points"].items() for e, s in ([(".L", 1), (".R", -1)] if k + ".L" in named else [("", 0)])]
    tips = [(named[k], p) for k, p in both(L["tips"]).items()]

    ids, goal = torch.tensor([i for i, _ in joints]), torch.tensor(np.array([p for _, p in joints]))
    ids2, goal2 = torch.tensor([i for i, _ in fingers]), torch.tensor(np.array([p for _, p in fingers]))
    apart = lambda x, many: torch.stack([((x[torch.tensor(np.asarray(k))].mean(0) - torch.tensor(p)) ** 2).sum() for k, p in many]).mean()  # noqa: E731
    outside = np.isin(np.arange(len(V)), np.unique(F[np.isin(part, [0, 1, 10, 11, 12, 13])]))
    use, hair, tree, t = np.where(outside)[0], metres([0, L["brow"], 0])[1], cKDTree(skin), np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]])
    step = torch.optim.Adam([{"params": [doll.turn], "lr": 0.02}, {"params": [doll.long, doll.wide], "lr": 0.01}, {"params": [doll.place], "lr": 0.004}])
    with torch.no_grad():
        doll.place += goal.mean(0) - doll.pose()[1][ids].mean(0)
    for i in range(rounds):
        x, P = doll.pose()
        late = i >= 200
        loss = (10 if late else 40) * ((P[ids] - goal) ** 2).sum(1).mean() + (15 if late else 30) * apart(x, points)
        loss = loss + 0.002 * (doll.turn**2).sum() + 0.02 * (doll.wide**2).sum() + 0.004 * (doll.long**2).sum()
        loss = loss + 60 * (((P[ids2] - goal2) ** 2).sum(1).mean() + apart(x, tips))
        if late:
            if i % 8 == 0:
                now = x.detach().numpy()
                far, j = near(tree, out, now[use], normals(now, t)[use], 8)
                ok = (far < 0.05) & (now[use][:, 1] <= hair)
                a, to, way = torch.tensor(use[ok]), torch.tensor(skin[j[ok]]), torch.tensor(out[j[ok]])
            e = x[a] - to
            loss = loss + 100 * ((e * way).sum(1) ** 2).mean() + 8 * (e**2).sum(1).mean()
        step.zero_grad()
        loss.backward()
        step.step()
    x, P = (q.detach().numpy() for q in doll.pose())
    print(sex, "joints", round(1000 * np.linalg.norm(P[ids] - goal.numpy(), axis=1).mean(), 1), "mm off, fingers", round(1000 * np.linalg.norm(P[ids2] - goal2.numpy(), axis=1).mean(), 1))

    # The last millimetres: point by point, neighbours together. Hands and head keep the pose.
    posed = x.copy()
    e = np.concatenate([F[:, [k, (k + 1) % 4]] for k in range(4)])
    link = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(V),) * 2).tocsr()
    link = ((link + link.T) > 0).astype(float)
    many = np.maximum(np.asarray(link.sum(1)), 1)
    for r in range(14):
        n = normals(x, t)
        far, j = near(tree, out, x, n, 12)
        w = ((far < 0.035) & outside & (x[:, 1] < hair)).astype(float)[:, None]
        move = skin[j] - x
        move = 0.7 * (move * n).sum(1, keepdims=True) * n + 0.3 * move
        u, c = move * w, w
        for _ in range(max(4, 26 - 3 * r)):
            u, c = 0.5 * u + 0.5 * (link @ u) / many, 0.5 * c + 0.5 * (link @ c) / many
        x = x + u / np.maximum(c, 0.2) * (c > 0.05)
    keep = np.unique(F[np.isin(part, np.arange(1, 12))])
    stay = np.clip(1 - cKDTree(posed[keep]).query(posed)[0] / 0.075, 0, 1)[:, None]
    stay = stay * stay * (3 - 2 * stay)
    x = x * (1 - stay) + posed * stay
    print(sex, "skin off by", np.round(1000 * np.quantile(tree.query(x[use])[0], [0.5, 0.9, 0.99]), 1), "mm (half, 90 and 99 of 100 points)", flush=True)
    rim = x[np.intersect1d(F[part == 4], F[part == 1])]
    np.savez(work / f"person_{sex}.npz", net_v=x, net_f=F, net_part=part, bones=P, labels=np.array(labels), rim=rim)


if __name__ == "__main__":
    for who in sys.argv[2:]:
        wear(Path(sys.argv[1]), who)
