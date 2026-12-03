#!/usr/bin/env python3
"""Pack rendered 3D boss animation frames (6 clips x 8 directions) into compact WebP sheets
and generate ports/godot-isometric-world/assets/monsters/boss-premium/boss_clips.json.
Also builds a visual QA contact sheet strip for inspection.
"""
from __future__ import annotations

import json
from pathlib import Path
from PIL import Image

FRAMES_ROOT = Path("/tmp/boss_anim_frames")
OUT_ROOT = Path("ports/godot-isometric-world/assets/monsters/boss-premium")
QA_STRIP_PATH = Path("/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/9c64d9d8-8bfe-42e3-b25e-aa99f93984dc/qa_boss_anim_strips.png")

CELL = 192
DIRECTIONS = ["down", "down-left", "left", "up-left", "up", "up-right", "right", "down-right"]
CLIPS = [
    {"name": "idle",   "frames": 6, "fps": 8.0,  "loop": True},
    {"name": "walk",   "frames": 8, "fps": 12.0, "loop": True},
    {"name": "attack", "frames": 6, "fps": 12.0, "loop": False},
    {"name": "skill",  "frames": 8, "fps": 12.0, "loop": False},
    {"name": "hit",    "frames": 4, "fps": 10.0, "loop": False},
    {"name": "death",  "frames": 6, "fps": 10.0, "loop": False},
]
BOSSES = [
    "arbiter-zero",
    "arcykaplan-pustki",
    "aurelith",
    "hydra-rdzen",
    "kharzul",
    "pyrrhax",
    "thorgar",
    "ygdrasha",
]


def main() -> None:
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    manifest: dict[str, dict] = {"cell": CELL, "origin": [0.5, 0.8195], "bosses": {}}
    total_bytes = 0
    packed_files = 0

    # Build a crisp QA contact strip: 8 bosses (rows) x 8 key poses from down-left / down (cols)
    qa_cols = [
        ("idle", 0), ("idle", 3),
        ("walk", 2), ("walk", 6),
        ("attack", 2), ("attack", 4),
        ("skill", 4), ("death", 5),
    ]
    qa_img = Image.new("RGBA", (len(qa_cols) * CELL, len(BOSSES) * CELL), (14, 16, 22, 255))

    for bi, boss_id in enumerate(BOSSES):
        bdir = FRAMES_ROOT / boss_id
        if not bdir.exists():
            raise SystemExit(f"Missing rendered frames for {boss_id}: {bdir}")
        boss_clips: dict[str, dict] = {}
        for clip in CLIPS:
            cname = clip["name"]
            fcnt = clip["frames"]
            cdir = bdir / cname
            sheet = Image.new("RGBA", (fcnt * CELL, len(DIRECTIONS) * CELL), (0, 0, 0, 0))
            for di in range(len(DIRECTIONS)):
                for fi in range(fcnt):
                    fp = cdir / f"d{di}_f{fi:02d}.png"
                    im = Image.open(fp).convert("RGBA")
                    if im.size != (CELL, CELL):
                        im = im.resize((CELL, CELL), Image.Resampling.LANCZOS)
                    sheet.paste(im, (fi * CELL, di * CELL))
            out_file = OUT_ROOT / f"{boss_id}-{cname}.webp"
            sheet.save(out_file, "WEBP", quality=82, method=5)
            sz = out_file.stat().st_size
            total_bytes += sz
            packed_files += 1
            boss_clips[cname] = {
                "sheet": f"res://assets/monsters/boss-premium/{boss_id}-{cname}.webp",
                "frames": fcnt,
                "fps": clip["fps"],
                "loop": clip["loop"],
                "width": fcnt * CELL,
                "height": len(DIRECTIONS) * CELL,
            }

        # Populate QA strip row (direction 1 = down-left 3/4 isometric view shows silhouette + limbs best!)
        for ci, (cname, fi) in enumerate(qa_cols):
            fp = bdir / cname / f"d1_f{fi:02d}.png"
            im = Image.open(fp).convert("RGBA")
            qa_img.alpha_composite(im, (ci * CELL, bi * CELL))

        manifest["bosses"][boss_id] = {"clips": boss_clips}
        print(f"Packed {boss_id:20s}: 6 clips ({sum(c['frames'] for c in CLIPS)*8} frames)")

    manifest_path = OUT_ROOT / "boss_clips.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    QA_STRIP_PATH.parent.mkdir(parents=True, exist_ok=True)
    qa_img.save(QA_STRIP_PATH, "PNG")
    print(f"\nDONE: {packed_files} WebP sheets, total={total_bytes/1024/1024:.2f} MiB")
    print(f"Manifest: {manifest_path}")
    print(f"QA Strip: {QA_STRIP_PATH}")


if __name__ == "__main__":
    main()
