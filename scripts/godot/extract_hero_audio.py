#!/usr/bin/env python3
"""Extract 40 original character voice/combat/reaction MP3s from the owner's Gemini stage videos
(art-wip/gemini-anim-stages/*.mp4) and prepare latency-trimmed, mobile-balanced copies of core
ElevenLabs UI/combat/status/monster-hurt SFX in ports/godot-isometric-world/assets/audio_hot/
(packaged inside core-c101 for instant playback on Login, Character Select, Race Select & Combat).

Never modifies public/game/sfx/ originals.
"""
from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
VID_DIR = ROOT / "art-wip" / "gemini-anim-stages"
SFX_SRC = ROOT / "public" / "game" / "sfx"
HERO_OUT = ROOT / "ports" / "godot-isometric-world" / "assets" / "hero_sfx"
HOT_OUT = ROOT / "ports" / "godot-isometric-world" / "assets" / "audio_hot"

# Curated, verified clean zero-music windows (source_mp4, start_sec, end_sec) for all 4 races.
# Each window was verified by envelope segmentation + direct audio auditioning.
HERO_CLIPS: dict[str, dict[str, tuple[str, float, float]]] = {
    "legend": {
        "atk1":       ("legend-etap1-walka.mp4", 0.78, 1.32),
        "atk2":       ("legend-etap1-walka.mp4", 1.56, 2.22),
        "atk3":       ("legend-etap4-walka-po-transformacji.mp4", 0.65, 1.30),
        "finisher":   ("legend-etap4-walka-po-transformacji.mp4", 2.70, 4.35),
        "dodge":      ("legend-etap4-walka-po-transformacji.mp4", 1.76, 2.38),
        "guard":      ("legend-etap4-walka-po-transformacji.mp4", 8.95, 9.95),
        "hurt":       ("legend-etap5a-reakcje-ki.mp4", 0.48, 1.16),
        "hurt_heavy": ("legend-etap5a-reakcje-ki.mp4", 1.85, 2.90),
        "death":      ("legend-etap5a-reakcje-ki.mp4", 3.48, 5.25),
        "shout":      ("legend-etap5a-reakcje-ki.mp4", 8.02, 9.95),
    },
    "planetary": {
        "atk1":       ("planetary-etap1-walka.mp4", 0.68, 1.24),
        "atk2":       ("planetary-etap1-walka.mp4", 1.75, 2.34),
        "atk3":       ("planetary-etap1-walka.mp4", 2.68, 4.44),
        "finisher":   ("planetary-etap5c-cios-skok-ki.mp4", 0.90, 2.18),
        "dodge":      ("planetary-etap1-walka.mp4", 4.55, 5.88),
        "guard":      ("planetary-etap1-walka.mp4", 8.85, 9.55),
        "hurt":       ("planetary-etap2-reakcje.mp4", 10.60, 11.28),
        "hurt_heavy": ("planetary-etap2-reakcje.mp4", 11.88, 13.02),
        "death":      ("planetary-etap2-reakcje.mp4", 13.44, 14.90),
        "shout":      ("planetary-etap2-reakcje.mp4", 18.18, 19.72),
    },
    "sage": {
        "atk1":       ("sage-etap1-walka.mp4", 0.88, 1.46),
        "atk2":       ("sage-etap1-walka.mp4", 1.90, 2.54),
        "atk3":       ("sage-etap4-walka-po-transformacji.mp4", 1.74, 2.34),
        "finisher":   ("sage-etap4-walka-po-transformacji.mp4", 2.76, 4.34),
        "dodge":      ("sage-etap4-walka-po-transformacji.mp4", 0.72, 1.18),
        "guard":      ("sage-etap1-walka.mp4", 8.88, 9.66),
        "hurt":       ("sage-etap5a-reakcje-ki.mp4", 1.85, 2.58),
        "hurt_heavy": ("sage-etap2-reakcje.mp4", 1.92, 2.68),
        "death":      ("sage-etap5a-reakcje-ki.mp4", 3.66, 5.02),
        "shout":      ("sage-etap5a-reakcje-ki.mp4", 8.90, 9.85),
    },
    "android": {
        "atk1":       ("android-etap4-walka-po-transformacji.mp4", 0.72, 1.36),
        "atk2":       ("android-etap4-walka-po-transformacji.mp4", 1.70, 2.28),
        "atk3":       ("android-etap4-walka-po-transformacji.mp4", 2.98, 4.52),
        "finisher":   ("android-etap4-walka-po-transformacji.mp4", 6.02, 8.38),
        "dodge":      ("android-etap4-walka-po-transformacji.mp4", 4.58, 5.92),
        "guard":      ("android-etap4-walka-po-transformacji.mp4", 8.76, 9.76),
        "hurt":       ("android-etap5a-reakcje-ki.mp4", 0.54, 1.20),
        "hurt_heavy": ("android-etap5a-reakcje-ki.mp4", 1.76, 2.90),
        "death":      ("android-etap5a-reakcje-ki.mp4", 3.46, 5.05),
        "shout":      ("android-etap5a-reakcje-ki.mp4", 8.12, 9.95),
    },
}

