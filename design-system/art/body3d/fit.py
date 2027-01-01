"""Lays the net of Anny (Naver Labs) onto the measured man: his pose, his build, then every point onto his skin.

    python -I fit.py <work>

Reads man.npz, which pieces.py wrote, and writes <work>/fit.npz: the pose, the net on his skin, and its bones. carry.py goes from there to the
two figures, people/wear.py begins with the same pose.
"""

import json
import sys
from pathlib import Path

import anny
import numpy as np
import roma
import torch
from anny.face_segmentation import get_face_segmentation_mask
from scipy.spatial import cKDTree

T = torch.float64
FINGERS = ("thumb", "index finger", "middle finger", "ring finger", "little finger")
TOES = ("big toe", "second toe", "third toe", "fourth toe", "little toe")
BENDS = ("upperarm", "lowerarm", "wrist", "finger", "metacarpal", "clavicle", "shoulder", "upperleg", "lowerleg", "foot", "toe", "spine", "neck", "head", "pelvis")
STIFF = ("upperleg02", "lowerleg", "upperarm02", "spine", "pelvis", "toe")
INNER = ("eye_cavity.R", "eye_cavity.L", "mouth_cavity", "eye_front.L", "eye_back.L", "eye_front.R", "eye_back.R", "tongue")
ANCESTRY = {"african": 0.1, "asian": 0.8, "caucasian": 0.1}


def turned(p: np.ndarray) -> np.ndarray:
    """Into the axes of Anny: z up, the front to -y."""
    return np.c_[p[:, 0], -p[:, 2], p[:, 1]]


def ways(v: np.ndarray, f: np.ndarray) -> np.ndarray:
    a = v[f]
    q = np.cross(a[:, 2] - a[:, 0], a[:, -1] - a[:, 1]) if f.shape[1] == 4 else np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0])
    n = np.zeros_like(v)
    for i in range(f.shape[1]):
        np.add.at(n, f[:, i], q)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


class Measured:
    """The skin of the man and the places of his joints."""

    def __init__(self, work: Path) -> None:
        d, about = np.load(work / "man.npz"), json.loads((work / "man.json").read_text())
        self.v, self.f, self.k = d["v"].astype(float), d["f"], d["k"]
        self.at = {a["name"].lower(): i for i, a in enumerate(about)}

    def piece(self, name: str) -> np.ndarray:
        return self.v[np.unique(self.f[self.k == self.at[name]])]

    def end(self, name: str, top: bool, share: float = 0.06) -> np.ndarray:
        p = self.piece(name)
        y = p[:, 1]
        return p[y > y.max() - share * np.ptp(y)].mean(0) if top else p[y < y.min() + share * np.ptp(y)].mean(0)

    def near_end(self, name: str, parent: np.ndarray) -> np.ndarray:
        """The end of a finger bone or a toe bone that is nearer to the hand or the foot."""
        p = self.piece(name)
        c = p.mean(0)
        t = (p - c) @ np.linalg.svd(p - c, full_matrices=False)[2][0]
        return min((p[t < np.quantile(t, 0.08)].mean(0), p[t > np.quantile(t, 0.92)].mean(0)), key=lambda x: np.linalg.norm(x - parent))

    def joints(self) -> dict[str, np.ndarray]:
        out = {}
        for s, w in (("L", "left"), ("R", "right")):
            thigh = self.piece(f"{w} femur")
            side = np.abs(thigh[:, 0])
            out[f"upperarm01.{s}"], out[f"lowerarm01.{s}"] = self.end(f"{w} humerus", True), self.end(f"{w} humerus", False)
            out[f"wrist.{s}"], out[f"foot.{s}"] = self.end(f"{w} radius", False), self.end(f"{w} tibia", False, 0.05)
            out[f"upperleg01.{s}"] = thigh[(thigh[:, 1] > thigh[:, 1].max() - 0.055) & (side < side.min() + 0.045)].mean(0)
            out[f"lowerleg01.{s}"] = self.end(f"{w} femur", False, 0.05)
            for names, bone, parent in ((FINGERS, "finger", "wrist"), (TOES, "toe", "foot")):
                for i, name in enumerate(names, 1):
                    ends = ("proximal", "distal") if i == 1 or bone == "toe" else ("proximal", "middle", "distal")
                    for end in ends:
                        joint = {"proximal": 2 if i == 1 and bone == "finger" else 1, "middle": 2, "distal": 2 if i == 1 and bone == "toe" else 3}[end]
                        if (piece := f"{end} phalanx of {w} {name}") in self.at:
                            out[f"{bone}{i}-{joint}.{s}"] = self.near_end(piece, out[f"{parent}.{s}"])
        return out


