import { useEffect, useMemo, useRef, useState } from "react";
import {
  type AndroidAtlasRegion,
  type AndroidMarker,
  type LiveWorldActor,
  type LiveWorldFeedItem,
} from "@/game/world/androidOverviewTypes";

export type LiveCameraTarget = {
  land: string;
  x: number;
  z: number;
  label: string;
  markerId?: string;
  followPlayerId?: string;
};

type Props = {
  token: string;
  target: LiveCameraTarget;
  region: AndroidAtlasRegion | null;
  landName: string;
  players: LiveWorldActor[];
  feed: LiveWorldFeedItem[];
  onlineTotal: number;
  livePaused: boolean;
  onTogglePause: () => void;
  onMoveCamera: (next: LiveCameraTarget) => void;
  onSelectMarker?: (marker: AndroidMarker) => void;
  onClose: () => void;
};

type ThemeKey = "pyra" | "verdant" | "aether" | "nexus";

const POSE_LABELS: Record<string, string> = {
  idle: "Stoi",
  walk: "Chód",
  run: "Bieg",
  attack: "Atak",
  attack2: "Kombo 2",
  attack3: "Kombo 3",
  skill: "Umiejętność",
  skillb: "Umiejętność B",
  skillc: "Umiejętność C",
  finisher: "Finisher",
  dodge: "Unik",
  guard: "Blok",
  hit: "Trafiony",
  death: "Pokonany",
  transform: "Transformacja KI",
  hover: "Lewitacja GM",
  glide: "Lot GM",
  takeoff: "Start lotu",
  heavy_strike: "Ciężki cios",
  ki_blast: "Strzał KI",
};

const THEME_PALETTE: Record<
  ThemeKey,
  {
    bg: string;
    roadFill: string;
    roadEdge: string;
    particle: string;
    vignette: string;
    ambientTint: string;
  }
> = {
  pyra: {
    bg: "#231411",
    roadFill: "#5c4538",
    roadEdge: "#2b1912",
    particle: "rgba(255, 146, 64, 0.72)",
    vignette: "rgba(18, 6, 4, 0.42)",
    ambientTint: "rgba(255, 108, 42, 0.06)",
  },
  verdant: {
    bg: "#162618",
    roadFill: "#8b7a5a",
    roadEdge: "#3b3523",
    particle: "rgba(188, 255, 140, 0.65)",
    vignette: "rgba(8, 18, 10, 0.36)",
    ambientTint: "rgba(130, 235, 130, 0.05)",
  },
  aether: {
    bg: "#172536",
    roadFill: "#a8bfd4",
    roadEdge: "#445c76",
    particle: "rgba(225, 245, 255, 0.78)",
    vignette: "rgba(10, 20, 34, 0.38)",
    ambientTint: "rgba(140, 215, 255, 0.06)",
  },
  nexus: {
    bg: "#121d24",
    roadFill: "#556876",
    roadEdge: "#1d2c36",
    particle: "rgba(82, 240, 255, 0.70)",
    vignette: "rgba(6, 14, 20, 0.42)",
    ambientTint: "rgba(56, 224, 245, 0.06)",
  },
};

const BOSS_CHAR_SPRITE: Record<string, string> = {
  pyrrhax: "/game/bosses/pyrrhax_char.png",
  ygdrasha: "/game/bosses/ygdrasha_char.png",
  aurelith: "/game/bosses/aurelith_char.png",
  "arbiter-zero": "/game/bosses/arbiter-zero_char.png",
  kharzul: "/game/bosses/kharzul_char.png",
  thorgar: "/game/bosses/thorgar_char.png",
  "hydra-rdzen": "/game/bosses/hydra-rdzen_char.png",
  "arcykaplan-pustki": "/game/bosses/arcykaplan-pustki_char.png",
};

function themeForLand(land: string): ThemeKey {
  if (land === "verdant" || land === "island-1" || land === "island-4") return "verdant";
  if (land === "aether" || land === "island-2" || land === "island-5") return "aether";
  if (land === "nexus" || land === "island-3" || land === "island-6") return "nexus";
  return "pyra";
}

function buildingVariant(
  title: string,
  kind: string,
): "citadel" | "smithy" | "shop" | "arena" | "house" {
  const low = title.toLowerCase();
  if (
    kind === "capital" ||
    low.includes("cytadela") ||
    low.includes("twierdza") ||
    low.includes("sanktuarium") ||
    low.includes("sala")
  ) {
    return "citadel";
  }
  if (
    low.includes("kuźn") ||
    low.includes("odlewn") ||
    low.includes("uzbrojen") ||
    low.includes("kowal")
  ) {
    return "smithy";
  }
  if (
    low.includes("arena") ||
    low.includes("poligon") ||
    low.includes("kolos") ||
    low.includes("brama") ||
    kind === "dungeon"
  ) {
    return "arena";
  }
  if (
    low.includes("targ") ||
    low.includes("sklep") ||
    low.includes("terminal") ||
    low.includes("wymian") ||
    low.includes("skarbiec")
  ) {
    return "shop";
  }
  return "house";
}

function hash2D(ix: number, iz: number): number {
  let n = Math.imul(ix, 374761393) + Math.imul(iz, 668265263);
  n = (n ^ (n >>> 13)) * 1274126177;
  return ((n ^ (n >>> 16)) >>> 0) / 4294967295;
}

function fmtCoord(n: number): string {
  return Math.round(n).toLocaleString("pl-PL");
}

function fmtTime(ms: number): string {
  return new Date(ms).toLocaleTimeString("pl-PL", {
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
  });
}

// Isometric 2:1 projection helpers (world units -> screen pixels relative to camera center).
// Matches Godot's isometric world orientation cleanly and is exactly invertible for drag/click.
const ISO_X = 0.866;
const ISO_Y = 0.433;

function worldToIso(
  wx: number,
  wz: number,
  camX: number,
  camZ: number,
  scale: number,
  cx: number,
  cy: number,
): [number, number] {
  const dx = wx - camX;
  const dz = wz - camZ;
  return [cx + (dx - dz) * ISO_X * scale, cy + (dx + dz) * ISO_Y * scale];
}

