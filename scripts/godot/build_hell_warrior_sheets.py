#!/usr/bin/env python3
"""Packs rendered 5-direction PNG frames of a Hell Warrior into compact WebP sheets
under ports/godot-isometric-world/assets/hell_warriors/<slug>/, registers
`hell.<slug>` into ports/godot-isometric-world/data/actors.json, and flips
`modelReady: true` in ports/godot-isometric-world/data/hell_warriors/<slug>.json & index.json.

Usage:
  python3 scripts/godot/build_hell_warrior_sheets.py --slug 01_malphas --frames /path/to/frames/01_malphas
"""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ISO_PORT = ROOT / "ports" / "godot-isometric-world"
CELL = 220
CELL_IDLE_HEIGHT = 186
FEET_Y = 208
DIRS = ["down", "down-right", "right", "up-right", "up"]
MIRROR = {"down-left": "down-right", "left": "right", "up-left": "up-right"}
ATLAS_WIDTH = 2048
ALPHA_CUT = 8

CLIP_META = {
    "idle":   {"fps": 6,  "loop": True},
    "walk":   {"fps": 11, "loop": True, "refSpeed": 110},
    "run":    {"fps": 14, "loop": True, "refSpeed": 190},
    "attack": {"fps": 14, "loop": False},
    "skill":  {"fps": 14, "loop": False},
    "dodge":  {"fps": 13, "loop": False},
    "hit":    {"fps": 12, "loop": False},
    "death":  {"fps": 10, "loop": False},
}


def bbox(image: Image.Image):
    a = np.asarray(image.getchannel("A")) > ALPHA_CUT
    ys, xs = np.where(a)
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1) if len(xs) else None


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--slug", required=True, help="e.g. 01_malphas")
    parser.add_argument("--frames", required=True)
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
    scale = CELL_IDLE_HEIGHT / height
    src_w = CELL / scale

    clips = {}
    total_bytes = 0
    for clip_name, meta in CLIP_META.items():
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
        atlas.save(sheet_path, "WEBP", quality=82, alpha_quality=92, method=6)
        sz = sheet_path.stat().st_size
        total_bytes += sz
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

    # Share zero-byte aliases so every IsoWorldActor action has a smooth clip
    if "skill" in clips:
        clips["attack2"] = dict(clips["skill"])
        clips["finisher"] = dict(clips["skill"])
    if "dodge" in clips:
        clips["guard"] = dict(clips["dodge"])
    if "hit" in clips and "death" not in clips:
        d_clip = dict(clips["hit"])
        d_clip["fps"] = 7
        clips["death"] = d_clip

    # Load warrior spec to get tier-scaled display size (towering humanoid champions!)
    w_json_path = ISO_PORT / "data" / "hell_warriors" / f"{slug}.json"
    w_doc = json.loads(w_json_path.read_text(encoding="utf-8"))
    tier = int(w_doc.get("tier", 1))
    disp_px = round(168 + (tier - 1) * 7.5)  # 168px (Malphas) -> 236px (Samael)

    actors_path = ISO_PORT / "data" / "actors.json"
    actors = json.loads(actors_path.read_text(encoding="utf-8"))
    actor_key = f"hell.{slug}"
    actors[actor_key] = {
        "id": f"hell-warrior-{slug}",
        "boss_id": w_doc["id"],
        "cell": CELL,
        "size": [disp_px, disp_px],
        "origin": [0.5, 0.945],
        "interiorScale": 1.25,
        "clips": clips,
    }
    actors_path.write_text(json.dumps(actors, separators=(",", ":"), ensure_ascii=False), encoding="utf-8")

    # Mark modelReady = true in per-warrior JSON & index.json
    w_doc["assets"]["modelReady"] = True
    w_doc["assets"]["actorKey"] = actor_key
    w_doc["assets"]["bakedClips"] = sorted(clips.keys())
    w_json_path.write_text(json.dumps(w_doc, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    idx_path = ISO_PORT / "data" / "hell_warriors" / "index.json"
    idx_doc = json.loads(idx_path.read_text(encoding="utf-8"))
    for entry in idx_doc.get("warriors", []):
        if entry.get("slug") == slug:
            entry["modelReady"] = True
            entry["actorKey"] = actor_key
    idx_path.write_text(json.dumps(idx_doc, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"PACKED {slug}: {len(clips)} clips, {total_bytes / 1024:.0f} KB WebP -> {actor_key} ({disp_px}px)")


if __name__ == "__main__":
    main()
