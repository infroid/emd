"""Reads the meshes of a .glb file as plain arrays. Every file is only read as numbers, nothing in it is run.

All parts come out in metres, y up, z to the front, x+ to the person's own left, as in the Human Reference Atlas.
"""

import json
import struct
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
