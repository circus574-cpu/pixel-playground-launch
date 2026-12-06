#!/usr/bin/env python3
"""Packs rendered 5-direction PNG frames for NPC Kharven (`npc.kharven`) and
Czarci Struś (`hell.czarci_strus`) into WebP sheets under
ports/godot-isometric-world/assets/hell_warriors/<slug>/ and registers them in
ports/godot-isometric-world/data/actors.json.
"""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ISO_PORT = ROOT / "ports" / "godot-isometric-world"
CELL = 220
FEET_Y = 208
DIRS = ["down", "down-right", "right", "up-right", "up"]
MIRROR = {"down-left": "down-right", "left": "right", "up-left": "up-right"}
ATLAS_WIDTH = 2048
ALPHA_CUT = 8


def bbox(image: Image.Image):
    a = np.asarray(image.getchannel("A")) > ALPHA_CUT
    ys, xs = np.where(a)
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1) if len(xs) else None


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--slug", required=True, help="npc_kharven or czarci_strus")
    parser.add_argument("--actor-key", required=True, help="e.g. npc.kharven or hell.czarci_strus")
    parser.add_argument("--frames", required=True)
    parser.add_argument("--height", type=int, default=176)
    args = parser.parse_args()

    slug = args.slug
    frames_dir = Path(args.frames)
    out_dir = ISO_PORT / "assets" / "hell_warriors" / slug
    out_dir.mkdir(parents=True, exist_ok=True)

    ref_files = sorted((frames_dir / "idle").glob("down_*.png"))
    assert ref_files, f"No idle down frames in {frames_dir}"
    ref_imgs = [Image.open(f).convert("RGBA") for f in ref_files]
    boxes = [b for b in (bbox(im) for im in ref_imgs) if b is not None]
    height = float(np.median([b[3] - b[1] for b in boxes]))
    feet_src = float(np.median([b[3] for b in boxes]))
    scale = args.height / height
    src_w = CELL / scale

    clip_meta = {
        "idle": {"fps": 6, "loop": True},
        "walk": {"fps": 11, "loop": True, "refSpeed": 110},
        "attack": {"fps": 14, "loop": False},
    }

    clips = {}
    total_bytes = 0
    for clip_name, meta in clip_meta.items():
        clip_dir = frames_dir / clip_name
        if not clip_dir.exists():
            continue
        files = {d: sorted(clip_dir.glob(f"{d}_*.png")) for d in DIRS}
        if not files["down"]:
            continue
        pieces = []
        for d in DIRS:
            for idx, fp in enumerate(files[d]):
                im = Image.open(fp).convert("RGBA")
                left = im.width / 2.0 - src_w / 2.0
                top = feet_src - FEET_Y / scale
                cell = im.crop((round(left), round(top), round(left + src_w), round(top + src_w)))
                cell = cell.convert("RGBa").resize((CELL, CELL), Image.LANCZOS).convert("RGBA")
                b = bbox(cell)
                if b is None:
                    b = (0, 0, 1, 1)
                b = (max(0, b[0] - 1), max(0, b[1] - 1), min(CELL, b[2] + 1), min(CELL, b[3] + 1))
                pieces.append((d, idx, cell.crop(b), b))

        x = y = shelf = 0
        placed = []
        for d, idx, im, b in sorted(pieces, key=lambda t: -t[2].height):
            if x + im.width > ATLAS_WIDTH:
                x, y, shelf = 0, y + shelf, 0
            placed.append((d, idx, im, b, x, y))
            x += im.width
            shelf = max(shelf, im.height)
        atlas = Image.new("RGBA", (ATLAS_WIDTH, max(1, y + shelf)), (0, 0, 0, 0))
        directions = {d: [None] * len(files[d]) for d in DIRS}
        for d, idx, im, b, px, py in placed:
            atlas.paste(im, (px, py))
            directions[d][idx] = [px, py, im.width, im.height, b[0], b[1], CELL - im.width, CELL - im.height]

        sheet_name = f"{slug}-{clip_name}.webp"
        sheet_path = out_dir / sheet_name
        atlas.save(sheet_path, "WEBP", quality=84, alpha_quality=92, method=6)
        total_bytes += sheet_path.stat().st_size
        for mirrored, source in MIRROR.items():
            directions[mirrored] = directions[source]
        entry = {
            "sheet": f"res://assets/hell_warriors/{slug}/{sheet_name}",
            "fps": meta["fps"],
            "loop": meta["loop"],
            "mirrored": list(MIRROR),
            "directions": directions,
        }
        if "refSpeed" in meta:
            entry["refSpeed"] = meta["refSpeed"]
        clips[clip_name] = entry

    if "walk" in clips and "run" not in clips:
        clips["run"] = {**clips["walk"], "fps": 14, "refSpeed": 180}
    if "attack" in clips:
        clips.setdefault("attack2", clips["attack"])
        clips.setdefault("skill", clips["attack"])
        clips.setdefault("hit", {**clips["attack"], "fps": 10})
        clips.setdefault("death", {**clips["idle"], "loop": False, "fps": 6})
    else:
        clips.setdefault("run", clips.get("walk", clips["idle"]))

    disp_px = 154 if args.slug == "npc_kharven" else 148
    actors_path = ISO_PORT / "data" / "actors.json"
    actors_db = json.loads(actors_path.read_text(encoding="utf-8"))
    actors_db[args.actor_key] = {
        "id": args.actor_key.replace(".", "-"),
        "cell": CELL,
        "size": [disp_px, disp_px],
        "origin": [0.5, 0.945],
        "interiorScale": 1.25,
        "clips": clips,
    }
    actors_path.write_text(json.dumps(actors_db, separators=(",", ":"), ensure_ascii=False), encoding="utf-8")
    print(f"PACKED {args.actor_key}: {len(clips)} clips, {total_bytes / 1024:.1f} KB ({disp_px}px)")


if __name__ == "__main__":
    main()