def fit(work: Path, rounds: int = 260) -> None:
    man = Measured(work)
    skin = man.f[man.k == man.at["skin"]]
    used, back = np.unique(skin, return_inverse=True)
    place = turned(man.v[used])
    way = ways(place, back.reshape(-1, 3))
    some = np.random.default_rng(1).permutation(len(place))[:60000]
    place, way = place[some], way[some]
    tree = cKDTree(place)

    model = anny.create_fullbody_model(all_phenotypes=True).to(T)
    labels, faces = model.bone_labels, model.faces.numpy()
    inner = np.zeros(len(model.template_vertices), bool)
    inner[np.unique(faces[np.asarray(get_face_segmentation_mask(model, list(INNER)))])] = True
    outside = np.where(~inner)[0]

    joints = man.joints()
    ids = torch.tensor([labels.index(k) for k in joints])
    goal = torch.tensor(turned(np.array(list(joints.values()))), dtype=T)
    weight = torch.tensor([1.0 if "finger" in k else 2.0 for k in joints], dtype=T)[:, None]
    free = [i for i, b in enumerate(labels) if b.startswith(BENDS)]
    stiff = [i for i, b in enumerate(free) if labels[b].startswith(STIFF)]
    bend = torch.zeros(len(free), 3, dtype=T, requires_grad=True)
    move = torch.zeros(3, dtype=T, requires_grad=True)
    build = torch.tensor([0.55, 0.5, 0.45, 0.5], dtype=T, requires_grad=True)

    def posed() -> tuple[torch.Tensor, torch.Tensor, torch.Tensor]:
        pose = torch.eye(4, dtype=T).repeat(1, len(labels), 1, 1)
        pose[0, free, :3, :3] = roma.rotvec_to_rotmat(bend)
        who = dict(zip(("muscle", "weight", "height", "proportions"), (build[i : i + 1].clamp(0, 1) for i in range(4))))
        who |= {k: torch.tensor([x], dtype=T) for k, x in {"gender": 0.0, "age": 0.67, **ANCESTRY}.items()}
        out = model(pose_parameters=pose, phenotype_kwargs=who, return_bone_ends=True)
        return out["vertices"][0] + move, out["bone_heads"][0] + move, pose

    with torch.no_grad():
        move += goal.mean(0) - posed()[1][ids].mean(0)
    steps = torch.optim.Adam([{"params": [bend], "lr": 0.03}, {"params": [move], "lr": 0.004}, {"params": [build], "lr": 0.02}])
    for i in range(rounds):
        v, bones, _ = posed()
        # First the joints, then more and more the skin.
        loss = 60 * (weight * (bones[ids] - goal) ** 2).sum(1).mean() * (1 if i < 120 else 0.35)
        loss = loss + 0.0015 * (bend**2).sum() + 0.02 * (bend[stiff] ** 2).sum() + 0.02 * ((build - 0.5) ** 2).sum()
        if i > 60:
            if i == 61 or i % 8 == 5:
                now = v.detach().numpy()
                own = ways(now, faces)[outside]
                d, j = tree.query(now[outside], k=8)
                d = np.where((way[j] * own[:, None]).sum(2) > 0.5, d, 9)
                best, ok = j[np.arange(len(j)), d.argmin(1)], d.min(1) < (0.05 if i < 150 else 0.03)
                which, to, up = torch.tensor(outside[ok]), torch.tensor(place[best[ok]]), torch.tensor(way[best[ok]])
            e = v[which] - to
            loss = loss + 140 * ((e * up).sum(1) ** 2).mean() + 12 * (e**2).sum(1).mean()
        steps.zero_grad()
        loss.backward()
        steps.step()
        if i % 65 == 0 or i == rounds - 1:
            off = (bones[ids] - goal).norm(dim=1).mean().item(), np.median(tree.query(v.detach().numpy()[outside])[0])
            print(f"  {i:3} joints {off[0] * 1000:.1f} mm, skin {off[1] * 1000:.1f} mm", flush=True)
    v, bones, pose = (x.detach().numpy() for x in posed())
    np.savez(work / "fit.npz", v=v, pose=pose, inner=inner, f=faces, bones=bones, labels=labels)


if __name__ == "__main__":
    fit(Path(sys.argv[1]))
