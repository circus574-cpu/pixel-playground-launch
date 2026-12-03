#!/usr/bin/env python3
"""Export compact real Godot isometric sprites & seamless terrain tiles for /admin God-View Live camera.

All sprites come directly from accepted Godot 4 assets under ports/godot-isometric-world/
and are written as optimized WebPs under public/game/admin/godview/.
"""
from __future__ import annotations

import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ISO = ROOT / "ports/godot-isometric-world"
OUT = ROOT / "public/game/admin/godview"


def _save_webp(img: Image.Image, dest: Path, max_dim: int = 256, quality: int = 84) -> None:
    im = img.convert("RGBA")
    if max(im.size) > max_dim:
        scale = max_dim / float(max(im.size))
        im = im.resize((max(1, int(im.width * scale)), max(1, int(im.height * scale))), Image.Resampling.LANCZOS)
    dest.parent.mkdir(parents=True, exist_ok=True)
    im.save(dest, format="WEBP", quality=quality, method=6)


def _crop_actor(actors: dict, key: str, clip: str, out_name: str, max_dim: int = 220) -> None:
    entry = actors.get(key)
    if not entry:
        raise RuntimeError(f"Missing actor key: {key}")
    c = entry["clips"].get(clip) or entry["clips"]["idle"]
    rel = c["sheet"].replace("res://", "")
    src = ISO / rel
    im = Image.open(src).convert("RGBA")
    dirs = c["directions"]
    frame = (dirs.get("down") or dirs.get("down-right") or next(iter(dirs.values())))[0]
    x, y, w, h = int(frame[0]), int(frame[1]), int(frame[2]), int(frame[3])
    crop = im.crop((x, y, x + w, y + h))
    _save_webp(crop, OUT / out_name, max_dim=max_dim, quality=86)


