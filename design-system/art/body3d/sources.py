"""Reads the outside models once and keeps only what the body map needs, as plain arrays.

    python -I sources.py <downloads> <work>

`downloads` holds what `fetch.sh` brought. Every file is only read as numbers, nothing in it is run.
All parts come out in metres, y up, z to the front, x+ to the person's own left, as in the Human Reference Atlas.
"""

import json
import struct
import sys
import zipfile
from pathlib import Path

import numpy as np

KIND = {5126: "f4", 5125: "u4", 5123: "u2", 5121: "u1"}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


class Glb:
    """The meshes of a .glb file, each in its place in the body."""

    def __init__(self, path: Path) -> None:
        data = path.read_bytes()
        n = struct.unpack("<I", data[12:16])[0]
        self.j = json.loads(data[20 : 20 + n])
        self.b = memoryview(data)[20 + n + 8 :]
        self.nodes = self.j["nodes"]
        self.parent = {c: i for i, x in enumerate(self.nodes) for c in x.get("children", [])}

    def _numbers(self, i: int) -> np.ndarray:
        a = self.j["accessors"][i]
        view = self.j["bufferViews"][a["bufferView"]]
        kind, k = np.dtype("<" + KIND[a["componentType"]]), WIDTH[a["type"]]
        at, step = view.get("byteOffset", 0) + a.get("byteOffset", 0), view.get("byteStride") or kind.itemsize * k
        if step == kind.itemsize * k:
            return np.frombuffer(self.b, kind, a["count"] * k, at).reshape(-1, k)
        return np.stack([np.frombuffer(self.b, kind, k, at + step * q) for q in range(a["count"])])

    def _place(self, i: int) -> np.ndarray:
        x, m = self.nodes[i], np.eye(4)
        if "matrix" in x:
            m = np.array(x["matrix"], float).reshape(4, 4).T
        else:
            a, b, c, w = x.get("rotation", [0, 0, 0, 1])
            turn = np.array(
                [
                    [1 - 2 * (b * b + c * c), 2 * (a * b - c * w), 2 * (a * c + b * w)],
                    [2 * (a * b + c * w), 1 - 2 * (a * a + c * c), 2 * (b * c - a * w)],
                    [2 * (a * c - b * w), 2 * (b * c + a * w), 1 - 2 * (a * a + b * b)],
                ]
            )
            m[:3, :3] = turn * np.array(x.get("scale", [1, 1, 1]))
            m[:3, 3] = x.get("translation", [0, 0, 0])
        return self._place(self.parent[i]) @ m if i in self.parent else m

    def mesh(self, i: int) -> tuple[np.ndarray, np.ndarray]:
        points, faces, seen, m = [], [], 0, self._place(i)
        for p in self.j["meshes"][self.nodes[i]["mesh"]]["primitives"]:
            v = self._numbers(p["attributes"]["POSITION"]) @ m[:3, :3].T + m[:3, 3]
            points.append(v)
            faces.append(self._numbers(p["indices"]).reshape(-1, 3).astype(np.int64) + seen)
            seen += len(v)
        return np.concatenate(points), np.concatenate(faces)

    def under(self, *names: str) -> list[int]:
        """All meshes below the nodes of these names."""

        def tree(i: int) -> list[int]:
            return [i, *(k for c in self.nodes[i].get("children", []) for k in tree(c))]

        roots = [next(i for i, n in enumerate(self.nodes) if n.get("name") == name) for name in names]
        return [i for r in roots for i in tree(r) if "mesh" in self.nodes[i]]


def keep(to: Path, glb: Glb, ids: list[int]) -> None:
    points, faces, label, seen = [], [], [], 0
    for q, i in enumerate(ids):
        v, f = glb.mesh(i)
        points.append(v)
        faces.append(f + seen)
        label.append(np.full(len(v), q))
        seen += len(v)
    names = [glb.nodes[i]["name"] for i in ids]
    np.savez(to, v=np.concatenate(points), f=np.concatenate(faces), l=np.concatenate(label), names=names)


def atlas(sex: str, src: Path, out: Path) -> None:
    """The Human Reference Atlas: the whole body, and four organs out of their own files (same place, more complete)."""
    g, s = Glb(src / f"3d-vh-{sex}-united.glb"), sex.upper()
    groups = {
        "skin": [f"VH_{s}_skin"],
        "heart": [f"VH_{s}_cardiac_chamber"],
        "vessels": [f"VH_{s}_blood_vasculature_of_heart"],
        "lungs": [f"VH_{s}_lungs"],
        "trachea": [f"VH_{s}_trachea", f"VH_{s}_main_bronchi"],
        "larynx": [f"VH_{s}_laryngeal_cartilage"],
        "brain": ["Allen_brain"],
        "kidneys": [f"VH_{s}_{part}_{side}" for part in ("kidney_capsule", "hilum_of_kidney") for side in "LR"],
        "ureter": [f"VH_{s}_renal_pelvis_ureter"],
        "bladder": [f"VH_{s}_urinary_bladder"],
        "spleen": [f"VH_{s}_spleen"],
    }
    if sex == "m":
        groups["gall"] = ["VH_M_gallbladder_"]
    for name, nodes in groups.items():
        keep(out / f"{sex}_{name}.npz", g, g.under(*nodes))
    for name in ("liver", "pancreas", "large-intestine", "small-intestine"):
        one = Glb(src / f"{sex}-{name}.glb")
        keep(out / f"{sex}_{name.split('-')[0]}.npz", one, [i for i, n in enumerate(one.nodes) if "mesh" in n])


BP3D = {"stomach": "FJ2564", "spleen": "FJ2561", "pancreas": "FJ1895", "gall": "FJ2817", "kidney_l": "FJ3145", "kidney_r": "FJ3147"}


def bodyparts(src: Path, out: Path) -> None:
    """BodyParts3D: the stomach, which the atlas does not have, and its neighbours to put it in place."""
    with zipfile.ZipFile(src / "isa_BP3D_4.0_obj_99.zip") as z:
        for name, file in BP3D.items():
            points, faces = [], []
            for line in z.read(f"isa_BP3D_4.0_obj_99/{file}.obj").decode("ascii", "ignore").splitlines():
                word = line.split()
                if word[:1] == ["v"]:
                    points.append([float(x) for x in word[1:4]])
                elif word[:1] == ["f"]:
                    faces.append([int(x.split("/")[0]) - 1 for x in word[1:4]])
            v = np.array(points) / 1000  # millimetres, x+ to the person's left, y+ to the back, z up
            np.savez(out / f"bp_{name}.npz", v=np.c_[v[:, 0], v[:, 2], -v[:, 1]], f=np.array(faces))


if __name__ == "__main__":
    source, work = Path(sys.argv[1]), Path(sys.argv[2])
    work.mkdir(parents=True, exist_ok=True)
    for who in "mf":
        atlas(who, source / "hra", work)
    bodyparts(source / "bp3d", work)
