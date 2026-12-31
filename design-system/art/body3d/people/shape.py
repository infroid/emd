"""A net after one picture: TripoSG (VAST, MIT), written out anew for a computer without a graphics card.

    python shape.py <weights> <picture.png> <out.npz> [seed] [steps]

About 25 minutes and 12 GB. Do not run it beside draw.py.
"""

import math
import sys
import time
from pathlib import Path

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F
from PIL import Image
from safetensors.torch import load_file
from scipy.ndimage import maximum_filter, minimum_filter
from skimage.measure import marching_cubes

B = torch.bfloat16


class Attn(nn.Module):
    def __init__(s, dim, heads, ctx=None, qk=True, cross_norm=False):
        super().__init__()
        c = ctx or dim
        s.h, s.cross = heads, ctx is not None
        s.to_q, s.to_k, s.to_v = (nn.Linear(d, dim, bias=False) for d in (dim, c, c))
        s.to_out = nn.ModuleList([nn.Linear(dim, dim)])
        if qk:
            s.norm_q, s.norm_k = nn.Module(), nn.Module()
            s.norm_q.weight = nn.Parameter(torch.ones(dim // heads))
            s.norm_k.weight = nn.Parameter(torch.ones(dim // heads))
        s.qk = qk
        if cross_norm:
            s.norm_cross = nn.LayerNorm(c)
        s.cn = cross_norm

    def rms(s, x, w):
        return (x.float() * torch.rsqrt(x.float().pow(2).mean(-1, keepdim=True) + 1e-6) * w.float()).to(x.dtype)

    def kv(s, c):
        if s.cn:
            c = s.norm_cross(c)
        return s.to_k(c), s.to_v(c)

    def forward(s, x, c=None, kv=None):
        b, n, _ = x.shape
        q = s.to_q(x)
        k, v = kv or s.kv(x if c is None else c)
        h = s.h
        d = q.shape[-1] // h
        if s.cross:
            k, v = torch.cat((k, v), -1).view(b, -1, h, 2 * d).split(d, -1)
            q = q.view(b, n, h, d)
        else:
            q, k, v = torch.cat((q, k, v), -1).view(b, n, h, 3 * d).split(d, -1)
        q, k, v = (t.transpose(1, 2) for t in (q, k, v))
        if s.qk:
            q, k = s.rms(q, s.norm_q.weight), s.rms(k, s.norm_k.weight)
        return s.to_out[0](F.scaled_dot_product_attention(q, k, v).transpose(1, 2).reshape(b, n, h * d))


class FF(nn.Module):
    def __init__(s, d):
        super().__init__()
        a = nn.Module()
        a.proj = nn.Linear(d, 4 * d)
        s.net = nn.ModuleList([a, nn.Identity(), nn.Linear(4 * d, d)])

    def forward(s, x):
        return s.net[2](F.gelu(s.net[0].proj(x)))


class Block(nn.Module):
    def __init__(s, d, h, own=True, ctx=None, skip=False, qk=True, cross_norm=False):
        super().__init__()
        s.own, s.ctx, s.skip = own, ctx, skip
        if own:
            s.norm1 = nn.LayerNorm(d, 1e-5)
            s.attn1 = Attn(d, h, qk=qk)
        if ctx:
            s.norm2 = nn.LayerNorm(d, 1e-5)
            s.attn2 = Attn(d, h, ctx, qk, cross_norm)
        s.norm3 = nn.LayerNorm(d, 1e-5)
        s.ff = FF(d)
        if skip:
            s.skip_linear = nn.Linear(2 * d, d)
            s.skip_norm = nn.LayerNorm(d, 1e-5)

    def forward(s, x, c=None, skip=None):
        if s.skip:
            x = s.skip_norm(s.skip_linear(torch.cat((skip, x), -1)))
        if s.own:
            x = x + s.attn1(s.norm1(x))
        if s.ctx:
            x = x + s.attn2(s.norm2(x), c)
        return x + s.ff(s.norm3(x))


class Flow(nn.Module):
    def __init__(s, d=2048, h=16, n=21, ctx=1024):
        super().__init__()
        s.n = n
        s.d = d
        s.time_proj = nn.Module()
        s.time_proj.linear_1 = nn.Linear(d, 4 * d)
        s.time_proj.linear_2 = nn.Linear(4 * d, d)
        s.proj_in = nn.Linear(64, d)
        s.blocks = nn.ModuleList([Block(d, h, True, ctx, i > n // 2) for i in range(n)])
        s.norm_out = nn.LayerNorm(d)
        s.proj_out = nn.Linear(d, 64)

    def forward(s, x, t, c):
        e = torch.exp(-math.log(10000) * torch.arange(s.d // 2) / (s.d // 2)) * t
        e = torch.cat((e.sin(), e.cos()))[None].to(x.dtype).expand(x.shape[0], -1)
        e = s.time_proj.linear_2(F.gelu(s.time_proj.linear_1(e)))[:, None]
        x = torch.cat((e, s.proj_in(x)), 1)
        skips = []
        for i, b in enumerate(s.blocks):
            x = b(x, c, skips.pop() if i > s.n // 2 else None)
            if i < s.n // 2:
                skips.append(x)
        return s.proj_out(s.norm_out(x)[:, 1:])


class Dec(nn.Module):
    def __init__(s, d=1024, h=8, n=16):
        super().__init__()
        s.post_quant = nn.Linear(64, d)
        s.decoder = D = nn.Module()
        D.blocks = nn.ModuleList([Block(d, h, qk=False) for _ in range(n)] + [Block(d, h, False, d, qk=False, cross_norm=True)])
        D.proj_query = nn.Linear(51, d)
        D.norm_out = nn.LayerNorm(d)
        D.proj_out = nn.Linear(d, 1)

    def hold(s, z):
        x = s.post_quant(z)
        for b in s.decoder.blocks[:-1]:
            x = b(x)
        s.c = x
        s.kv = s.decoder.blocks[-1].attn2.kv(x)

    def ask(s, p):  # n,3 -> n; above 0 is inside
        f = 2.0 ** torch.arange(8)
        e = (p[..., None] * f).flatten(-2)
        q = torch.cat((p, e.sin(), e.cos()), -1)[None]
        D = s.decoder
        b = D.blocks[-1]
        x = D.proj_query(q.to(s.c.dtype))
        x = x + b.attn2(b.norm2(x), kv=s.kv)
        x = x + b.ff(b.norm3(x))
        return D.proj_out(D.norm_out(x)).float()[0, :, 0]


def see(weights, pic):
    """The picture as the model wants it: on white, the figure fills 90 of 100."""
    from transformers import Dinov2Model

    im = pic if isinstance(pic, Image.Image) else Image.open(pic)
    a = np.asarray(im.convert("RGBA")).astype(np.float32) / 255
    al = a[..., 3]
    ys, xs = np.nonzero(al > 0.5)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    rgb = a[..., :3] * al[..., None] + 1 - al[..., None]
    side = int(max(y1 - y0, x1 - x0) / 0.8)
    out = np.ones((side, side, 3), np.float32)
    oy, ox = (side - (y1 - y0)) // 2, (side - (x1 - x0)) // 2
    out[oy : oy + y1 - y0, ox : ox + x1 - x0] = rgb[y0:y1, x0:x1]
    im = Image.fromarray((out * 255).astype(np.uint8)).resize((256, 256), Image.BICUBIC).crop((16, 16, 240, 240))
    x = (torch.tensor(np.asarray(im) / 255.0).float() - torch.tensor([0.485, 0.456, 0.406])) / torch.tensor([0.229, 0.224, 0.225])
    net = Dinov2Model.from_pretrained(weights / "image_encoder_dinov2", dtype=torch.float32).eval()
    with torch.no_grad():
        return net(x.permute(2, 0, 1)[None]).last_hidden_state


@torch.inference_mode()
def main(weights, pic, out, seed=1, steps=40, guide=7.0, tokens=2048):
    t0 = time.time()
    c = see(weights, pic)
    print("seen", tuple(c.shape), round(time.time() - t0), flush=True)
    net = Flow()
    net.load_state_dict(load_file(weights / "transformer/diffusion_pytorch_model.safetensors"))
    net = net.to(B).eval()
    x = torch.randn(1, tokens, 64, generator=torch.Generator().manual_seed(seed))
    c = torch.cat((torch.zeros_like(c), c)).to(B)
    s = torch.linspace(1, 0, steps + 1)
    for i in range(steps):
        t = time.time()
        v0, v1 = net(torch.cat((x, x)).to(B), float(s[i] * 1000), c).float()
        x = x + (s[i + 1] - s[i]) * -(v0 + guide * (v1 - v0))[None]
        if i % 5 == 0:
            print(i, round(time.time() - t, 1), "s", float(x.std()), flush=True)
    del net
    np.savez(out, latent=x.numpy())
    decode(weights, x, out)


@torch.inference_mode()
def held(weights, latent):
    """The reader of the shape, with this shape in hand: `ask` tells for any place whether it lies inside."""
    d = Dec()
    kept = load_file(weights / "vae/diffusion_pytorch_model.safetensors")
    d.load_state_dict({k: v for k, v in kept.items() if k.startswith(("decoder", "post_quant"))})
    d = d.eval().to(B)
    d.hold(latent.to(B))
    return d


@torch.inference_mode()
def decode(weights, x, out, depth=9):
    dec = held(weights, x)
    lim = 1.005
    t = time.time()
    n = 64
    ax = torch.linspace(-lim, lim, n + 1)
    P = torch.stack(torch.meshgrid(ax, ax, ax, indexing="ij"), -1).view(-1, 3)
    ask = lambda p: torch.cat([dec.ask(q) for q in p.split(40000)])
    g = ask(P).view(n + 1, n + 1, n + 1).numpy()
    print("inside", (g > 0).mean(), g.min(), g.max(), round(time.time() - t), flush=True)
    while n < 2**depth:
        near = (maximum_filter(g, 3) > 0) & (minimum_filter(g, 3) < 0)  # cells the surface may cross
        n2 = 2 * n
        ax = np.linspace(-lim, lim, n2 + 1, dtype=np.float32)
        g2 = np.repeat(np.repeat(np.repeat(g, 2, 0), 2, 1), 2, 2)[: n2 + 1, : n2 + 1, : n2 + 1].copy()
        nr = np.zeros_like(g2, bool)
        I = np.argwhere(near) * 2
        for d in np.ndindex(3, 3, 3):
            J = I + np.array(d) - 1
            ok = ((J >= 0) & (J <= n2)).all(1)
            J = J[ok]
            nr[J[:, 0], J[:, 1], J[:, 2]] = True
        J = np.argwhere(nr)
        print("grid", n2, len(J), round(time.time() - t), flush=True)
        g2[J[:, 0], J[:, 1], J[:, 2]] = ask(torch.tensor(ax[J])).numpy()
        g, n = g2, n2
    v, f, _, _ = marching_cubes(g, 0.0)
    v = v / n * 2 * lim - lim
    np.savez(out, latent=x.numpy(), v=v.astype(np.float32), f=f[:, ::-1].astype(np.int32))
    print("net", len(v), len(f), round(time.time() - t), "s", flush=True)


if __name__ == "__main__":
    a = sys.argv
    main(Path(a[1]), a[2], a[3], int(a[4]) if len(a) > 4 else 1, int(a[5]) if len(a) > 5 else 40)