function screenDeltaToWorldDelta(sdx: number, sdy: number, scale: number): [number, number] {
  const a = sdx / (ISO_X * scale); // dx - dz
  const b = sdy / (ISO_Y * scale); // dx + dz
  return [(a + b) * 0.5, (b - a) * 0.5];
}

type Renderable = {
  depth: number;
  draw: (ctx: CanvasRenderingContext2D) => void;
};

/**
 * True Isometric "God View" Live Game Camera over the Godot Android world.
 * Renders real Godot seamless continent terrain, curved isometric roads, Y-sorted
 * painted buildings/trees/rocks/lanterns, real Boss/Monster/NPC sprites, and live
 * Android 3D Hero sprites interpolated at 60 FPS with KI auras and GM flight.
 */
export function AdminGodotLiveViewport({
  token,
  target,
  region,
  landName,
  players,
  feed,
  onlineTotal,
  livePaused,
  onTogglePause,
  onMoveCamera,
  onSelectMarker,
  onClose,
}: Props) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const spriteCacheRef = useRef<Map<string, HTMLImageElement>>(new Map());
  const interpRef = useRef<Map<string, { x: number; z: number; moving: number }>>(new Map());
  const dragRef = useRef<{
    startX: number;
    startY: number;
    camX: number;
    camZ: number;
    moved: boolean;
  } | null>(null);

  // Camera zoom: pixels per world unit (default 1.18 = balanced isometric game camera with headroom for tall bosses & citadels)
  const [camScale, setCamScale] = useState(1.18);
  const [expanded, setExpanded] = useState(false);
  const [showLabels, setShowLabels] = useState(true);
  const [showAtmosphere, setShowAtmosphere] = useState(true);
  const [broadcastText, setBroadcastText] = useState("");
  const [broadcastStatus, setBroadcastStatus] = useState("");
  const [sendingBroadcast, setSendingBroadcast] = useState(false);

  const theme = useMemo(() => themeForLand(target.land), [target.land]);
  const palette = THEME_PALETTE[theme];

  const landPlayers = useMemo(
    () => players.filter((p) => p.land === target.land),
    [players, target.land],
  );

  const followedPlayer = useMemo(
    () => (target.followPlayerId ? landPlayers.find((p) => p.id === target.followPlayerId) : null),
    [landPlayers, target.followPlayerId],
  );

  const camX = followedPlayer ? followedPlayer.x : target.x;
  const camZ = followedPlayer ? followedPlayer.z : target.z;

  const getSprite = (url: string): HTMLImageElement | null => {
    const cache = spriteCacheRef.current;
    let img = cache.get(url);
    if (!img) {
      img = new Image();
      img.src = url;
      cache.set(url, img);
    }
    return img.complete && img.naturalWidth > 0 ? img : null;
  };

  // Preload core Godot sprites for active continent + all 4 hero races + region bosses.
  useEffect(() => {
    const urls = [
      `/game/admin/godview/ground-${theme}.webp`,
      `/game/admin/godview/road-${theme}.webp`,
      `/game/admin/godview/bldg-${theme}-citadel.webp`,
      `/game/admin/godview/bldg-${theme}-house.webp`,
      `/game/admin/godview/bldg-${theme}-smithy.webp`,
      `/game/admin/godview/bldg-${theme}-shop.webp`,
      `/game/admin/godview/bldg-${theme}-arena.webp`,
      `/game/admin/godview/tree-${theme}.webp`,
      `/game/admin/godview/rock-${theme}.webp`,
      `/game/admin/godview/lamp-${theme}.webp`,
      `/game/admin/godview/npc-${theme}.webp`,
      `/game/admin/godview/monster-${theme}.webp`,
      "/game/admin/godview/hero-legend.webp",
      "/game/admin/godview/hero-legend-ki.webp",
      "/game/admin/godview/hero-planetary.webp",
      "/game/admin/godview/hero-planetary-ki.webp",
      "/game/admin/godview/hero-sage.webp",
      "/game/admin/godview/hero-sage-ki.webp",
      "/game/admin/godview/hero-android.webp",
      "/game/admin/godview/hero-android-ki.webp",
    ];
    if (region) {
      for (const p of region.points) {
        if (p.kind === "boss") {
          const bk = p.id.replace(/^boss[:-]/i, "");
          if (BOSS_CHAR_SPRITE[bk]) urls.push(BOSS_CHAR_SPRITE[bk]);
          urls.push(`/game/bosses/premium/${bk}.webp`);
        }
      }
    }
    for (const u of urls) getSprite(u);
  }, [theme, region]);

  const viewRadius = useMemo(() => Math.max(220, 620 / camScale), [camScale]);

  const nearbyMarkers = useMemo(() => {
    if (!region) return [];
    const limit = viewRadius * 1.45;
    return region.points
      .filter((p) => {
        if (p.kind === "biome") return false;
        return Math.abs(p.position[0] - camX) <= limit && Math.abs(p.position[1] - camZ) <= limit;
      })
      .slice(0, 140);
  }, [region, camX, camZ, viewRadius]);

  const nearbyPlayers = useMemo(() => {
    return landPlayers
      .map((p) => ({ player: p, dist: Math.hypot(p.x - camX, p.z - camZ) }))
      .sort((a, b) => a.dist - b.dist);
  }, [landPlayers, camX, camZ]);

  const regionFeed = useMemo(
    () =>
      feed
        .filter((item) => !item.land || item.land === target.land)
        .slice(-8)
        .reverse(),
    [feed, target.land],
  );

  // 60 FPS True Isometric Live Godot Game World Renderer
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas || !region) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    let raf = 0;
    const render = (now: number) => {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const cssW = canvas.clientWidth || 440;
      const cssH = canvas.clientHeight || 340;
      const targetW = Math.round(cssW * dpr);
      const targetH = Math.round(cssH * dpr);
      if (canvas.width !== targetW || canvas.height !== targetH) {
        canvas.width = targetW;
        canvas.height = targetH;
      }

      const cx = cssW * 0.5;
      const cy = cssH * 0.6;
      const t = now * 0.001;

      ctx.save();
      ctx.scale(dpr, dpr);

      // 1. Base continent backdrop
      ctx.fillStyle = palette.bg;
      ctx.fillRect(0, 0, cssW, cssH);

      // 2. Real seamless isometric Godot ground texture tiled in world-space!
      const groundImg = getSprite(`/game/admin/godview/ground-${theme}.webp`);
      if (groundImg) {
        ctx.save();
        // Transform from world (wx, wz) directly into isometric screen space!
        // sx = cx + (wx - camX - (wz - camZ)) * ISO_X * camScale
        // sy = cy + (wx - camX + (wz - camZ)) * ISO_Y * camScale
        ctx.translate(cx, cy);
        ctx.transform(
          ISO_X * camScale,
          ISO_Y * camScale,
          -ISO_X * camScale,
          ISO_Y * camScale,
          0,
          0,
        );
        ctx.translate(-camX, -camZ);

        const tileWorld = 180; // World units per seamless terrain tile
        const span = Math.max(cssW, cssH) / (ISO_Y * camScale) + tileWorld * 2;
        const x0 = Math.floor((camX - span * 0.65) / tileWorld) * tileWorld;
        const x1 = camX + span * 0.65;
        const z0 = Math.floor((camZ - span * 0.65) / tileWorld) * tileWorld;
        const z1 = camZ + span * 0.65;
        ctx.imageSmoothingEnabled = true;
        for (let gx = x0; gx <= x1; gx += tileWorld) {
          for (let gz = z0; gz <= z1; gz += tileWorld) {
            ctx.drawImage(groundImg, gx, gz, tileWorld + 1.5, tileWorld + 1.5);
          }
        }
        ctx.restore();
      }

      // Subtle atmospheric biome light wash
      ctx.fillStyle = palette.ambientTint;
      ctx.fillRect(0, 0, cssW, cssH);

      // 3. Curved isometric Godot roads (textured stone/dirt ribbon + dark edge)
      ctx.lineCap = "round";
      ctx.lineJoin = "round";
      for (const road of region.roads) {
        if (road.points.length < 2) continue;
        // Quick bounding check
        let near = false;
        for (let i = 0; i < road.points.length; i += 2) {
          const pt = road.points[i];
          if (!pt) continue;
          if (
            Math.abs(pt[0] - camX) <= viewRadius * 1.8 &&
            Math.abs(pt[1] - camZ) <= viewRadius * 1.8
          ) {
            near = true;
            break;
          }
        }
        if (!near) continue;
        const roadW = (road.tier === "highway" ? 26 : 16) * camScale;
        ctx.beginPath();
        road.points.forEach((pt, idx) => {
          const [sx, sy] = worldToIso(pt[0], pt[1], camX, camZ, camScale, cx, cy);
          if (idx === 0) ctx.moveTo(sx, sy);
          else ctx.lineTo(sx, sy);
        });
        ctx.strokeStyle = palette.roadEdge;
        ctx.lineWidth = roadW + 4;
        ctx.stroke();
        ctx.strokeStyle = palette.roadFill;
        ctx.lineWidth = roadW;
        ctx.stroke();
        // Inner warm stone highlight
        ctx.strokeStyle = "rgba(255, 240, 200, 0.14)";
        ctx.lineWidth = Math.max(2, roadW * 0.42);
        ctx.stroke();
      }

      // 4. Boss arena circles & capital safe plaza rings painted naturally on the isometric ground
      for (const m of nearbyMarkers) {
        if (m.kind !== "boss" && m.kind !== "capital" && m.kind !== "waystone") continue;
        const [sx, sy] = worldToIso(m.position[0], m.position[1], camX, camZ, camScale, cx, cy);
        if (sx < -260 || sx > cssW + 260 || sy < -260 || sy > cssH + 260) continue;

        if (m.kind === "boss") {
          const rx = Math.max(48, (m.radius ?? 56) * ISO_X * camScale * 1.05);
          const ry = rx * 0.5;
          const pulse = 0.72 + Math.sin(t * 2.8) * 0.18;
          ctx.save();
          ctx.translate(sx, sy);
          const grad = ctx.createRadialGradient(0, 0, rx * 0.1, 0, 0, rx);
          grad.addColorStop(0, "rgba(255, 72, 42, 0.30)");
          grad.addColorStop(0.75, "rgba(180, 32, 24, 0.14)");
          grad.addColorStop(1, "rgba(180, 32, 24, 0)");
          ctx.fillStyle = grad;
          ctx.scale(1, 0.5);
          ctx.beginPath();
          ctx.arc(0, 0, rx, 0, Math.PI * 2);
          ctx.fill();
          ctx.strokeStyle = `rgba(255, 118, 72, ${0.62 * pulse})`;
          ctx.lineWidth = 2.4;
          ctx.stroke();
          ctx.restore();
          void ry;
        } else if (m.kind === "capital") {
          const rx = Math.max(64, 90 * camScale);
          ctx.save();
          ctx.translate(sx, sy);
          ctx.scale(1, 0.5);
          const grad = ctx.createRadialGradient(0, 0, 8, 0, 0, rx);
          grad.addColorStop(0, "rgba(255, 224, 130, 0.22)");
          grad.addColorStop(1, "rgba(255, 224, 130, 0)");
          ctx.fillStyle = grad;
          ctx.beginPath();
          ctx.arc(0, 0, rx, 0, Math.PI * 2);
          ctx.fill();
          ctx.restore();
        } else if (m.kind === "waystone") {
          const rx = 26 * camScale;
          ctx.save();
          ctx.translate(sx, sy);
          ctx.scale(1, 0.5);
          const grad = ctx.createRadialGradient(0, 0, 2, 0, 0, rx);
          grad.addColorStop(0, "rgba(90, 238, 255, 0.52)");
          grad.addColorStop(1, "rgba(90, 238, 255, 0)");
          ctx.fillStyle = grad;
          ctx.beginPath();
          ctx.arc(0, 0, rx, 0, Math.PI * 2);
          ctx.fill();
          ctx.restore();
        }
      }

      // 5. Collect ALL Y-sorted 3D/isometric renderables (trees, rocks, lamps, buildings, NPCs, monsters, bosses, live players)
      const renderables: Renderable[] = [];

      const drawShadow = (sx: number, sy: number, rx: number, alpha = 0.42) => {
        ctx.save();
        ctx.fillStyle = `rgba(4, 6, 10, ${alpha})`;
        ctx.beginPath();
        ctx.ellipse(sx, sy, rx, rx * 0.46, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
      };

      const drawNameplate = (
        sx: number,
        topY: number,
        title: string,
        color: string,
        sub?: string,
        hpRatio?: number,
        kiRatio?: number,
      ) => {
        ctx.save();
        ctx.textAlign = "center";
        ctx.textBaseline = "bottom";
        ctx.font = "700 11px system-ui, sans-serif";
        const tw = ctx.measureText(title).width + 14;
        const barExtra = hpRatio !== undefined ? 10 : 0;
        const boxH = 17 + barExtra;
        const boxY = topY - boxH - 4;
        ctx.fillStyle = "rgba(7, 11, 18, 0.84)";
        ctx.beginPath();
        ctx.roundRect(sx - tw / 2, boxY, tw, boxH, 5);
        ctx.fill();
        ctx.strokeStyle = "rgba(255, 224, 150, 0.35)";
        ctx.lineWidth = 1;
        ctx.stroke();

        ctx.fillStyle = color;
        ctx.fillText(title, sx, boxY + 13);

        if (hpRatio !== undefined) {
          const bw = Math.max(40, tw - 12);
          const bx = sx - bw / 2;
          const by = boxY + 16;
          ctx.fillStyle = "rgba(18, 8, 10, 0.92)";
          ctx.fillRect(bx, by, bw, 4);
          ctx.fillStyle = hpRatio > 0.35 ? "#4ade80" : "#f87171";
          ctx.fillRect(bx, by, bw * Math.max(0, Math.min(1, hpRatio)), 4);
          if (kiRatio !== undefined) {
            ctx.fillStyle = "rgba(8, 16, 26, 0.92)";
            ctx.fillRect(bx, by + 5, bw, 2.5);
            ctx.fillStyle = "#38bdf8";
            ctx.fillRect(bx, by + 5, bw * Math.max(0, Math.min(1, kiRatio)), 2.5);
          }
        }

        if (sub) {
          ctx.font = "600 9.5px system-ui, sans-serif";
          ctx.fillStyle = "#8ce9ff";
          ctx.fillText(sub, sx, boxY - 2);
        }
        ctx.restore();
      };

      // 5a. Deterministic ambient Godot scenery (trees, rocks, lanterns) around the camera
      const treeImg = getSprite(`/game/admin/godview/tree-${theme}.webp`);
      const rockImg = getSprite(`/game/admin/godview/rock-${theme}.webp`);
      const lampImg = getSprite(`/game/admin/godview/lamp-${theme}.webp`);
      const cellSz = 115;
      const cx0 = Math.floor((camX - viewRadius * 1.25) / cellSz);
      const cx1 = Math.ceil((camX + viewRadius * 1.25) / cellSz);
      const cz0 = Math.floor((camZ - viewRadius * 1.25) / cellSz);
      const cz1 = Math.ceil((camZ + viewRadius * 1.25) / cellSz);

      for (let ix = cx0; ix <= cx1; ix++) {
        for (let iz = cz0; iz <= cz1; iz++) {
          const h = hash2D(ix, iz);
          if (h > 0.42) continue;
          const wx = (ix + 0.18 + hash2D(ix + 17, iz - 9) * 0.64) * cellSz;
          const wz = (iz + 0.18 + hash2D(ix - 31, iz + 23) * 0.64) * cellSz;
          // Keep clear of buildings, bosses & roads centers
          let blocked = false;
          for (const m of nearbyMarkers) {
            if (
              Math.hypot(m.position[0] - wx, m.position[1] - wz) < (m.kind === "boss" ? 72 : 44)
            ) {
              blocked = true;
              break;
            }
          }
          if (blocked) continue;
          const [sx, sy] = worldToIso(wx, wz, camX, camZ, camScale, cx, cy);
          if (sx < -120 || sx > cssW + 120 || sy < -140 || sy > cssH + 140) continue;

          const pick = h < 0.24 ? "tree" : h < 0.35 ? "rock" : "lamp";
          const img = pick === "tree" ? treeImg : pick === "rock" ? rockImg : lampImg;
          if (!img) continue;
          const sizeScale =
            (pick === "tree" ? 82 : pick === "rock" ? 56 : 52) *
            camScale *
            (0.85 + hash2D(ix + 3, iz + 5) * 0.32);
          const aspect = img.naturalWidth / Math.max(1, img.naturalHeight);
          const dh = sizeScale;
          const dw = dh * aspect;
          renderables.push({
            depth: wx + wz,
            draw: (c) => {
              drawShadow(sx, sy, dw * 0.34, 0.32);
              if (pick === "lamp") {
                const g = c.createRadialGradient(
                  sx,
                  sy - dh * 0.65,
                  2,
                  sx,
                  sy - dh * 0.65,
                  dh * 0.9,
                );
                g.addColorStop(
                  0,
                  theme === "nexus" ? "rgba(72, 238, 255, 0.32)" : "rgba(255, 198, 96, 0.34)",
                );
                g.addColorStop(1, "rgba(255, 198, 96, 0)");
                c.fillStyle = g;
                c.beginPath();
                c.arc(sx, sy - dh * 0.65, dh * 0.9, 0, Math.PI * 2);
                c.fill();
              }
              c.drawImage(img, sx - dw * 0.5, sy - dh * 0.92, dw, dh);
            },
          });
        }
      }

      // 5b. Real world markers: Buildings, Capitals, Towns, Bosses, Monster Spawns, NPCs
      const npcImg = getSprite(`/game/admin/godview/npc-${theme}.webp`);
      const monImg = getSprite(`/game/admin/godview/monster-${theme}.webp`);

      for (const m of nearbyMarkers) {
        const wx = m.position[0];
        const wz = m.position[1];
        const [sx, sy] = worldToIso(wx, wz, camX, camZ, camScale, cx, cy);
        if (sx < -220 || sx > cssW + 220 || sy < -220 || sy > cssH + 220) continue;

        if (m.kind === "boss") {
          const bossKey = m.id.replace(/^boss[:-]/i, "");
          const charImg =
            (BOSS_CHAR_SPRITE[bossKey] ? getSprite(BOSS_CHAR_SPRITE[bossKey]) : null) ??
            getSprite(`/game/bosses/premium/${bossKey}.webp`);
          const bob = Math.sin(t * 2.6 + wx) * 3.5;
          const dh = Math.max(92, 118 * camScale);
          const aspect = charImg ? charImg.naturalWidth / Math.max(1, charImg.naturalHeight) : 0.8;
          const dw = dh * aspect;
          renderables.push({
            depth: wx + wz,
            draw: (c) => {
              drawShadow(sx, sy + 2, dw * 0.42, 0.55);
              if (charImg) {
                // Fiery boss back-glow
                const g = c.createRadialGradient(
                  sx,
                  sy - dh * 0.48,
                  8,
                  sx,
                  sy - dh * 0.48,
                  dh * 0.65,
                );
                g.addColorStop(0, "rgba(255, 92, 54, 0.42)");
                g.addColorStop(1, "rgba(255, 92, 54, 0)");
                c.fillStyle = g;
                c.beginPath();
                c.arc(sx, sy - dh * 0.48, dh * 0.65, 0, Math.PI * 2);
                c.fill();
                c.drawImage(charImg, sx - dw * 0.5, sy - dh * 0.95 + bob, dw, dh);
              }
              if (showLabels) {
                const label = `☠ ${m.title}${m.level ? ` · Poz.${m.level}` : ""}`;
                drawNameplate(sx, sy - dh * 0.95 + bob, label, "#ff9b82", "WORLD BOSS", 1);
              }
            },
          });
        } else if (m.kind === "spawn") {
          // Draw 2-3 patrolling real monster sprites around the spawn zone!
          const seed = m.id.split("").reduce((acc, ch) => acc + ch.charCodeAt(0), 0);
          const count = 2;
          for (let k = 0; k < count; k++) {
            const ang = t * (0.45 + k * 0.14) + seed + k * 2.4;
            const roam = Math.min(34, (m.radius ?? 24) * 0.55);
            const mx = wx + Math.cos(ang) * roam;
            const mz = wz + Math.sin(ang * 0.82) * roam;
            const [msx, msy] = worldToIso(mx, mz, camX, camZ, camScale, cx, cy);
            const bob = Math.abs(Math.sin(t * 5 + seed + k)) * 3;
            const flip = Math.sin(ang) > 0 ? -1 : 1;
            const dh = Math.max(46, 56 * camScale);
            const aspect = monImg ? monImg.naturalWidth / Math.max(1, monImg.naturalHeight) : 1;
            const dw = dh * aspect;
            renderables.push({
              depth: mx + mz,
              draw: (c) => {
                drawShadow(msx, msy, dw * 0.34, 0.42);
                if (monImg) {
                  c.save();
                  c.translate(msx, msy - bob);
                  c.scale(flip, 1);
                  c.drawImage(monImg, -dw * 0.5, -dh * 0.92, dw, dh);
                  c.restore();
                }
                if (showLabels && k === 0) {
                  const lbl = m.title.length > 22 ? m.title.slice(0, 21) + "…" : m.title;
                  drawNameplate(msx, msy - dh * 0.92 - bob, lbl, "#ffc48a", undefined, 1);
                }
              },
            });
          }
        } else if (m.kind === "npc" || m.kind === "quest") {
          const bob = Math.sin(t * 2.2 + wx * 0.1) * 1.6;
          const dh = Math.max(54, 66 * camScale);
          const aspect = npcImg ? npcImg.naturalWidth / Math.max(1, npcImg.naturalHeight) : 0.65;
          const dw = dh * aspect;
          renderables.push({
            depth: wx + wz,
            draw: (c) => {
              drawShadow(sx, sy, dw * 0.4, 0.44);
              if (npcImg) {
                c.drawImage(npcImg, sx - dw * 0.5, sy - dh * 0.95 + bob, dw, dh);
              }
              if (showLabels) {
                drawNameplate(
                  sx,
                  sy - dh * 0.95 + bob,
                  m.title.length > 24 ? m.title.slice(0, 23) + "…" : m.title,
                  m.kind === "quest" ? "#ffe388" : "#8ee6ff",
                  m.kind === "quest" ? "!" : "NPC",
                );
              }
            },
          });
        } else if (
          m.kind === "building" ||
          m.kind === "capital" ||
          m.kind === "town" ||
          m.kind === "dungeon" ||
          m.kind === "door" ||
          m.kind === "landmark"
        ) {
          const variant = buildingVariant(m.title, m.kind);
          const bImg = getSprite(`/game/admin/godview/bldg-${theme}-${variant}.webp`);
          const baseH =
            variant === "citadel"
              ? 156
              : variant === "arena"
                ? 136
                : variant === "smithy"
                  ? 124
                  : 112;
          const dh = Math.max(84, baseH * camScale);
          const aspect = bImg ? bImg.naturalWidth / Math.max(1, bImg.naturalHeight) : 1.1;
          const dw = dh * aspect;
          renderables.push({
            depth: wx + wz,
            draw: (c) => {
              drawShadow(sx, sy + 4, dw * 0.42, 0.46);
              if (bImg) {
                c.drawImage(bImg, sx - dw * 0.5, sy - dh * 0.84, dw, dh);
              }
              if (
                showLabels &&
                (m.kind === "capital" ||
                  m.kind === "town" ||
                  m.kind === "dungeon" ||
                  camScale >= 1.1)
              ) {
                drawNameplate(
                  sx,
                  sy - dh * 0.84,
                  m.title.length > 26 ? m.title.slice(0, 25) + "…" : m.title,
                  m.kind === "capital" ? "#ffe382" : m.kind === "dungeon" ? "#dfa8ff" : "#f4ece0",
                );
              }
            },
          });
        } else if (m.kind === "waystone" || m.kind === "secret" || m.kind === "event") {
          const lImg = lampImg ?? rockImg;
          const dh = Math.max(48, 62 * camScale);
          const aspect = lImg ? lImg.naturalWidth / Math.max(1, lImg.naturalHeight) : 0.7;
          const dw = dh * aspect;
          renderables.push({
            depth: wx + wz,
            draw: (c) => {
              drawShadow(sx, sy, dw * 0.4, 0.4);
              if (lImg) c.drawImage(lImg, sx - dw * 0.5, sy - dh * 0.9, dw, dh);
              if (showLabels) {
                drawNameplate(
                  sx,
                  sy - dh * 0.9,
                  m.title.length > 24 ? m.title.slice(0, 23) + "…" : m.title,
                  m.kind === "waystone" ? "#7aeaff" : "#f5c2ff",
                );
              }
            },
          });
        }
      }

      // 5c. LIVE ANDROID PLAYERS — Real Godot 3D Hero sprites smoothly interpolated at 60 FPS!
      const activeIds = new Set<string>();
      for (const p of landPlayers) {
        activeIds.add(p.id);
        const prev = interpRef.current.get(p.id) ?? { x: p.x, z: p.z, moving: 0 };
        const dist = Math.hypot(p.x - prev.x, p.z - prev.z);
        const lerp = dist > 220 ? 1 : 0.18;
        const curX = prev.x + (p.x - prev.x) * lerp;
        const curZ = prev.z + (p.z - prev.z) * lerp;
        const moving =
          dist > 0.6 ? Math.min(1, prev.moving + 0.18) : Math.max(0, prev.moving - 0.12);
        interpRef.current.set(p.id, { x: curX, z: curZ, moving });

        const [sx, sy] = worldToIso(curX, curZ, camX, camZ, camScale, cx, cy);
        if (sx < -160 || sx > cssW + 160 || sy < -180 || sy > cssH + 180) continue;

        const raceKey =
          p.race === "planetary" || p.race === "sage" || p.race === "android" || p.race === "legend"
            ? p.race
            : "legend";
        const heroImg =
          getSprite(
            `/game/admin/godview/hero-${raceKey}${p.transformed || p.gmForm ? "-ki" : ""}.webp`,
          ) ?? getSprite(`/game/admin/godview/hero-${raceKey}.webp`);
        const isWalking = moving > 0.2 || p.pose === "walk" || p.pose === "run";
        const walkBob = isWalking
          ? Math.abs(Math.sin(t * 9.5 + curX * 0.1)) * 5.5
          : Math.sin(t * 2.5) * 1.5;
        const flyAlt = p.gmFly ? 34 + Math.sin(t * 4.2) * 6 : 0;
        const flip = p.facing === 1 || p.facing === 2 || p.facing === 3 ? -1 : 1;
        const dh = Math.max(66, (p.gmForm ? 92 : 76) * camScale);
        const aspect = heroImg ? heroImg.naturalWidth / Math.max(1, heroImg.naturalHeight) : 0.7;
        const dw = dh * aspect;
        const isFollowed = target.followPlayerId === p.id;
        const hpRatio = p.maxHp > 0 ? Math.max(0, Math.min(1, p.hp / p.maxHp)) : 1;
        const kiRatio = p.maxKi > 0 ? Math.max(0, Math.min(1, p.ki / p.maxKi)) : 1;

        renderables.push({
          depth: curX + curZ + 2,
          draw: (c) => {
            // Soft elliptical ground shadow (shrinks slightly when flying)
            drawShadow(sx, sy + 2, dw * (p.gmFly ? 0.28 : 0.38), p.gmFly ? 0.34 : 0.52);

            // Followed player golden ring on ground
            if (isFollowed) {
              c.save();
              c.translate(sx, sy + 2);
              c.scale(1, 0.48);
              c.strokeStyle = "rgba(255, 224, 108, 0.92)";
              c.lineWidth = 2.6;
              c.beginPath();
              c.arc(0, 0, dw * 0.56 + Math.sin(t * 5) * 3, 0, Math.PI * 2);
              c.stroke();
              c.restore();
            }

            // KI Transformation / GM Flight radiant aura behind hero sprite
            if (p.transformed || p.gmFly || p.gmForm) {
              const auraR = dh * 0.62 + Math.sin(t * 6.5) * 5;
              const ay = sy - flyAlt - dh * 0.48;
              const g = c.createRadialGradient(sx, ay, 4, sx, ay, auraR);
              g.addColorStop(
                0,
                p.gmForm || p.gmFly ? "rgba(255, 224, 96, 0.62)" : "rgba(72, 236, 255, 0.56)",
              );
              g.addColorStop(1, "rgba(72, 236, 255, 0)");
              c.fillStyle = g;
              c.beginPath();
              c.arc(sx, ay, auraR, 0, Math.PI * 2);
              c.fill();
            }

            if (heroImg) {
              c.save();
              c.translate(sx, sy - flyAlt - walkBob);
              c.scale(flip, 1);
              c.drawImage(heroImg, -dw * 0.5, -dh * 0.95, dw, dh);
              c.restore();
            }

            const tag = `${p.guildTag ? `[${p.guildTag}] ` : ""}${p.name} · Poz.${p.level}`;
            const poseTxt =
              p.pose && p.pose !== "idle" ? (POSE_LABELS[p.pose] ?? p.pose) : undefined;
            drawNameplate(
              sx,
              sy - flyAlt - walkBob - dh * 0.95,
              tag,
              p.gmForm || p.isStaff ? "#ffe182" : "#ffffff",
              poseTxt,
              hpRatio,
              kiRatio,
            );
          },
        });
      }
      for (const id of [...interpRef.current.keys()]) {
        if (!activeIds.has(id)) interpRef.current.delete(id);
      }

      // Draw entire isometric scene back-to-front!
      renderables.sort((a, b) => a.depth - b.depth);
      for (const item of renderables) {
        item.draw(ctx);
      }

      // 6. Living continent weather particles (embers / fireflies / snow / energy sparks)
      if (showAtmosphere) {
        ctx.fillStyle = palette.particle;
        for (let i = 0; i < 24; i++) {
          const seed = i * 97.13;
          const speedY = theme === "aether" ? 26 : -22;
          const px =
            ((((seed * 37 + Math.sin(t * 0.7 + i) * 28 + t * (theme === "aether" ? 12 : 8)) %
              (cssW + 40)) +
              cssW +
              40) %
              (cssW + 40)) -
            20;
          const py = ((((seed * 53 + t * speedY) % (cssH + 40)) + cssH + 40) % (cssH + 40)) - 20;
          const sz = 1.6 + (i % 3) * 0.9;
          ctx.beginPath();
          ctx.arc(px, py, sz, 0, Math.PI * 2);
          ctx.fill();
        }
      }

      // 7. Soft cinematic edge vignette (makes the live viewport look like a real game camera lens!)
      const vig = ctx.createRadialGradient(
        cx,
        cy,
        Math.min(cssW, cssH) * 0.34,
        cx,
        cy,
        Math.max(cssW, cssH) * 0.76,
      );
      vig.addColorStop(0, "rgba(0,0,0,0)");
      vig.addColorStop(1, palette.vignette);
      ctx.fillStyle = vig;
      ctx.fillRect(0, 0, cssW, cssH);

      // Subtle corner live camera badge (ZERO ugly center crosshair!)
      ctx.fillStyle = "rgba(8, 12, 20, 0.72)";
      ctx.beginPath();
      ctx.roundRect(10, 10, 152, 22, 6);
      ctx.fill();
      ctx.fillStyle = livePaused ? "#fbbf24" : "#4ade80";
      ctx.beginPath();
      ctx.arc(21, 21, 3.6, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "#eef6fb";
      ctx.font = "700 10px system-ui, sans-serif";
      ctx.textAlign = "left";
      ctx.textBaseline = "middle";
      ctx.fillText(livePaused ? "PAUZA · KAMERA 3D" : "LIVE · KAMERA ŚWIATA", 30, 21.5);

      ctx.restore();
      raf = requestAnimationFrame(render);
    };

    raf = requestAnimationFrame(render);
    return () => cancelAnimationFrame(raf);
  }, [
    region,
    theme,
    palette,
    camX,
    camZ,
    camScale,
    showLabels,
    showAtmosphere,
    nearbyMarkers,
    landPlayers,
    target,
    livePaused,
    viewRadius,
  ]);

  const sendBroadcast = async () => {
    const msg = broadcastText.trim();
    if (!msg) return;
    setSendingBroadcast(true);
    setBroadcastStatus("");
    try {
      const res = await fetch("/ws/godot/admin/broadcast", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: "Bearer " + token,
        },
        body: JSON.stringify({ message: msg }),
      });
      const data = (await res.json()) as { delivered?: number; message?: string };
      if (!res.ok) throw Error(data.message ?? `HTTP ${res.status}`);
      setBroadcastText("");
      setBroadcastStatus(`Wysłano do ${data.delivered ?? 0} graczy online.`);
    } catch (err) {
      setBroadcastStatus(err instanceof Error ? err.message : "Błąd wysyłki");
    } finally {
      setSendingBroadcast(false);
    }
  };

  const handlePointerDown = (event: React.PointerEvent<HTMLCanvasElement>) => {
    event.currentTarget.setPointerCapture(event.pointerId);
    dragRef.current = {
      startX: event.clientX,
      startY: event.clientY,
      camX,
      camZ,
      moved: false,
    };
  };

  const handlePointerMove = (event: React.PointerEvent<HTMLCanvasElement>) => {
    const drag = dragRef.current;
    const canvas = canvasRef.current;
    if (!drag || !canvas || !region) return;
    const dx = event.clientX - drag.startX;
    const dy = event.clientY - drag.startY;
    if (Math.hypot(dx, dy) > 4) drag.moved = true;
    if (!drag.moved) return;
    const [wdx, wdz] = screenDeltaToWorldDelta(-dx, -dy, camScale);
    const nx = Math.max(0, Math.min(region.size, drag.camX + wdx));
    const nz = Math.max(0, Math.min(region.size, drag.camZ + wdz));
    onMoveCamera({
      land: target.land,
      x: nx,
      z: nz,
      label: `Punkt (${fmtCoord(nx)}, ${fmtCoord(nz)})`,
    });
  };

  const handlePointerUp = (event: React.PointerEvent<HTMLCanvasElement>) => {
    const drag = dragRef.current;
    dragRef.current = null;
    if (!drag || drag.moved || !region || !canvasRef.current) return;
    const rect = canvasRef.current.getBoundingClientRect();
    const sdx = event.clientX - rect.left - rect.width * 0.5;
    const sdy = event.clientY - rect.top - rect.height * 0.52;
    const [wdx, wdz] = screenDeltaToWorldDelta(sdx, sdy, camScale);
    const wx = camX + wdx;
    const wz = camZ + wdz;
    const hitTol = Math.max(24, 48 / camScale);

    const hitPlayer = landPlayers.find((p) => Math.hypot(p.x - wx, p.z - wz) <= hitTol);
    if (hitPlayer) {
      onMoveCamera({
        land: target.land,
        x: hitPlayer.x,
        z: hitPlayer.z,
        label: `Gracz: ${hitPlayer.name}`,
        followPlayerId: hitPlayer.id,
      });
      return;
    }
    const hitMarker = nearbyMarkers.find(
      (m) => Math.hypot(m.position[0] - wx, m.position[1] - wz) <= hitTol,
    );
    if (hitMarker) {
      onSelectMarker?.(hitMarker);
      onMoveCamera({
        land: target.land,
        x: hitMarker.position[0],
        z: hitMarker.position[1],
        label: hitMarker.title,
        markerId: hitMarker.id,
      });
    }
  };

  return (
    <aside
      className={`ki-live-god-window ${expanded ? "is-expanded" : ""}`}
      aria-label="Podgląd Live świata Godot"
      data-testid="admin-godot-live-window"
    >
      <header className="ki-live-god-header">
        <div className="ki-live-god-title">
          <span className={`ki-live-dot ${livePaused ? "is-paused" : ""}`} aria-hidden="true" />
          <div>
            <strong>👁️ ZOBACZ LIVE · KAMERA ŚWIATA</strong>
            <small>
              {landName} · X {fmtCoord(camX)} · Z {fmtCoord(camZ)} · Online: {landPlayers.length}/
              {onlineTotal}
            </small>
          </div>
        </div>
        <div className="ki-live-god-actions">
          <button
            type="button"
            onClick={onTogglePause}
            title={livePaused ? "Wznów strumień live" : "Wstrzymaj odświeżanie"}
          >
            {livePaused ? "▶ Wznów" : "⏸ Live"}
          </button>
          <button
            type="button"
            onClick={() => setExpanded((v) => !v)}
            title={expanded ? "Zmniejsz okno" : "Powiększ okno"}
          >
            {expanded ? "🗗 Małe" : "🗖 Duże"}
          </button>
          <button type="button" onClick={onClose} aria-label="Zamknij podgląd Live">
            ✕
          </button>
        </div>
      </header>

      <div className="ki-live-god-focus">
        <span>
          Kamera: <b>{target.label}</b>
        </span>
        {followedPlayer && (
          <button
            type="button"
            className="ki-live-follow-badge"
            onClick={() =>
              onMoveCamera({
                land: target.land,
                x: followedPlayer.x,
                z: followedPlayer.z,
                label: `Punkt (${fmtCoord(followedPlayer.x)}, ${fmtCoord(followedPlayer.z)})`,
              })
            }
          >
            🎯 Śledzenie: {followedPlayer.name} (odłącz)
          </button>
        )}
      </div>

      <div className="ki-live-god-stage">
        {region ? (
          <canvas
            ref={canvasRef}
            className="ki-live-god-canvas"
            onPointerDown={handlePointerDown}
            onPointerMove={handlePointerMove}
            onPointerUp={handlePointerUp}
            onWheel={(e) => {
              e.preventDefault();
              setCamScale((s) =>
                Math.max(
                  0.65,
                  Math.min(3.2, Number((s * (e.deltaY < 0 ? 1.15 : 0.87)).toFixed(2))),
                ),
              );
            }}
          />
        ) : (
          <div className="ki-live-god-loading">Wczytywanie świata Godota ({landName})…</div>
        )}
      </div>

      <div className="ki-live-god-controls">
        <label className="ki-live-zoom-control">
          <span>Zbliżenie {Math.round(camScale * 100)}%</span>
          <input
            type="range"
            min={0.65}
            max={3.2}
            step={0.1}
            value={camScale}
            onChange={(e) => setCamScale(Number(e.target.value))}
          />
        </label>
        <label className="ki-live-check">
          <input
            type="checkbox"
            checked={showAtmosphere}
            onChange={(e) => setShowAtmosphere(e.target.checked)}
          />
          <span>Efekty</span>
        </label>
        <label className="ki-live-check">
          <input
            type="checkbox"
            checked={showLabels}
            onChange={(e) => setShowLabels(e.target.checked)}
          />
          <span>Nazwy</span>
        </label>
      </div>

      <section className="ki-live-god-players">
        <h4>
          Gracze online w {landName} ({landPlayers.length})
        </h4>
        {nearbyPlayers.length === 0 ? (
          <p className="ki-live-muted">
            Brak zalogowanych graczy Androida w tej krainie. Gdy gracz wejdzie do gry, jego postać
            3D pojawi się tu na żywo.
          </p>
        ) : (
          <ul>
            {nearbyPlayers.map(({ player }) => (
              <li
                key={player.id}
                className={target.followPlayerId === player.id ? "is-followed" : ""}
              >
                <div className="ki-live-player-info">
                  <strong>
                    {player.guildTag ? `[${player.guildTag}] ` : ""}
                    {player.name}
                  </strong>
                  <span>
                    Poz.{player.level} · {player.race} · {POSE_LABELS[player.pose] ?? player.pose}
                    {player.gmFly ? " · 🕊️ Lot GM" : ""}
                    {player.transformed ? " · ⚡ KI" : ""}
                  </span>
                </div>
                <button
                  type="button"
                  onClick={() =>
                    onMoveCamera({
                      land: player.land,
                      x: player.x,
                      z: player.z,
                      label: `Gracz: ${player.name}`,
                      followPlayerId: player.id,
                    })
                  }
                >
                  {target.followPlayerId === player.id ? "🎯 Śledzony" : "👁️ Śledź"}
                </button>
              </li>
            ))}
          </ul>
        )}
      </section>

      <section className="ki-live-god-broadcast">
        <div className="ki-live-broadcast-row">
          <input
            type="text"
            value={broadcastText}
            onChange={(e) => setBroadcastText(e.target.value)}
            placeholder="Komunikat GM do graczy online na Androidzie…"
            maxLength={220}
            onKeyDown={(e) => {
              if (e.key === "Enter") void sendBroadcast();
            }}
          />
          <button
            type="button"
            disabled={sendingBroadcast || !broadcastText.trim()}
            onClick={() => void sendBroadcast()}
          >
            {sendingBroadcast ? "…" : "📢 Wyślij"}
          </button>
        </div>
        {broadcastStatus && <small className="ki-live-broadcast-status">{broadcastStatus}</small>}
      </section>

      <section className="ki-live-god-feed">
        <h4>Dziennik zdarzeń na żywo</h4>
        {regionFeed.length === 0 ? (
          <p className="ki-live-muted">Oczekiwanie na zdarzenia świata (wejścia, czat, ruchy)…</p>
        ) : (
          <ul>
            {regionFeed.map((ev) => (
              <li key={ev.id}>
                <time>{fmtTime(ev.at)}</time>
                <span>{ev.text}</span>
              </li>
            ))}
          </ul>
        )}
      </section>
    </aside>
  );
}
