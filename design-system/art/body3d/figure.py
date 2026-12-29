"""Makes the two calm figures out of Anny (Naver Labs, Apache-2.0, shapes CC0): one closed skin, no face, no intimate detail.

    python -I figure.py <work> [f|m ...]

Never use Anny's part named "smplx": that one is not for commercial use. Writes <work>/figure_<f|m>.npz, in metres, y up, front to z.
"""

import sys
from pathlib import Path

import bpy  # has to come before bmesh
import bmesh  # noqa: I001
import numpy as np
from scipy.sparse import coo_matrix

# How each figure is built. `gender`, `age` and the rest are Anny's own scales from 0 to 1.
BUILD = {"muscle": 0.45, "proportions": 0.6, "age": 0.67, "weight": 0.48}
WHO = {"f": {"gender": 1.0, "height": 0.5, **BUILD}, "m": {"gender": 0.0, "height": 0.45, **BUILD}}
ARMS, LEGS = 52, -4  # degrees: arms down and a little away, so one sees the sides of the trunk


def turned(axis: str, degrees: float) -> np.ndarray:
    a, m = np.radians(degrees), np.eye(4)
    i, j = {"x": (1, 2), "y": (2, 0), "z": (0, 1)}[axis]
    m[i, i] = m[j, j] = np.cos(a)
    m[i, j], m[j, i] = -np.sin(a), np.sin(a)
    return m


def body(shape: dict[str, float]) -> tuple[np.ndarray, np.ndarray]:
    import anny
    import torch

    model = anny.create_fullbody_model()
    kind = model.template_vertices.dtype
    pose = torch.eye(4, dtype=kind).repeat(1, len(model.bone_labels), 1, 1)
    for side, sign in (("L", 1), ("R", -1)):
        pose[0, model.bone_labels.index(f"upperarm01.{side}")] = torch.tensor(turned("x", ARMS / 4) @ turned("y", sign * ARMS), dtype=kind)
        pose[0, model.bone_labels.index(f"upperleg01.{side}")] = torch.tensor(turned("y", sign * LEGS), dtype=kind)
    made = model(pose_parameters=pose, phenotype_kwargs={k: torch.tensor([x], dtype=kind) for k, x in shape.items()})
    return made["vertices"][0].detach().numpy().astype(float), model.faces.numpy()


def calm(v: np.ndarray, f: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Closes eyes and mouth, lays an egg over the face, and makes one skin of it all."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new("body")
    me.from_pydata(v.tolist(), [], f.tolist())
    b = bmesh.new()
    b.from_mesh(me)
    bmesh.ops.holes_fill(b, edges=[e for e in b.edges if e.is_boundary], sides=0)
    b.to_mesh(me)
    b.free()
    o = bpy.data.objects.new("body", me)
    bpy.context.collection.objects.link(o)
    # Rounds the flat faces of the model first. Without it they show as creases on arms and legs.
    round_ = o.modifiers.new("round", "SUBSURF")
    round_.levels = round_.render_levels = 2
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.modifier_apply(modifier="round")

    top = v[:, 2].max()
    head = v[(v[:, 2] > top - 0.17) & (v[:, 2] < top - 0.05) & (abs(v[:, 0]) < 0.1)]
    back, front = np.percentile(head[:, 1], [4, 99.5])
    wide, deep = np.percentile(abs(head[:, 0]), 88), (back + front) / 2
    bpy.ops.mesh.primitive_uv_sphere_add(segments=96, ring_count=64)
    egg = bpy.context.object
    egg.scale, egg.location = (wide * 0.98, (front - back) / 2 * 0.93, 0.112), (0, deep - 0.003, top - 0.118)
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    egg.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.join()
    skin = o.modifiers.new("skin", "REMESH")
    skin.mode, skin.voxel_size = "VOXEL", 0.0045
    soft = o.modifiers.new("soft", "SMOOTH")
    soft.factor, soft.iterations = 0.5, 14
    out = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    out.calc_loop_triangles()
    p, t = np.empty(len(out.vertices) * 3), np.empty(len(out.loop_triangles) * 3, int)
    out.vertices.foreach_get("co", p)
    out.loop_triangles.foreach_get("vertices", t)
    p, t = p.reshape(-1, 3), t.reshape(-1, 3)
    m = np.array(o.matrix_world)
    p = p @ m[:3, :3].T + m[:3, 3]

    # Still more calm on the face, the chest and between the hips.
    e = np.r_[t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]
    link = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(p),) * 2).tocsr()
    link = ((link + link.T) > 0).astype(float)
    many = np.asarray(link.sum(1)).ravel()[:, None]
    face = np.clip((p[:, 2] - (top - 0.235)) / 0.03, 0, 1) * np.clip((deep + 0.02 - p[:, 1]) / 0.03, 0, 1) * (abs(p[:, 0]) < wide + 0.012)
    x, y, z = p.T
    up, before = (z - z.min()) / np.ptp(z), np.clip((np.median(y) - y) / 0.03, 0, 1)
    hips = np.clip((up - 0.44) / 0.02, 0, 1) * np.clip((0.54 - up) / 0.03, 0, 1) * np.clip((0.09 - abs(x)) / 0.03, 0, 1) * before
    chest = np.clip((up - 0.66) / 0.03, 0, 1) * np.clip((0.80 - up) / 0.03, 0, 1) * np.clip((0.19 - abs(x)) / 0.05, 0, 1) * before
    for where, times in ((np.maximum(face, hips * 0.8), 140), (chest * 0.9, 260)):
        for _ in range(times):
            p = p + where[:, None] * 0.62 * (link @ p / many - p)
    return p, t


if __name__ == "__main__":
    work = Path(sys.argv[1])
    for who in sys.argv[2:] or ["f", "m"]:
        v, f = calm(*body(WHO[who]))
        v = np.c_[v[:, 0], v[:, 2] - v[:, 2].min(), -v[:, 1]]
        np.savez(work / f"figure_{who}.npz", v=v, f=f)
        print(who, len(f), v.min(0).round(3), v.max(0).round(3), flush=True)