def _crop_monster(monsters: dict, monster_id: str, out_name: str, max_dim: int = 180) -> None:
    entry = monsters.get(monster_id)
    if not entry:
        raise RuntimeError(f"Missing monster id: {monster_id}")
    idle = entry["actor"]["clips"]["idle"]
    rel = idle["sheet"].replace("res://", "")
    im = Image.open(ISO / rel).convert("RGBA")
    dirs = idle["directions"]
    frame = (dirs.get("down") or dirs.get("down-right") or next(iter(dirs.values())))[0]
    x, y, w, h = int(frame[0]), int(frame[1]), int(frame[2]), int(frame[3])
    crop = im.crop((x, y, x + w, y + h))
    bbox = crop.getbbox()
    if bbox:
        crop = crop.crop(bbox)
    _save_webp(crop, OUT / out_name, max_dim=max_dim, quality=85)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    actors = json.loads((ISO / "data/actors.json").read_text(encoding="utf-8"))

    # 1. Seamless continent ground + road tiles
    for land in ("pyra", "verdant", "aether", "nexus"):
        mat0 = ISO / "regions" / land / "mat_0.png"
        mat2 = ISO / "regions" / land / "mat_2.png"
        _save_webp(Image.open(mat0), OUT / f"ground-{land}.webp", max_dim=512, quality=82)
        if mat2.exists():
            _save_webp(Image.open(mat2), OUT / f"road-{land}.webp", max_dim=256, quality=82)

    # 2. All 4 Hero 3D sprites (normal + KI transformed)
    for race, land in (("legend", "pyra"), ("planetary", "verdant"), ("sage", "aether"), ("android", "nexus")):
        _crop_actor(actors, f"{land}.hero", "idle", f"hero-{race}.webp", max_dim=220)
        _crop_actor(actors, f"{land}.hero", "ki_idle", f"hero-{race}-ki.webp", max_dim=220)

    # 3. Continent NPC sprites
    for land in ("pyra", "verdant", "aether", "nexus"):
        _crop_actor(actors, f"{land}.npc.guide", "idle", f"npc-{land}.webp", max_dim=190)

    # 4. Real painted Godot buildings, trees, rocks & lanterns per continent
    obj_dir = ISO / "assets/objects"
    sprites = {
        # Pyra
        "bldg-pyra-citadel.webp": "pyra-premium-citadel.webp",
        "bldg-pyra-house.webp": "1093fbd2-ki-v2-buildings-pyra-house.webp",
        "bldg-pyra-smithy.webp": "e320eb1e-pyra-painted-smithy.webp",
        "bldg-pyra-shop.webp": "pyra-tower.webp",
        "bldg-pyra-arena.webp": "pyra-citadel-gate.webp",
        "tree-pyra.webp": "1cedcd5a-pyra-continent-maple.webp",
        "rock-pyra.webp": "0e3a1b52-biome-volcanic-basalt-column-cluster.webp",
        "lamp-pyra.webp": "pyra-street-lantern.webp",
        # Verdantia
        "bldg-verdant-citadel.webp": "f1c31d72-verdant-leaf-hall.webp",
        "bldg-verdant-house.webp": "verdant-aaa-cottage.webp",
        "bldg-verdant-smithy.webp": "b71a5ab2-verdant-leaf-smithy.webp",
        "bldg-verdant-shop.webp": "5a272efe-verdant-leaf-shop.webp",
        "bldg-verdant-arena.webp": "a5819767-verdant-leaf-arena.webp",
        "tree-verdant.webp": "21caeb8f-ki-v2-objects-verdant-oak-1.webp",
        "rock-verdant.webp": "701b11e2-verdantia-continent-rocks.webp",
        "lamp-verdant.webp": "b63f70b2-verdant-city-lamp.webp",
        # Aetheria
        "bldg-aether-citadel.webp": "aether-snow-observatory.webp",
        "bldg-aether-house.webp": "aether-snow-house.webp",
        "bldg-aether-smithy.webp": "aether-snow-smithy.webp",
        "bldg-aether-shop.webp": "aether-snow-shop.webp",
        "bldg-aether-arena.webp": "aether-snow-arena.webp",
        "tree-aether.webp": "2b93857f-ki-v2-objects-aether-pine-3.webp",
        "rock-aether.webp": "aether-snow-rock.webp",
        "lamp-aether.webp": "a69fa5ad-aether-x-stone-lantern.webp",
        # Nexus-9
        "bldg-nexus-citadel.webp": "006e9795-nexus-continent-terminal.webp",
        "bldg-nexus-house.webp": "1a0a0110-nexus-art-terminal.webp",
        "bldg-nexus-smithy.webp": "fc0f86ab-ki-v2-buildings-nexus-smithy.webp",
        "bldg-nexus-shop.webp": "a5145228-nexus-painted-shop.webp",
        "bldg-nexus-arena.webp": "a0860314-nexus-painted-arena.webp",
        "tree-nexus.webp": "1cf54e0a-nexus-continent-cyan-tree.webp",
        "rock-nexus.webp": "32b36d65-nexus-continent-ruin.webp",
        "lamp-nexus.webp": "12447581-nexus-continent-energy-brazier.webp",
    }
    for out_name, src_name in sprites.items():
        src = obj_dir / src_name
        if not src.exists():
            raise RuntimeError(f"Missing sprite source: {src}")
        max_d = 280 if out_name.startswith("bldg-") else (180 if out_name.startswith("tree-") else 140)
        _save_webp(Image.open(src), OUT / out_name, max_dim=max_d, quality=84)

    # 5. Representative Monster sprites per continent (exact single frame from monsters.json)
    monsters = json.loads((ISO / "data/monsters.json").read_text(encoding="utf-8"))["monsters"]
    for land, mid in (
        ("pyra", "pyra-byk-areny"),
        ("verdant", "verdant-bursztynowa-osa"),
        ("aether", "aether-lew-swiatyni"),
        ("nexus", "nexus-dron-zwiadowca"),
    ):
        _crop_monster(monsters, mid, f"monster-{land}.webp", max_dim=180)

    total_kb = sum(p.stat().st_size for p in OUT.glob("*.webp")) // 1024
    print(f"Exported {len(list(OUT.glob('*.webp')))} God-View sprites to {OUT} ({total_kb} KB total)")


if __name__ == "__main__":
    main()