# Hot ElevenLabs SFX categories packed inside core-c101 (trimmed dead leading silence + crisp -14 LUFS gain)
HOT_DIRS = ["ui", "common", "status", "monsters/generic"]
# Additional specific ElevenLabs files that had >100ms leading silence or need instant core availability
HOT_EXTRA_FILES = [
    "legend/R.mp3",
    "legend/C1.mp3",
    "planetary/A1.mp3",
    "sage/B4.mp3",
    "sage/B9.mp3",
    "sage/C4.mp3",
    "steps/stone.mp3",
    "steps/wood.mp3",
    "crafting/craft.mp3",
    "crafting/harvest-wood.mp3",
    "crafting/harvest-ore.mp3",
    "development/dummy-hit.mp3",
    "development/forge.mp3",
    "development/ki-charge.mp3",
    "development/ki-source.mp3",
    "movement/water-enter.mp3",
    "movement/swim.mp3",
]


def run_ffmpeg_master(src: Path, dst: Path, start: float | None = None, end: float | None = None, trim_start: bool = True, target_i: float = -14.0) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    cmd = ["ffmpeg", "-y", "-v", "error"]
    if start is not None:
        cmd += ["-ss", f"{start:.3f}"]
    cmd += ["-i", str(src)]
    if start is not None and end is not None:
        cmd += ["-t", f"{max(0.15, end - start):.3f}"]
    filters = [
        "highpass=f=36",
    ]
    if trim_start:
        filters.append("silenceremove=start_periods=1:start_duration=0.01:start_threshold=-40dB:detection=peak")
    filters += [
        "afade=t=in:st=0:d=0.008",
        f"loudnorm=I={target_i}:TP=-1.0:LRA=9",
        "alimiter=limit=0.92:level=disabled",
    ]
    cmd += [
        "-vn",
        "-af", ",".join(filters),
        "-ar", "44100",
        "-ac", "2",
        "-b:a", "128k",
        str(dst),
    ]
    subprocess.run(cmd, check=True)


def main() -> None:
    if HERO_OUT.exists():
        shutil.rmtree(HERO_OUT)
    if HOT_OUT.exists():
        shutil.rmtree(HOT_OUT)

    hero_count = 0
    for race, clips in HERO_CLIPS.items():
        for cname, (vid_name, t0, t1) in clips.items():
            vid_path = VID_DIR / vid_name
            assert vid_path.exists(), f"Missing source video: {vid_path}"
            dst = HERO_OUT / race / f"{cname}.mp3"
            run_ffmpeg_master(vid_path, dst, start=t0, end=t1, trim_start=True, target_i=-13.5)
            hero_count += 1

    hot_files: set[str] = set()
    for d in HOT_DIRS:
        for p in sorted((SFX_SRC / d).glob("*.mp3")):
            hot_files.add(p.relative_to(SFX_SRC).as_posix())
    for rel in HOT_EXTRA_FILES:
        if (SFX_SRC / rel).exists():
            hot_files.add(rel)

    hot_count = 0
    for rel in sorted(hot_files):
        src = SFX_SRC / rel
        dst = HOT_OUT / rel
        # Keep UI clicks crisp and punchy without over-compressing short transients
        target_i = -13.0 if rel.startswith("ui/") else -14.0
        run_ffmpeg_master(src, dst, start=None, end=None, trim_start=True, target_i=target_i)
        hot_count += 1

    hero_mb = sum(p.stat().st_size for p in HERO_OUT.rglob("*.mp3")) / (1024 * 1024)
    hot_mb = sum(p.stat().st_size for p in HOT_OUT.rglob("*.mp3")) / (1024 * 1024)
    print(f"EXTRACTED {hero_count} original hero voice/combat clips ({hero_mb:.2f} MiB) -> {HERO_OUT}")
    print(f"MASTERED  {hot_count} hot ElevenLabs UI/combat/status/hurt clips ({hot_mb:.2f} MiB) -> {HOT_OUT}")


if __name__ == "__main__":
    main()
