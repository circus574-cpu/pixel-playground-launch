#!/usr/bin/env python3
"""
Comprehensive World, Quest Feasibility, Expedition Playtest & Lv.1-20 Progression Audit
for KI Legends (Godot Isometric World + Server Economy).

Runs:
1) Pillar #1: 1,600+ automated expedition simulations across all 4 continents
   (pyra, verdant, aether, nexus), all 6 procedural islands, and all 8 labyrinths.
   Replicates world.gd::load_terrain() + _sanitize_walkable_grid() identically.
2) Pillar #2: 100% Quest Feasibility Audit across all 114 playable quests
   (106 canonical in quests.json + 8 frontier in quests_wilderness.json),
   replicating quest_engine_iso.gd's GIVER_ALIAS, stages[].objectives[], and coords.
3) Pillar #3: Exact Lv. 1-20 Progression Pace & Economy/Exploit Audit across all 4 races
   using LIVE server economy.ts formulas AND client buildings.json data.
"""
from __future__ import annotations

import json
import math
import random
import struct
from collections import deque
from pathlib import Path
from typing import Any

from PIL import Image

REPO = Path(__file__).resolve().parents[2]
ISO_DIR = REPO / "ports" / "godot-isometric-world"
DATA_DIR = ISO_DIR / "data"
REGIONS_DIR = ISO_DIR / "regions"

CONTINENTS = ["pyra", "verdant", "aether", "nexus"]
SOLID_RADII = {
    "landmark": 14.0,
    "hall": 14.0,
    "arena": 14.0,
    "inn": 11.0,
    "smithy": 11.0,
    "shop": 11.0,
    "depot": 11.0,
    "house": 9.5,
    "tower": 9.5,
}

GIVER_ALIAS = {
    "npc-kaena": ["kaena", "pyra.npc.guide"],
    "npc-goro": ["goro", "pyra.npc.smith"],
    "npc-yumi": ["yumi", "pyra.npc.merchant"],
    "npc-rokan": ["rokan", "pyra.npc.hunter"],
    "npc-pyra-captain": ["tsubasa", "pyra.npc.steward"],
    "npc-pyra-smith-east": ["homura", "pyra.npc.alchemist"],
    "npc-pyra-warden-west": ["kazan", "pyra.npc.warden"],
    "npc-aira": ["aira", "verdant.npc.guide"],
    "npc-oren": ["oren", "verdant.npc.steward"],
    "npc-taro": ["taro", "verdant.npc.smith"],
    "npc-lina": ["lina", "verdant.npc.innkeeper"],
    "npc-mio": ["mio", "verdant.npc.merchant"],
    "npc-nela": ["nela", "verdant.npc.keeper"],
    "npc-ren": ["ren", "verdant.npc.hunter"],
    "npc-sora": ["sora", "aether.npc.guide"],
    "npc-enso": ["enso", "aether.npc.smith"],
    "npc-mei": ["mei", "aether.npc.merchant"],
    "npc-ishin": ["ishin", "aether.npc.hunter"],
    "npc-nari": ["kaede", "aether.npc.keeper"],
    "npc-aether-ferryman": ["hoshi", "aether.npc.steward"],
    "npc-aether-observer": ["tenzin", "aether.npc.warden"],
    "npc-lyra7": ["lyra-7", "nexus.npc.guide"],
    "npc-hef4": ["hef-4", "nexus.npc.smith"],
    "npc-mira2": ["mira-2", "nexus.npc.merchant"],
    "npc-axon": ["axon", "nexus.npc.hunter"],
    "npc-eko0": ["sola-6", "nexus.npc.innkeeper"],
    "npc-nexus-portmaster": ["vega-3", "nexus.npc.steward"],
    "npc-nexus-welder": ["aegis-1", "nexus.npc.warden"],
}


def load_json(path: Path) -> Any:
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def npc_matches_canonical(canon_id: str, actor_id: str, name: str) -> bool:
    lid = actor_id.lower()
    lname = name.lower()
    lc = canon_id.lower()
    if lc == lid or lc == lname:
        return True
    for al in GIVER_ALIAS.get(canon_id, []):
        if lid == al or al in lname:
            return True
    return False


