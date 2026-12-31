"""The pictures: a person after a text, and later the rough shape painted as that person. FLUX.2 klein 4B (Black Forest Labs, Apache-2.0).

    python draw.py <jobs.json> <out> [name ...]

A job is {text, size: [w, h], refs: [pictures], ref_size: [[w, h], ...], seed}. Runs without a graphics card: 13 GB of memory, 3 to 7 minutes a
picture. Only plain, dressed people are drawn. What lies inside the body never comes from here, it comes from measured models.
"""

import gc
import hashlib
import json
import sys
import time
from contextlib import nullcontext
from pathlib import Path

import torch
from diffusers import Flux2KleinPipeline, Flux2Transformer2DModel
from huggingface_hub import snapshot_download
from PIL import Image
from transformers import AutoTokenizer, Qwen3ForCausalLM

MODEL, VERSION = "black-forest-labs/FLUX.2-klein-4B", "e7b7dc27f91deacad38e78976d1f2b499d76a294"

jobs = json.loads(Path(sys.argv[1]).read_text())
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
names = sys.argv[3:] or list(jobs)
jobs = {n: jobs[n] for n in names if not (out / f"{n}.png").exists()}
# a fixed version, without the second copy of the same weights and the samples: about 16 GB the first time
root = Path(snapshot_download(MODEL, revision=VERSION, ignore_patterns=["flux-2-klein-4b.safetensors", "*.jpg", "*.png", "*.mp4"]))
store = out / "words"  # what the reader of texts makes of a text is kept, so that it is loaded once
store.mkdir(exist_ok=True)
kept = {n: store / (hashlib.sha256(j["text"].encode()).hexdigest()[:20] + ".pt") for n, j in jobs.items()}
miss = [n for n, f in kept.items() if not f.exists()]
if miss:
    rd = Qwen3ForCausalLM.from_pretrained(root, subfolder="text_encoder", dtype=torch.bfloat16)
    tk = AutoTokenizer.from_pretrained(root, subfolder="tokenizer")
    p = Flux2KleinPipeline.from_pretrained(root, transformer=None, vae=None, text_encoder=rd, tokenizer=tk)
    with torch.no_grad():
        for n in miss:
            t = time.time()
            torch.save(p.encode_prompt(jobs[n]["text"], device="cpu", max_sequence_length=384)[0].float().clone(), kept[n])
            print("read", n, round(time.time() - t), flush=True)
    del p, rd
    gc.collect()
if not jobs:
    sys.exit()
B = torch.bfloat16


class Net:
    """The painter in half precision, everything around it in full: a third faster on a plain processor."""

    dtype = torch.float32

    def __init__(s):
        s.n = Flux2Transformer2DModel.from_pretrained(root, subfolder="transformer", torch_dtype=B).eval()
        s.config = s.n.config

    def cache_context(s, _):
        return nullcontext()

    def __call__(s, hidden_states, timestep, encoder_hidden_states, txt_ids, img_ids, **_):
        return (
            s.n(
                hidden_states=hidden_states.to(B),
                encoder_hidden_states=encoder_hidden_states.to(B),
                timestep=timestep.to(B),
                img_ids=img_ids.float(),
                txt_ids=txt_ids.float(),
                guidance=None,
                return_dict=False,
            )[0].float(),
        )


pipe = Flux2KleinPipeline.from_pretrained(root, transformer=None, text_encoder=None, tokenizer=None, torch_dtype=torch.float32)
pipe.transformer = Net()
pipe.set_progress_bar_config(disable=True)


for n, j in jobs.items():
    t = time.time()
    w, h = j["size"]
    refs = []
    for i, r in enumerate(j.get("refs", [])):
        im = Image.open(r).convert("RGB")
        s = j.get("ref_size")
        s = s[i] if s and isinstance(s[0], list) else s
        refs.append(im.resize(s if s else im.size, Image.LANCZOS))
    with torch.inference_mode():
        x = pipe(
            prompt_embeds=torch.load(kept[n]),
            image=refs or None,
            width=w,
            height=h,
            guidance_scale=1.0,
            generator=torch.Generator().manual_seed(j.get("seed", 1)),
            output_type="latent",
            num_inference_steps=j.get("steps", 4),
        ).images
        pic = pipe.image_processor.postprocess(pipe.vae.decode(x, return_dict=False)[0])[0]
    pic.save(out / f"{n}.png")
    print(n, "drawn", round(time.time() - t), "s", flush=True)
