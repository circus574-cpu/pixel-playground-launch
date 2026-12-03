#!/usr/bin/env python3
"""Eliminate ALL visible zone/border/polar/meridian seams on:
  1. ports/godot-isometric-world/regions/{pyra,verdant,aether,nexus}/map_art.png + minimap_hq.png
  2. ports/godot-isometric-world/atlas/planet_real_world.png + assets/map/globe-real-world.webp
  3. ports/godot-isometric-world/assets/map/globe-clouds.webp

Strictly preserves 1:1 sub-pixel alignment of every continent's coastline, roads, buildings,
and ATLAS_WORLD_AFFINE coordinates (ZERO coordinate drift).
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO = Path(__file__).resolve().parents[2]
ISO_ROOT = REPO / "ports" / "godot-isometric-world"
DEEP_OCEAN = np.array([20.0, 50.0, 82.0], dtype=np.float32)  # #143252 — matched in map_3d.gd & map_3d.gdshader


def _blur(arr: np.ndarray, radius: float) -> np.ndarray:
    img = Image.fromarray(np.clip(arr * 255.0, 0, 255).astype(np.uint8), mode="L")
    return np.asarray(img.filter(ImageFilter.GaussianBlur(radius=radius)), dtype=np.float32) / 255.0


def _blur_periodic_x(arr: np.ndarray, radius: float) -> np.ndarray:
    """Gaussian blur with horizontal wrap-around so U=0 and U=1 remain 100% seamless."""
    pad = max(16, int(math.ceil(radius * 3.0)))
    padded = np.concatenate([arr[:, -pad:], arr, arr[:, :pad]], axis=1)
    blurred = _blur(padded, radius)
    return blurred[:, pad : pad + arr.shape[1]]


def _detect_continent_land_mask(rgb: np.ndarray, land_id: str) -> np.ndarray:
    """Detect exact land + immediate coastal shallow shelf in regions/<land>/map_art.png."""
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    # Deep uniform ocean has high blue dominance and low brightness
    ocean_dist = np.sqrt(
        (r - 22.0) ** 2 + (g - 56.0) ** 2 + (b - 90.0) ** 2
    )
    blue_dom = b - np.maximum(r, g)
    is_deep_ocean = (blue_dom > 10.0) & (ocean_dist < 42.0) & (r < 52.0) & (g < 96.0)
    if land_id == "aether":
        # Aetheria snow/ice is bright white-blue, never dark ocean
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        is_deep_ocean = is_deep_ocean & (lum < 95.0)
    raw_land = (~is_deep_ocean).astype(np.float32)

    # Clear stray frame pixels near top/bottom/left/right outer 2% border where no continent exists
    h, w = raw_land.shape
    raw_land[: int(h * 0.03), :] = 0.0
    raw_land[int(h * 0.97) :, :] = 0.0
    raw_land[:, : int(w * 0.02)] = 0.0
    raw_land[:, int(w * 0.98) :] = 0.0

    # Clean tiny dust specks in outer ocean using blur threshold
    smooth = _blur(raw_land, 3.0)
    core_land = (smooth > 0.35).astype(np.float32)
    return core_land


def clean_continent_map_art(land_id: str) -> None:
    rdir = ISO_ROOT / "regions" / land_id
    art_path = rdir / "map_art.png"
    img = Image.open(art_path).convert("RGB")
    arr = np.asarray(img, dtype=np.float32)
    h, w, _ = arr.shape

    core_land = _detect_continent_land_mask(arr, land_id)
    # Soft coastal halo extending smoothly out from the coastline, then fading cleanly to unified DEEP_OCEAN
    near_shelf = _blur(core_land, 14.0)
    mid_shelf = _blur(core_land, 36.0)

    # Hard edge fade to 0.0 along the outer 6% frame so 3D Map mesh boundary is 100% invisible against ocean_node
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    edge_d = np.minimum(np.minimum(xx / w, (w - 1.0 - xx) / w), np.minimum(yy / h, (h - 1.0 - yy) / h))
    frame_keep = np.clip((edge_d - 0.02) / 0.06, 0.0, 1.0)
    frame_keep = frame_keep * frame_keep * (3.0 - 2.0 * frame_keep)

    # Keep 100% of original art inside land + immediate coastline, smoothly feather out into DEEP_OCEAN
    keep_art = np.clip(np.maximum(core_land, np.clip((near_shelf - 0.10) / 0.55, 0.0, 1.0)), 0.0, 1.0)
    keep_art = keep_art * frame_keep

    # Subtle natural deep-ocean bathymetry (lighter teal shelf near land, unified deep ocean far away)
    shelf_tint = np.array([34.0, 88.0, 122.0], dtype=np.float32)
    ocean_bg = (
        DEEP_OCEAN[None, None, :]
        + (shelf_tint - DEEP_OCEAN)[None, None, :] * (np.clip(mid_shelf * 1.15, 0.0, 0.58) * frame_keep)[..., None]
    )

    out = arr * keep_art[..., None] + ocean_bg * (1.0 - keep_art[..., None])
    out_img = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), mode="RGB")
    out_img.save(art_path, optimize=True)
    out_img.save(rdir / "minimap_hq.png", optimize=True)
    print(f"CLEANED continent map_art & minimap_hq: {land_id} (edge RGB={tuple(int(v) for v in out[0, 0])})")


def _build_seamless_planet_ocean(w: int, h: int) -> np.ndarray:
    """Generate 100% horizontally periodic & polar-smooth deep ocean with gentle painted bathymetry."""
    u = (np.arange(w, dtype=np.float32) / float(w)) * (2.0 * math.pi)  # 0..2pi exact wrap!
    v = (np.arange(h, dtype=np.float32) / float(h)) * math.pi  # 0..pi
    uu, vv = np.meshgrid(u, v)
    # Polar attenuation: 0 at poles, 1 near equator -> ZERO polar pinching or streaks!
    sin_v = np.sin(vv)
    polar_mask = np.clip((sin_v - 0.06) / 0.28, 0.0, 1.0)
    polar_mask = polar_mask * polar_mask * (3.0 - 2.0 * polar_mask)

    # Multi-octave periodic ocean currents/trenches (guaranteed seamless across U=0 <-> U=1)
    wave1 = np.sin(uu * 2.0 + np.cos(vv * 3.0) * 1.1) * np.cos(vv * 2.0 - 0.5)
    wave2 = np.cos(uu * 5.0 - vv * 4.0 + 0.7) * 0.5
    wave3 = np.sin(uu * 9.0 + vv * 7.0 + np.sin(uu * 3.0) * 0.8) * 0.25
    bathy = (wave1 * 0.55 + wave2 * 0.30 + wave3 * 0.15) * polar_mask

    # Gentle latitude warmth (slightly richer deep cobalt in mid-latitudes, cool slate-blue near poles)
    lat_cool = (1.0 - sin_v) * 0.35
    base = np.zeros((h, w, 3), dtype=np.float32)
    base[..., 0] = DEEP_OCEAN[0] - 2.0 + bathy * 4.5 + lat_cool * 4.0
    base[..., 1] = DEEP_OCEAN[1] - 3.0 + bathy * 8.5 + lat_cool * 6.0
    base[..., 2] = DEEP_OCEAN[2] - 2.0 + bathy * 11.0 + lat_cool * 8.0
    return np.clip(base, 0.0, 255.0)


def clean_planet_atlas_and_globe() -> None:
    atlas_path = ISO_ROOT / "atlas" / "planet_real_world.png"
    globe_path = ISO_ROOT / "assets" / "map" / "globe-real-world.webp"
    map_data = json.loads((ISO_ROOT / "data" / "map.json").read_text(encoding="utf-8"))
    islands_data = json.loads((ISO_ROOT / "data" / "islands.json").read_text(encoding="utf-8"))

    src_img = Image.open(atlas_path).convert("RGB")
    src = np.asarray(src_img, dtype=np.float32)
    h, w, _ = src.shape
    map_w = float(map_data.get("mapW", 2000.0))
    map_h = float(map_data.get("mapH", 1000.0))
    sx, sy = w / map_w, h / map_h

    # Start from a 100% seamless deep-ocean canvas (eliminates brown polar stripes & meridian border bars!)
    canvas = _build_seamless_planet_ocean(w, h)

    # 1. Composite all 4 continents 1:1 from their exact traced coastlines in map.json (ZERO drift!)
    continent_ids = {"verdant", "aether", "pyra", "nexus"}
    all_land_mask = np.zeros((h, w), dtype=np.float32)

    for reg in map_data.get("regions", []):
        rid = str(reg.get("id", ""))
        if rid not in continent_ids:
            continue
        outline = reg.get("outline", [])
        if not outline:
            continue
        mask_img = Image.new("L", (w, h), 0)
        draw = ImageDraw.Draw(mask_img)
        pts = [(float(pt[0]) * sx, float(pt[1]) * sy) for pt in outline]
        for shift_x in (-w, 0, w):
            draw.polygon([(x + shift_x, y) for (x, y) in pts], fill=255)
        poly = np.asarray(mask_img, dtype=np.float32) / 255.0
        all_land_mask = np.maximum(all_land_mask, poly)

        # Soft natural bathymetric coastal shelf around the continent (no bright cyan sticker halo!)
        shelf_wide = _blur_periodic_x(poly, 22.0)
        shelf_tight = _blur_periodic_x(poly, 8.0)
        shelf_col = np.array([34.0, 92.0, 128.0], dtype=np.float32)
        shallow_col = np.array([48.0, 122.0, 152.0], dtype=np.float32)
        canvas = canvas * (1.0 - (shelf_wide * 0.42)[..., None]) + shelf_col[None, None, :] * (shelf_wide * 0.42)[..., None]
        canvas = canvas * (1.0 - (shelf_tight * 0.34)[..., None]) + shallow_col[None, None, :] * (shelf_tight * 0.34)[..., None]

        # Crisp yet softly feathered interior transfer from canonical painted continent art
        eroded = np.clip((_blur_periodic_x(poly, 2.0) - 0.16) / 0.68, 0.0, 1.0)
        # Clean away any 1-3px dark border artifact from original scan right at x=0 / x=w-1
        edge_clean = np.ones((h, w), dtype=np.float32)
        edge_fade = np.linspace(0.0, 1.0, 10, dtype=np.float32)
        edge_fade = edge_fade * edge_fade * (3.0 - 2.0 * edge_fade)
        edge_clean[:, :10] = edge_fade[None, :]
        edge_clean[:, -10:] = edge_fade[::-1][None, :]
        eroded *= edge_clean
        canvas = canvas * (1.0 - eroded[..., None]) + src * eroded[..., None]

    # 2. Paint crisp, hand-crafted painterly silhouettes for all 6 archipelago islands from data/islands.json!
    theme_palettes = {
        "verdant": (np.array([62.0, 108.0, 48.0], dtype=np.float32), np.array([124.0, 152.0, 74.0], dtype=np.float32), np.array([42.0, 74.0, 34.0], dtype=np.float32)),
        "pyra": (np.array([134.0, 62.0, 34.0], dtype=np.float32), np.array([196.0, 102.0, 44.0], dtype=np.float32), np.array([64.0, 30.0, 22.0], dtype=np.float32)),
        "aether": (np.array([176.0, 204.0, 226.0], dtype=np.float32), np.array([236.0, 245.0, 252.0], dtype=np.float32), np.array([110.0, 138.0, 166.0], dtype=np.float32)),
        "nexus": (np.array([134.0, 122.0, 102.0], dtype=np.float32), np.array([186.0, 174.0, 146.0], dtype=np.float32), np.array([76.0, 72.0, 66.0], dtype=np.float32)),
    }
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    for idx, isl in enumerate(islands_data.get("islands", [])):
        ap = isl.get("atlas_pos", [1000.0, 500.0])
        ix = float(ap[0]) * sx
        iy = float(ap[1]) * sy
        iy_draw = max(46.0, min(h - 46.0, iy))
        theme = str(isl.get("theme", "verdant"))
        c_low, c_high, c_ink = theme_palettes.get(theme, theme_palettes["verdant"])

        dx = xx - ix
        dx = np.where(dx > w * 0.5, dx - w, dx)
        dx = np.where(dx < -w * 0.5, dx + w, dx)
        dy = yy - iy_draw
        seed = float(idx + 1) * 2.31
        rot = 0.45 * math.sin(seed * 1.4)
        cr, sr = math.cos(rot), math.sin(rot)
        rx_p = dx * cr - dy * sr
        ry_p = dx * sr + dy * cr
        ang = np.arctan2(ry_p, rx_p)
        rx = 22.0 + 3.5 * math.sin(seed * 2.1)
        ry = 15.0 + 2.5 * math.cos(seed * 1.7)
        lobe = (
            1.0
            + 0.13 * np.sin(ang * 2.0 + seed)
            + 0.10 * np.cos(ang * 3.0 - seed * 1.7)
            + 0.06 * np.sin(ang * 5.0 + seed * 0.9)
            + 0.04 * np.cos(ang * 7.0 - seed * 2.4)
        )
        dist_main = np.sqrt((rx_p / (rx * lobe)) ** 2 + (ry_p / (ry * lobe)) ** 2)
        sat_dx = rx_p - rx * 0.88 * math.cos(seed)
        sat_dy = ry_p - ry * 0.72 * math.sin(seed)
        dist_sat = np.sqrt((sat_dx / 8.5) ** 2 + (sat_dy / 6.5) ** 2)
        dist = np.minimum(dist_main, dist_sat)

        not_cont = 1.0 - np.clip(_blur_periodic_x(all_land_mask, 6.0), 0.0, 1.0)
        shelf = np.clip((1.52 - dist) / 0.62, 0.0, 1.0) * not_cont
        shelf = shelf * shelf * (3.0 - 2.0 * shelf)
        land_f = np.clip((1.01 - dist) / 0.07, 0.0, 1.0) * not_cont
        elev = np.clip(1.0 - dist * 0.92, 0.0, 1.0)
        ridge = 0.5 + 0.5 * np.sin(rx_p * 0.24 - ry_p * 0.20 + seed) * np.cos(rx_p * 0.14 + ry_p * 0.28)
        hill = 0.84 + 0.30 * ridge

        shelf_col = np.array([38.0, 108.0, 140.0], dtype=np.float32)
        canvas = canvas * (1.0 - (shelf * 0.44)[..., None]) + shelf_col[None, None, :] * (shelf * 0.44)[..., None]

        isl_rgb = (c_low[None, None, :] + (c_high - c_low)[None, None, :] * np.power(elev, 0.75)[..., None]) * hill[..., None]
        coast_ink = np.clip((1.02 - dist) * (dist - 0.86) * 28.0, 0.0, 1.0) * land_f
        isl_rgb = isl_rgb * (1.0 - coast_ink[..., None] * 0.45) + c_ink[None, None, :] * (coast_ink[..., None] * 0.45)
        canvas = canvas * (1.0 - land_f[..., None]) + isl_rgb * land_f[..., None]

    # Verify horizontal wrap-seam difference is near 0!
    seam_diff = float(np.abs(canvas[:, 0, :] - canvas[:, -1, :]).mean())
    pole_top_rgb = tuple(int(v) for v in canvas[0, w // 2])
    pole_bot_rgb = tuple(int(v) for v in canvas[-1, w // 2])

    out_img = Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8), mode="RGB")
    out_img.save(atlas_path, optimize=True)
    out_img.save(globe_path, format="WEBP", quality=93, method=6)
    print(
        f"CLEANED planet_real_world & globe-real-world: meridian_diff={seam_diff:.2f}, "
        f"north_pole={pole_top_rgb}, south_pole={pole_bot_rgb}"
    )


def clean_globe_clouds() -> None:
    clouds_path = ISO_ROOT / "assets" / "map" / "globe-clouds.webp"
    if not clouds_path.exists():
        return
    img = Image.open(clouds_path).convert("L")
    arr = np.asarray(img, dtype=np.float32) / 255.0
    h, w = arr.shape

    # Exact seamless horizontal tile crossfade: fold right tail onto left head, then resample back to w!
    blend_w = max(64, int(w * 0.08))
    core = arr[:, : w - blend_w].copy()
    tail = arr[:, w - blend_w :].copy()
    t = np.linspace(0.0, 1.0, blend_w, dtype=np.float32)[None, :]
    t = t * t * (3.0 - 2.0 * t)
    core[:, :blend_w] = tail * (1.0 - t) + core[:, :blend_w] * t
    core_img = Image.fromarray(np.clip(core * 255.0, 0, 255).astype(np.uint8), mode="L")
    arr = np.asarray(core_img.resize((w, h), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0

    # Fade clouds smoothly near north/south poles so no polar pinch artifacts appear
    v = np.linspace(0.0, math.pi, h, dtype=np.float32)[:, None]
    pole_fade = np.clip((np.sin(v) - 0.06) / 0.26, 0.0, 1.0)
    pole_fade = pole_fade * pole_fade * (3.0 - 2.0 * pole_fade)
    arr *= pole_fade

    seam_diff = float(np.abs(arr[:, 0] - arr[:, -1]).mean() * 255.0)
    out_img = Image.fromarray(np.clip(arr * 255.0, 0, 255).astype(np.uint8), mode="L")
    out_img.save(clouds_path, format="WEBP", quality=90, method=6)
    print(f"CLEANED globe-clouds.webp: meridian_diff={seam_diff:.2f}")


def main() -> None:
    for land_id in ("pyra", "verdant", "aether", "nexus"):
        clean_continent_map_art(land_id)
    clean_planet_atlas_and_globe()
    clean_globe_clouds()


if __name__ == "__main__":
    main()