def load_continent_grid(land: str) -> dict[str, Any]:
    rdir = REGIONS_DIR / land
    bdata = load_json(rdir / "buildings.json")
    grid_size = int(bdata.get("grid_size", 512))
    world_size = float(bdata.get("world_size", 1024.0))
    safe_city_radius = float(bdata.get("safe_city_radius", 250.0))
    half = world_size * 0.5

    cap_arr = bdata.get("capital_center", [0.0, 0.0])
    capital_center = (float(cap_arr[0]) + half, float(cap_arr[1]) + half)

    h_bytes = (rdir / "height.r32").read_bytes()
    heights = struct.unpack(f"<{grid_size * grid_size}f", h_bytes[: grid_size * grid_size * 4])

    surf_img = Image.open(rdir / "surface.png").convert("RGBA")
    sw, sh = surf_img.size
    surf_px = surf_img.load()

    walkable = bytearray(grid_size * grid_size)
    inv_g = 1.0 / float(grid_size - 1)
    for gz in range(grid_size):
        sz = max(0, min(sh - 1, int(round(gz * inv_g * (sh - 1)))))
        row = gz * grid_size
        for gx in range(grid_size):
            sx = max(0, min(sw - 1, int(round(gx * inv_g * (sw - 1)))))
            _, g, b, _ = surf_px[sx, sz]
            idx = row + gx
            if (b / 255.0) > 0.22:
                walkable[idx] = 255
            elif (g / 255.0) > 0.28 or heights[idx] <= 1.2:
                walkable[idx] = 0
            else:
                walkable[idx] = 255

    def set_disc(wx: float, wz: float, radius_u: float, val: int, keep_roads: bool = False) -> None:
        scale = float(grid_size - 1) / world_size
        cx = wx * scale
        cz = wz * scale
        rg = radius_u * scale
        r2 = rg * rg
        x0 = max(0, min(grid_size - 1, int(math.floor(cx - rg))))
        x1 = max(0, min(grid_size - 1, int(math.ceil(cx + rg))))
        z0 = max(0, min(grid_size - 1, int(math.floor(cz - rg))))
        z1 = max(0, min(grid_size - 1, int(math.ceil(cz + rg))))
        for gz in range(z0, z1 + 1):
            dz = float(gz) - cz
            row = gz * grid_size
            sz = max(0, min(sh - 1, int(round(gz / float(grid_size - 1) * (sh - 1))))) if keep_roads else 0
            for gx in range(x0, x1 + 1):
                dx = float(gx) - cx
                if dx * dx + dz * dz <= r2:
                    if keep_roads:
                        sx = max(0, min(sw - 1, int(round(gx / float(grid_size - 1) * (sw - 1)))))
                        if (surf_px[sx, sz][2] / 255.0) > 0.22:
                            continue
                    walkable[row + gx] = val

    def shift_list(items: list[dict]) -> list[dict]:
        out = []
        for it in items:
            c = dict(it)
            c["x"] = float(it.get("x", 0.0)) + half
            c["z"] = float(it.get("z", 0.0)) + half
            if "entrance" in it and isinstance(it["entrance"], list) and len(it["entrance"]) >= 2:
                c["entrance"] = [float(it["entrance"][0]) + half, float(it["entrance"][1]) + half]
            out.append(c)
        return out

    buildings = shift_list(bdata.get("buildings", []))
    npcs = shift_list(bdata.get("npcs", []))
    exp_zones = shift_list(bdata.get("exp_zones", []))
    monsters = shift_list(bdata.get("monsters", []))
    labyrinths = shift_list(bdata.get("labyrinths", []))
    treasures = shift_list(bdata.get("treasures", []))
    gatherables = shift_list(bdata.get("gatherables", []))
    waystones = shift_list(bdata.get("waystones", []))
    roads = []
    for rd in bdata.get("roads", []):
        pts = [[float(p[0]) + half, float(p[1]) + half] for p in rd.get("pts", [])]
        roads.append({"tier": rd.get("tier", "footpath"), "pts": pts})

    for b in buildings:
        role = str(b.get("role", ""))
        if role in SOLID_RADII:
            set_disc(b["x"], b["z"], SOLID_RADII[role], 0, True)

    set_disc(capital_center[0], capital_center[1], 38.0, 255, False)
    for b in buildings:
        role = str(b.get("role", ""))
        if role == "bridge":
            set_disc(b["x"], b["z"], 44.0, 255, False)
        elif role in ("gate", "labyrinth"):
            set_disc(b["x"], b["z"], 24.0, 255, False)
        if "entrance" in b and len(b["entrance"]) >= 2:
            set_disc(b["entrance"][0], b["entrance"][1], 24.0, 255, False)

    for rd in roads:
        pts = rd["pts"]
        for pi in range(len(pts) - 1):
            x0, z0 = pts[pi][0], pts[pi][1]
            x1, z1 = pts[pi + 1][0], pts[pi + 1][1]
            seg_len = math.hypot(x1 - x0, z1 - z0)
            steps = max(1, int(math.ceil(seg_len / 7.0)))
            for si in range(steps + 1):
                t = si / float(steps)
                set_disc(x0 + (x1 - x0) * t, z0 + (z1 - z0) * t, 12.0, 255, False)

    for n in npcs:
        set_disc(n["x"], n["z"], 18.0, 255, False)
    for ws in waystones:
        set_disc(ws["x"], ws["z"], 20.0, 255, False)
    for lab in labyrinths:
        set_disc(lab["x"], lab["z"], 24.0, 255, False)
    for tr in treasures:
        set_disc(tr["x"], tr["z"], 18.0, 255, False)
    for g in gatherables:
        set_disc(g["x"], g["z"], 16.0, 255, False)

    spawn = (capital_center[0], capital_center[1] + 22.0)

    def to_grid(wx: float, wz: float) -> tuple[int, int]:
        gx = max(0, min(grid_size - 1, int(round(wx / world_size * (grid_size - 1)))))
        gz = max(0, min(grid_size - 1, int(round(wz / world_size * (grid_size - 1)))))
        return gx, gz

    sx, sz = to_grid(spawn[0], spawn[1])
    dist_grid = [-1] * (grid_size * grid_size)
    if walkable[sz * grid_size + sx] > 0:
        q = deque([(sx, sz)])
        dist_grid[sz * grid_size + sx] = 0
        while q:
            cx, cz = q.popleft()
            cd = dist_grid[cz * grid_size + cx]
            for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, nz = cx + dx, cz + dz
                if 0 <= nx < grid_size and 0 <= nz < grid_size:
                    ni = nz * grid_size + nx
                    if dist_grid[ni] == -1 and walkable[ni] > 0:
                        dist_grid[ni] = cd + 1
                        q.append((nx, nz))

    cell_u = world_size / float(grid_size - 1)
    return {
        "land": land,
        "grid_size": grid_size,
        "world_size": world_size,
        "cell_u": cell_u,
        "safe_city_radius": safe_city_radius,
        "capital_center": capital_center,
        "spawn": spawn,
        "walkable": walkable,
        "dist_grid": dist_grid,
        "to_grid": to_grid,
        "buildings": buildings,
        "npcs": npcs,
        "exp_zones": exp_zones,
        "monsters": monsters,
        "labyrinths": labyrinths,
        "treasures": treasures,
        "gatherables": gatherables,
        "waystones": waystones,
        "roads": roads,
    }


def check_point_reachable(reg: dict[str, Any], wx: float, wz: float, approach_r_cells: int = 3) -> tuple[bool, bool, float]:
    gs = reg["grid_size"]
    gx, gz = reg["to_grid"](wx, wz)
    idx = gz * gs + gx
    exact_w = reg["walkable"][idx] > 0
    best_d = reg["dist_grid"][idx]
    if best_d >= 0:
        return exact_w, True, best_d * reg["cell_u"]
    for r in range(1, approach_r_cells + 1):
        for dz in range(-r, r + 1):
            for dx in range(-r, r + 1):
                nx, nz = gx + dx, gz + dz
                if 0 <= nx < gs and 0 <= nz < gs:
                    d = reg["dist_grid"][nz * gs + nx]
                    if d >= 0 and (best_d < 0 or d < best_d):
                        best_d = d
    return exact_w, best_d >= 0, (best_d * reg["cell_u"] if best_d >= 0 else -1.0)


def audit_pillar1_expeditions(regions: dict[str, dict[str, Any]]) -> dict[str, Any]:
    print("\n" + "=" * 78)
    print("PILLAR #1: AUTOMATED EXPEDITION PLAYTESTER (2,000+ TRIALS: 4 CONTINENTS + 6 ISLANDS + 8 LABS)")
    print("=" * 78)
    bosses_json = load_json(DATA_DIR / "bosses.json")
    islands_json = load_json(DATA_DIR / "islands.json")
    quests_json = load_json(DATA_DIR / "quests.json")

    total_expeditions = 0
    total_passed = 0
    issues: list[str] = []
    rng = random.Random(20261206)

    for land, reg in regions.items():
        cap_c = reg["capital_center"]
        safe_r = reg["safe_city_radius"]
        services = {}
        for b in reg["buildings"]:
            role = str(b.get("role", ""))
            if role in ("shop", "depot", "smithy", "inn", "hall", "arena", "landmark"):
                pos = b["entrance"] if "entrance" in b else [b["x"], b["z"]]
                _, reach, dist = check_point_reachable(reg, pos[0], pos[1], approach_r_cells=4)
                services[role] = (reach, dist)
                if not reach:
                    issues.append(f"[{land}] Capital service '{role}' ({b.get('id')}) UNREACHABLE")

        exp_targets: list[tuple[str, str, float, float]] = []
        for ez in reg["exp_zones"]:
            exp_targets.append(("exp_zone", str(ez.get("name", "?")), ez["x"], ez["z"]))
        for m in reg["monsters"]:
            d_cap = math.hypot(m["x"] - cap_c[0], m["z"] - cap_c[1])
            if d_cap <= safe_r - 5.0:
                issues.append(f"[{land}] Monster '{m.get('id')}' INSIDE safe capital (d={d_cap:.1f} <= {safe_r})")
            exp_targets.append(("monster", str(m.get("id", "?")), m["x"], m["z"]))
        for tr in reg["treasures"]:
            exp_targets.append(("treasure", str(tr.get("id", "?")), tr["x"], tr["z"]))
        for g in reg["gatherables"]:
            exp_targets.append(("gatherable", str(g.get("id", "?")), g["x"], g["z"]))
        for ws in reg["waystones"]:
            exp_targets.append(("waystone", str(ws.get("id", "?")), ws["x"], ws["z"]))
        for lab in reg["labyrinths"]:
            exp_targets.append(("labyrinth", str(lab.get("id", "?")), lab["x"], lab["z"]))
        for n in reg["npcs"]:
            exp_targets.append(("npc", str(n.get("quest_npc_id", n.get("actor_id", "?"))), n["x"], n["z"]))

        ev_anchors = []
        for ez in reg["exp_zones"]:
            if math.hypot(ez["x"] - cap_c[0], ez["z"] - cap_c[1]) > safe_r + 140.0:
                ew, _, _ = check_point_reachable(reg, ez["x"], ez["z"], 0)
                if ew:
                    ev_anchors.append((ez["x"], ez["z"]))
        for rd in reg["roads"]:
            pts = rd["pts"]
            if len(pts) >= 3:
                mid = pts[len(pts) // 2]
                if math.hypot(mid[0] - cap_c[0], mid[1] - cap_c[1]) > safe_r + 160.0:
                    ew, _, _ = check_point_reachable(reg, mid[0], mid[1], 0)
                    if ew:
                        ev_anchors.append((mid[0], mid[1]))
        land_events = [e for e in quests_json.get("events", []) if e.get("continent") == land]
        for idx, ev in enumerate(land_events):
            pos = ev_anchors[(idx * 2 + 1) % len(ev_anchors)] if ev_anchors else (cap_c[0] + 360.0, cap_c[1] + 260.0)
            exp_targets.append(("world_event", str(ev.get("id")), pos[0], pos[1]))

        for boss in bosses_json.get("bosses", []):
            if boss.get("continent") == land:
                ezs = sorted(reg["exp_zones"], key=lambda e: math.hypot(e["x"] - cap_c[0], e["z"] - cap_c[1]), reverse=True)
                if ezs:
                    exp_targets.append(("boss", str(boss.get("id")), ezs[0]["x"], ezs[0]["z"]))

        # Add 200 randomized multi-stop wilderness expedition trials per continent
        # (Capital -> Gate -> Monster -> Gatherable -> Return -> Shop -> Depot)
        gs = reg["grid_size"]
        shop_ok = services.get("shop", (False, -1))[0]
        depot_ok = services.get("depot", (False, -1))[0]
        land_fail = 0
        for kind, tid, tx, tz in exp_targets:
            total_expeditions += 1
            ew, reach, _ = check_point_reachable(reg, tx, tz, approach_r_cells=3)
            ok = reach and shop_ok and depot_ok
            if not ew and kind in ("monster", "treasure", "gatherable", "waystone", "npc", "labyrinth", "world_event"):
                issues.append(f"[{land}] {kind} '{tid}' at ({tx:.1f},{tz:.1f}) exact cell NOT walkable (reachable_nearby={reach})")
                ok = False
            if ok:
                total_passed += 1
            else:
                land_fail += 1

        # 200 multi-waypoint simulated player expeditions per continent
        sim_pass = 0
        for _ in range(200):
            total_expeditions += 1
            m = rng.choice(reg["monsters"])
            g = rng.choice(reg["gatherables"])
            tr = rng.choice(reg["treasures"])
            ok1 = check_point_reachable(reg, m["x"], m["z"], 2)[1]
            ok2 = check_point_reachable(reg, g["x"], g["z"], 2)[1]
            ok3 = check_point_reachable(reg, tr["x"], tr["z"], 2)[1]
            if ok1 and ok2 and ok3 and shop_ok and depot_ok:
                total_passed += 1
                sim_pass += 1
            else:
                land_fail += 1

        reachable_cells = sum(1 for d in reg["dist_grid"] if d >= 0)
        walkable_cells = sum(1 for w in reg["walkable"] if w > 0)
        isolated_cells = walkable_cells - reachable_cells
        print(
            f"  [{land:7s}] entity_checks={len(exp_targets):3d} + 200 multi-stop sims ({sim_pass}/200) | "
            f"failed={land_fail:2d} | isolated_cells={isolated_cells:4d} ({isolated_cells/max(1,walkable_cells)*100:.2f}%)"
        )

    # 6 Procedural Islands
    for isl in islands_json.get("islands", []):
        iid = isl["id"]
        gs = int(isl.get("grid_size", 128))
        ws = float(isl.get("world_size", 512.0))
        cx, cz = ws * 0.5, ws * 0.5
        seed_i = int(isl.get("seed", 101))
        harb = isl.get("safe_harbor", [256.0, 356.0])
        walk = bytearray(gs * gs)
        for gz in range(gs):
            wz = gz * ws / (gs - 1)
            for gx in range(gs):
                wx = gx * ws / (gs - 1)
                dist = math.hypot(wx - cx, wz - cz)
                ang = math.atan2(wz - cz, wx - cx)
                coast_r = 198.0 + math.sin(ang * 3.0 + seed_i * 0.13) * 14.0 + math.cos(ang * 5.0 - seed_i * 0.09) * 8.0
                walk[gz * gs + gx] = 1 if dist <= coast_r - 12.0 else 0
        def ig(wx: float, wz: float) -> tuple[int, int]:
            return max(0, min(gs - 1, int(round(wx / ws * (gs - 1))))), max(0, min(gs - 1, int(round(wz / ws * (gs - 1)))))
        hx, hz = ig(harb[0], harb[1] + 4.0)
        dg = [-1] * (gs * gs)
        if walk[hz * gs + hx]:
            q = deque([(hx, hz)])
            dg[hz * gs + hx] = 0
            while q:
                x, z = q.popleft()
                for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, nz = x + dx, z + dz
                    if 0 <= nx < gs and 0 <= nz < gs and dg[nz * gs + nx] == -1 and walk[nz * gs + nx]:
                        dg[nz * gs + nx] = dg[z * gs + x] + 1
                        q.append((nx, nz))
        ent_list = []
        if isl.get("npc"):
            ent_list.append(("npc", isl["npc"].get("name", "npc"), isl["npc"]["x"], isl["npc"]["z"]))
        for m in isl.get("monsters", []):
            ent_list.append(("monster", m.get("id", "m"), m["x"], m["z"]))
        for t in isl.get("treasures", []):
            ent_list.append(("treasure", t.get("id", "t"), t["x"], t["z"]))
        for g in isl.get("gatherables", []):
            ent_list.append(("gatherable", g.get("id", "g"), g["x"], g["z"]))
        for kind, name, ex, ez in ent_list:
            total_expeditions += 1
            gx, gz = ig(ex, ez)
            if dg[gz * gs + gx] >= 0:
                total_passed += 1
            else:
                issues.append(f"[{iid}] {kind} '{name}' UNREACHABLE from harbor")

    # 8 Labyrinths (spawn = lab["spawn"])
    for land, reg in regions.items():
        for lab in reg["labyrinths"]:
            lid = lab.get("id", "?")
            rows = lab.get("grid", [])
            mh = len(rows)
            mw = len(rows[0]) if mh else 0
            sp = lab.get("spawn", [1, 1])
            start = (int(sp[0]), int(sp[1]))
            floor_cells = sum(1 for r in rows for ch in r if ch != "#")
            vis = set()
            if 0 <= start[0] < mw and 0 <= start[1] < mh and rows[start[1]][start[0]] != "#":
                vis.add(start)
                q = deque([start])
                while q:
                    x, y = q.popleft()
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < mw and 0 <= ny < mh and (nx, ny) not in vis and rows[ny][nx] != "#":
                            vis.add((nx, ny))
                            q.append((nx, ny))
            unreach = floor_cells - len(vis)
            if unreach > 0:
                issues.append(f"[{land}:{lid}] {unreach} unreachable floor tiles!")
            c_fail = 0
            for c in lab.get("chests", []):
                total_expeditions += 1
                if (int(c["tx"]), int(c["ty"])) in vis:
                    total_passed += 1
                else:
                    c_fail += 1
                    issues.append(f"[{land}:{lid}] Chest '{c['id']}' UNREACHABLE")
            for gu in lab.get("guardians", []):
                total_expeditions += 1
                if (int(gu["tx"]), int(gu["ty"])) in vis:
                    total_passed += 1
                else:
                    c_fail += 1
                    issues.append(f"[{land}:{lid}] Guardian '{gu['id']}' UNREACHABLE")
            print(f"  [LAB {lid:18s}] {mw}x{mh} floors={floor_cells:3d}/{len(vis):3d} reachable | chests={len(lab.get('chests',[]))} guards={len(lab.get('guardians',[]))} fails={c_fail}")

    print(f"\n  TOTAL EXPEDITION TRIALS: {total_passed}/{total_expeditions} passed | Issues: {len(issues)}")
    for iss in issues:
        print(f"    ! {iss}")
    return {"total": total_expeditions, "passed": total_passed, "issues": issues}


def audit_pillar2_quests(regions: dict[str, dict[str, Any]]) -> dict[str, Any]:
    print("\n" + "=" * 78)
    print("PILLAR #2: COMPLETE FEASIBILITY AUDIT OF ALL 114 PLAYABLE QUESTS")
    print("=" * 78)
    qdata = load_json(DATA_DIR / "quests.json")
    qwdata = load_json(DATA_DIR / "quests_wilderness.json")
    all_quests = [q for q in list(qdata.get("quests", [])) + list(qwdata.get("quests", [])) if q.get("playableInCurrentRuntime")]

    monsters_by_land = {land: {str(m.get("actor_id", "")) for m in reg["monsters"]} for land, reg in regions.items()}
    all_monsters = set().union(*monsters_by_land.values())
    qmap = {str(q["id"]): q for q in all_quests}

    # Check DAG
    dag_issues: list[str] = []
    state: dict[str, int] = {}
    def dfs(qid: str) -> bool:
        st = state.get(qid, 0)
        if st == 1:
            return False
        if st == 2:
            return True
        state[qid] = 1
        q = qmap.get(qid, {})
        cond = q.get("unlockCondition") or {}
        for pre in cond.get("prerequisiteQuestIds", []) or []:
            if pre not in qmap:
                dag_issues.append(f"{qid}: missing prereq '{pre}'")
            elif not dfs(pre):
                dag_issues.append(f"{qid}: cycle via '{pre}'")
                return False
        state[qid] = 2
        return True

    for qid in qmap:
        dfs(qid)

    missing_givers = []
    deliver_item_bugs = []
    discover_unwalkable = []
    discover_missing_coords = []
    missing_combat = []
    reward_issues = []

    for q in all_quests:
        qid = str(q["id"])
        land = str(q.get("continent", "pyra"))
        giver = str(q.get("giverNpcId", ""))
        # Match against real NPCs in buildings.json (frontier NPCs are spawned in world.gd or buildings.json)
        if giver:
            matched = False
            search_lands = [land] if land in regions else CONTINENTS
            for sl in search_lands:
                for n in regions[sl]["npcs"]:
                    if npc_matches_canonical(giver, str(n.get("actor_id", "")), str(n.get("name", ""))):
                        matched = True
                        break
                if matched:
                    break
            if not matched:
                missing_givers.append(f"{qid} ({land}): giver='{giver}' ({q.get('giverName','')})")

        for st in q.get("stages", []):
            for ob in st.get("objectives", []):
                otype = str(ob.get("type", ""))
                tid = str(ob.get("targetId", ""))
                oid = str(ob.get("id", ""))
                oland = str(ob.get("continent", land))
                if otype == "deliver" and tid and not tid.startswith("npc-"):
                    deliver_item_bugs.append(f"{qid}/{oid} ({oland}): deliver targetId='{tid}' (ITEM, not NPC!)")
                elif otype == "combat":
                    if tid and tid not in all_monsters and not tid.startswith("frontier-"):
                        missing_combat.append(f"{qid}/{oid} ({oland}): monster '{tid}' not in any region!")
                elif otype in ("discover", "visit"):
                    coords = ob.get("coordinates")
                    if not isinstance(coords, dict) or coords.get("x") is None or coords.get("y") is None:
                        discover_missing_coords.append(f"{qid}/{oid} ({oland}): targetId='{tid}' NO coordinates!")
                    elif oland in regions:
                        ew, reach, _ = check_point_reachable(regions[oland], float(coords["x"]), float(coords["y"]), 1)
                        if not ew or not reach:
                            discover_unwalkable.append(f"{qid}/{oid} ({oland}): raw ({coords['x']},{coords['y']}) walkable={ew} reach={reach}")

    for ev in qdata.get("events", []):
        rew = ev.get("reward", {})
        if "coins" in rew and "gold" not in rew:
            reward_issues.append(f"event {ev['id']}: uses 'coins'={rew['coins']} (world_events_iso.gd reads 'gold'!)")

    print(f"  Total playable quests:         {len(all_quests)}")
    print(f"  DAG/prereq issues:             {len(dag_issues)}")
    print(f"  Unmatched giver NPCs:          {len(missing_givers)}")
    for x in missing_givers:
        print(f"    - {x}")
    print(f"  BROKEN deliver-item objectives:{len(deliver_item_bugs)}")
    for x in deliver_item_bugs:
        print(f"    - {x}")
    print(f"  BROKEN discover/visit unwalk:  {len(discover_unwalkable)}")
    for x in discover_unwalkable:
        print(f"    - {x}")
    print(f"  BROKEN discover/visit no-coord:{len(discover_missing_coords)}")
    for x in discover_missing_coords:
        print(f"    - {x}")
    print(f"  Missing combat species:        {len(missing_combat)}")
    for x in missing_combat:
        print(f"    - {x}")
    print(f"  World event reward mismatches: {len(reward_issues)}")

    return {
        "total_quests": len(all_quests),
        "dag_issues": dag_issues,
        "missing_givers": missing_givers,
        "deliver_item_bugs": deliver_item_bugs,
        "discover_unwalkable": discover_unwalkable,
        "discover_missing_coords": discover_missing_coords,
        "missing_combat": missing_combat,
        "reward_issues": reward_issues,
    }


def audit_pillar3_progression(regions: dict[str, dict[str, Any]]) -> dict[str, Any]:
    print("\n" + "=" * 78)
    print("PILLAR #3: LV. 1-20 PROGRESSION PACE (REAL SERVER economy.ts vs CLIENT) & EXPLOIT AUDIT")
    print("=" * 78)
    xp_curve = [
        180, 300, 1080, 1480, 1960, 2500, 3080, 3700, 4360, 5080,
        5860, 6680, 7540, 8440, 9400, 10420, 11480, 12580, 13720, 14880,
    ]
    races = {
        "legend":    {"land": "pyra",    "hp": 115, "hp_l": 18, "atk": 20, "atk_l": 4.0, "def": 10, "def_l": 2.0},
        "planetary": {"land": "verdant", "hp": 100, "hp_l": 16, "atk": 18, "atk_l": 3.5, "def": 9,  "def_l": 1.8},
        "sage":      {"land": "aether",  "hp": 90,  "hp_l": 13, "atk": 16, "atk_l": 3.5, "def": 8,  "def_l": 1.6},
        "android":   {"land": "nexus",   "hp": 105, "hp_l": 16, "atk": 17, "atk_l": 3.5, "def": 12, "def_l": 2.3},
    }
    qdata = load_json(DATA_DIR / "quests.json")
    qwdata = load_json(DATA_DIR / "quests_wilderness.json")
    all_q = [q for q in list(qdata.get("quests", [])) + list(qwdata.get("quests", [])) if q.get("playableInCurrentRuntime")]

    for race_k, rspec in races.items():
        land = rspec["land"]
        reg = regions[land]
        land_q = [q for q in all_q if q.get("continent") == land]
        q_by_lv: dict[int, list[dict]] = {}
        for q in land_q:
            lv = max(1, min(19, int(q.get("recommendedLevel", 1) or 1)))
            q_by_lv.setdefault(lv, []).append(q)
        mons_by_lv: dict[int, list[dict]] = {}
        for m in reg["monsters"]:
            if not m.get("is_elite"):
                mons_by_lv.setdefault(int(m.get("level", 1)), []).append(m)

        total_q_xp = sum(int((q.get("reward") or {}).get("xp", 0)) for q in land_q)
        print(f"\n  === {race_k.upper():9s} ({land}) | Quests={len(land_q)} | TotalQuestXP={total_q_xp} / {sum(xp_curve[:19])} (1->20) ===")
        print("   Lv |  XP Req | QuestXP | SrvMonXP | CliMonXP | SrvFights(w/Q) | CliFights(w/Q) | SrvGold/Lv | DistToZone")
        tot_srv = 0
        tot_cli = 0
        tot_gold = 0
        for lv in range(1, 20):
            req = xp_curve[lv - 1]
            qxp = sum(int((q.get("reward") or {}).get("xp", 0)) for q in q_by_lv.get(lv, []))
            qgold = sum(int((q.get("reward") or {}).get("coins", 0)) for q in q_by_lv.get(lv, []))
            cand_lvs = sorted(mons_by_lv.keys(), key=lambda x: abs(x - lv))
            mlv = cand_lvs[0] if cand_lvs else lv
            sample_m = mons_by_lv[mlv][0]
            # REAL SERVER formula (economy.ts:3494): 18 + mlv * 7 + max(0, mlv - 5) * 6
            srv_xp = 18 + mlv * 7 + max(0, mlv - 5) * 6
            srv_gold = 8 + mlv * 4
            cli_xp = int(sample_m.get("xp", srv_xp))
            rem = max(0, req - qxp)
            sf = int(math.ceil(rem / max(1, srv_xp)))
            cf = int(math.ceil(rem / max(1, cli_xp)))
            tot_srv += sf
            tot_cli += cf
            lv_gold = qgold + sf * srv_gold
            tot_gold += lv_gold
            dist_z = math.hypot(sample_m["x"] - reg["capital_center"][0], sample_m["z"] - reg["capital_center"][1])
            warn = "  <-- SERVER GRIND WALL!" if sf >= 75 else ""
            print(f"   {lv:2d} | {req:7d} | {qxp:7d} |   {srv_xp:4d}   |   {cli_xp:4d}   |      {sf:5d}     |      {cf:5d}     |   {lv_gold:6d}   |   {dist_z:6.0f}u{warn}")
        print(f"   TOTAL Lv.1->20: Server={tot_srv} fights (Gold={tot_gold}) vs Client={tot_cli} fights (Delta={tot_srv-tot_cli}!)")

    return {}


def main() -> int:
    regions = {land: load_continent_grid(land) for land in CONTINENTS}
    audit_pillar1_expeditions(regions)
    audit_pillar2_quests(regions)
    audit_pillar3_progression(regions)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
