import { useEffect, useMemo, useRef, useState } from "react";
import * as THREE from "three";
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

const THEME_3D: Record<
  ThemeKey,
  {
    sky: number;
    fog: number;
    sun: number;
    hemiSky: number;
    hemiGround: number;
    water: number;
    road: number;
    wall: number;
    roof: number;
    accent: number;
    treeTop: number;
    trunk: number;
    rock: number;
    particle: number;
  }
> = {
  pyra: {
    sky: 0x1a0e0c,
    fog: 0x241310,
    sun: 0xffb27a,
    hemiSky: 0xff935e,
    hemiGround: 0x331610,
    water: 0x16293a,
    road: 0x6e5444,
    wall: 0x4b3b36,
    roof: 0x9c3d24,
    accent: 0xff7a2f,
    treeTop: 0x7c3b22,
    trunk: 0x3b241b,
    rock: 0x453531,
    particle: 0xff9a44,
  },
  verdant: {
    sky: 0x102117,
    fog: 0x162b1f,
    sun: 0xfff0c2,
    hemiSky: 0xa6f0c6,
    hemiGround: 0x1d331d,
    water: 0x14384a,
    road: 0x9b8662,
    wall: 0x6b604e,
    roof: 0x2f6b47,
    accent: 0x52e093,
    treeTop: 0x2e7d45,
    trunk: 0x4e3722,
    rock: 0x626b64,
    particle: 0xbaff8c,
  },
  aether: {
    sky: 0x111f30,
    fog: 0x182b42,
    sun: 0xdcf0ff,
    hemiSky: 0x9ed8ff,
    hemiGround: 0x26384d,
    water: 0x11314a,
    road: 0xb4cadf,
    wall: 0x8ea4ba,
    roof: 0x32628c,
    accent: 0x5ce1ff,
    treeTop: 0x49788f,
    trunk: 0x4a3d33,
    rock: 0x7a92a8,
    particle: 0xdff5ff,
  },
  nexus: {
    sky: 0x0b151e,
    fog: 0x10202d,
    sun: 0x9ae8ff,
    hemiSky: 0x5fd8ff,
    hemiGround: 0x12222c,
    water: 0x0d2638,
    road: 0x4c6375,
    wall: 0x2e4352,
    roof: 0x1c6980,
    accent: 0x38e8ff,
    treeTop: 0x2b7582,
    trunk: 0x25343f,
    rock: 0x3b505e,
    particle: 0x52f0ff,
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

const RACE_HERO_SPRITE: Record<string, { base: string; ki: string; color: string }> = {
  legend: {
    base: "/game/admin/godview/hero-legend.webp",
    ki: "/game/admin/godview/hero-legend-ki.webp",
    color: "#ff8c42",
  },
  sage: {
    base: "/game/admin/godview/hero-sage.webp",
    ki: "/game/admin/godview/hero-sage-ki.webp",
    color: "#38bdf8",
  },
  planetary: {
    base: "/game/admin/godview/hero-planetary.webp",
    ki: "/game/admin/godview/hero-planetary-ki.webp",
    color: "#4ade80",
  },
  android: {
    base: "/game/admin/godview/hero-android.webp",
    ki: "/game/admin/godview/hero-android-ki.webp",
    color: "#22d3ee",
  },
};

function themeForLand(land: string): ThemeKey {
  if (land === "verdant" || land === "island-1" || land === "island-4") return "verdant";
  if (land === "aether" || land === "island-2" || land === "island-5") return "aether";
  if (land === "nexus" || land === "island-3" || land === "island-6") return "nexus";
  return "pyra";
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

function hash2D(ix: number, iz: number): number {
  let n = Math.imul(ix, 374761393) + Math.imul(iz, 668265263);
  n = (n ^ (n >>> 13)) * 1274126177;
  return ((n ^ (n >>> 16)) >>> 0) / 4294967295;
}

type LandSampler = {
  width: number;
  height: number;
  data: Uint8ClampedArray;
  size: number;
  isWater: (wx: number, wz: number) => boolean;
  heightAt: (wx: number, wz: number) => number;
};

function createLandSampler(img: HTMLImageElement, worldSize: number): LandSampler | null {
  const sampleSize = 256;
  const c = document.createElement("canvas");
  c.width = sampleSize;
  c.height = sampleSize;
  const ctx = c.getContext("2d");
  if (!ctx) return null;
  ctx.drawImage(img, 0, 0, sampleSize, sampleSize);
  const imgData = ctx.getImageData(0, 0, sampleSize, sampleSize);
  const data = imgData.data;

  const isOceanPixel = (px: number, py: number): boolean => {
    const cx = Math.max(0, Math.min(sampleSize - 1, px));
    const cy = Math.max(0, Math.min(sampleSize - 1, py));
    const idx = (cy * sampleSize + cx) * 4;
    const r = data[idx] ?? 0;
    const g = data[idx + 1] ?? 0;
    const b = data[idx + 2] ?? 0;
    const a = data[idx + 3] ?? 255;
    if (a < 30) return true;
    // Deep ocean blue-teal signature across all 4 continent atlases
    return b > r + 14 && b >= g - 2 && r < 68 && g < 112;
  };

  const isWater = (wx: number, wz: number): boolean => {
    if (wx < 0 || wz < 0 || wx > worldSize || wz > worldSize) return true;
    const px = Math.floor((wx / worldSize) * (sampleSize - 1));
    const py = Math.floor((wz / worldSize) * (sampleSize - 1));
    return isOceanPixel(px, py);
  };

  const heightAt = (wx: number, wz: number): number => {
    if (wx < 0 || wz < 0 || wx > worldSize || wz > worldSize) return -2.4;
    const px = Math.floor((wx / worldSize) * (sampleSize - 1));
    const py = Math.floor((wz / worldSize) * (sampleSize - 1));
    if (isOceanPixel(px, py)) return -2.4;
    // Smooth coast falloff by checking 4 neighbors
    let coast = 0;
    if (isOceanPixel(px - 2, py)) coast++;
    if (isOceanPixel(px + 2, py)) coast++;
    if (isOceanPixel(px, py - 2)) coast++;
    if (isOceanPixel(px, py + 2)) coast++;
    const idx = (py * sampleSize + px) * 4;
    const r = data[idx] ?? 100;
    const g = data[idx + 1] ?? 100;
    const b = data[idx + 2] ?? 100;
    const lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255;
    const baseRelief = 0.6 + lum * 5.2;
    return coast > 0 ? baseRelief * (1 - coast * 0.18) : baseRelief;
  };

  return { width: sampleSize, height: sampleSize, data, size: worldSize, isWater, heightAt };
}

function createBuildingMesh(
  marker: AndroidMarker,
  palette: (typeof THEME_3D)[ThemeKey],
): THREE.Group {
  const g = new THREE.Group();
  const low = marker.title.toLowerCase();
  const isCapital =
    marker.kind === "capital" ||
    low.includes("cytadela") ||
    low.includes("twierdza") ||
    low.includes("sanktuarium") ||
    low.includes("sala");
  const isDungeon = marker.kind === "dungeon" || low.includes("brama") || low.includes("arena");
  const isTown = marker.kind === "town";

  const w = isCapital ? 26 : isDungeon ? 20 : isTown ? 16 : 11;
  const h = isCapital ? 22 : isDungeon ? 16 : isTown ? 12 : 8.5;
  const d = isCapital ? 24 : isDungeon ? 18 : isTown ? 14 : 10;

  const wallMat = new THREE.MeshStandardMaterial({
    color: palette.wall,
    roughness: 0.82,
    metalness: 0.12,
  });
  const roofMat = new THREE.MeshStandardMaterial({
    color: palette.roof,
    roughness: 0.65,
    metalness: 0.2,
  });
  const accentMat = new THREE.MeshStandardMaterial({
    color: palette.accent,
    emissive: palette.accent,
    emissiveIntensity: 0.75,
    roughness: 0.3,
  });

  // Base foundation
  const base = new THREE.Mesh(new THREE.BoxGeometry(w * 1.14, 2.0, d * 1.14), wallMat);
  base.position.y = 1.0;
  g.add(base);

  // Main building body
  const body = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), wallMat);
  body.position.y = 2.0 + h * 0.5;
  g.add(body);

  // Pitched / pyramidal roof
  const roof = new THREE.Mesh(new THREE.ConeGeometry(Math.max(w, d) * 0.76, h * 0.58, 4), roofMat);
  roof.rotation.y = Math.PI / 4;
  roof.position.y = 2.0 + h + h * 0.29;
  g.add(roof);

  // Glowing windows on front & sides
  const winW = Math.max(2.2, w * 0.18);
  const winH = Math.max(2.6, h * 0.24);
  const winGeo = new THREE.BoxGeometry(winW, winH, 0.5);
  for (const sx of [-0.26, 0.26]) {
    const winF = new THREE.Mesh(winGeo, accentMat);
    winF.position.set(w * sx, 2.0 + h * 0.52, d * 0.5 + 0.12);
    g.add(winF);
  }

  // Citadel twin towers or Dungeon glowing portal arch
  if (isCapital) {
    for (const sx of [-1, 1]) {
      const tower = new THREE.Mesh(new THREE.CylinderGeometry(3.4, 4.2, h * 1.32, 8), wallMat);
      tower.position.set(sx * (w * 0.56), 2.0 + h * 0.66, d * 0.35);
      g.add(tower);
      const spire = new THREE.Mesh(new THREE.ConeGeometry(4.4, 9.5, 8), roofMat);
      spire.position.set(sx * (w * 0.56), 2.0 + h * 1.32 + 4.75, d * 0.35);
      g.add(spire);
      const orb = new THREE.Mesh(new THREE.OctahedronGeometry(2.1, 0), accentMat);
      orb.position.set(sx * (w * 0.56), 2.0 + h * 1.32 + 11.2, d * 0.35);
      g.add(orb);
    }
  } else if (isDungeon) {
    const ring = new THREE.Mesh(new THREE.TorusGeometry(6.5, 0.9, 8, 24), accentMat);
    ring.position.set(0, 8.2, d * 0.52);
    g.add(ring);
  }

  return g;
}

function createTreeMesh(palette: (typeof THEME_3D)[ThemeKey], seed: number): THREE.Group {
  const g = new THREE.Group();
  const s = 0.78 + seed * 0.55;
  const trunk = new THREE.Mesh(
    new THREE.CylinderGeometry(0.75 * s, 1.15 * s, 6.0 * s, 6),
    new THREE.MeshStandardMaterial({ color: palette.trunk, roughness: 0.92 }),
  );
  trunk.position.y = 3.0 * s;
  g.add(trunk);

  const foliageMat = new THREE.MeshStandardMaterial({ color: palette.treeTop, roughness: 0.85 });
  const c1 = new THREE.Mesh(new THREE.ConeGeometry(4.4 * s, 8.5 * s, 7), foliageMat);
  c1.position.y = 8.4 * s;
  g.add(c1);
  const c2 = new THREE.Mesh(new THREE.ConeGeometry(3.2 * s, 6.8 * s, 7), foliageMat);
  c2.position.y = 12.6 * s;
  g.add(c2);
  return g;
}

function createRockMesh(palette: (typeof THEME_3D)[ThemeKey], seed: number): THREE.Mesh {
  const s = 1.4 + seed * 2.2;
  const rock = new THREE.Mesh(
    new THREE.DodecahedronGeometry(s, 0),
    new THREE.MeshStandardMaterial({ color: palette.rock, roughness: 0.92, flatShading: true }),
  );
  rock.scale.set(1.2, 0.72, 1.0);
  rock.position.y = s * 0.42;
  rock.rotation.y = seed * Math.PI * 2;
  return rock;
}

function createWaystoneMesh(palette: (typeof THEME_3D)[ThemeKey]): THREE.Group {
  const g = new THREE.Group();
  const mat = new THREE.MeshStandardMaterial({
    color: palette.accent,
    emissive: palette.accent,
    emissiveIntensity: 0.9,
    roughness: 0.2,
  });
  const crystal = new THREE.Mesh(new THREE.OctahedronGeometry(3.2, 0), mat);
  crystal.scale.set(0.75, 1.85, 0.75);
  crystal.position.y = 7.5;
  crystal.name = "spin-crystal";
  g.add(crystal);

  const ring = new THREE.Mesh(new THREE.TorusGeometry(4.8, 0.35, 8, 24), mat);
  ring.rotation.x = Math.PI / 2;
  ring.position.y = 1.0;
  g.add(ring);
  return g;
}

/**
 * Genuine Three.js WebGL 3D World Camera synced live with the Ki Legends Android server.
 * Renders the actual Android continent atlas terrain + animated 3D ocean, real 3D buildings,
 * scenery, bosses, monsters, NPCs, roads, and live Android players interpolated at 60 FPS.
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
  const mountRef = useRef<HTMLDivElement | null>(null);
  const hudCanvasRef = useRef<HTMLCanvasElement | null>(null);
  const interpRef = useRef<Map<string, { x: number; z: number; moving: number }>>(new Map());
  const dragRef = useRef<{
    startX: number;
    startY: number;
    camX: number;
    camZ: number;
    camYaw: number;
    isOrbit: boolean;
    moved: boolean;
  } | null>(null);

  const [camScale, setCamScale] = useState(1.15);
  const [camYaw, setCamYaw] = useState(0.52);
  const [expanded, setExpanded] = useState(false);
  const [showLabels, setShowLabels] = useState(true);
  const [showAtmosphere, setShowAtmosphere] = useState(true);
  const [webglError, setWebglError] = useState<string | null>(null);
  const [overWater, setOverWater] = useState(false);
  const [broadcastText, setBroadcastText] = useState("");
  const [broadcastStatus, setBroadcastStatus] = useState("");
  const [sendingBroadcast, setSendingBroadcast] = useState(false);

  const theme = themeForLand(target.land);
  const palette = THEME_3D[theme];

  const landPlayers = useMemo(
    () => players.filter((p) => p.land === target.land),
    [players, target.land],
  );

  const followedPlayer = useMemo(
    () =>
      target.followPlayerId
        ? (landPlayers.find((p) => p.id === target.followPlayerId) ?? null)
        : null,
    [landPlayers, target.followPlayerId],
  );

  const camX = followedPlayer ? followedPlayer.x : target.x;
  const camZ = followedPlayer ? followedPlayer.z : target.z;

  const capitalMarker = useMemo(
    () => region?.points.find((p) => p.kind === "capital") ?? null,
    [region],
  );

  const bossMarkers = useMemo(
    () => (region?.points ?? []).filter((p) => p.kind === "boss"),
    [region],
  );

  const nearbyMarkers = useMemo(() => {
    if (!region) return [];
    const viewRadius = Math.max(460, 620 / Math.max(0.55, camScale));
    const list: AndroidMarker[] = [];
    for (const m of region.points) {
      if (m.kind === "zone" || m.kind === "biome") continue;
      if (Math.hypot(m.position[0] - camX, m.position[1] - camZ) <= viewRadius) {
        list.push(m);
      }
    }
    return list;
  }, [region, camX, camZ, camScale]);

  const nearbyPlayers = useMemo(
    () =>
      landPlayers
        .map((p) => ({
          player: p,
          dist: Math.hypot(p.x - camX, p.z - camZ),
        }))
        .sort((a, b) => a.dist - b.dist),
    [landPlayers, camX, camZ],
  );

  const regionFeed = useMemo(
    () => feed.filter((item) => item.land === target.land || item.kind === "system").slice(0, 12),
    [feed, target.land],
  );

  // Refs for real-time 60 FPS animation loop without re-creating the WebGL context
  const liveStateRef = useRef({
    camX,
    camZ,
    camScale,
    camYaw,
    showLabels,
    showAtmosphere,
    landPlayers,
    nearbyMarkers,
    targetMarkerId: target.markerId,
    followPlayerId: target.followPlayerId,
  });
  liveStateRef.current = {
    camX,
    camZ,
    camScale,
    camYaw,
    showLabels,
    showAtmosphere,
    landPlayers,
    nearbyMarkers,
    targetMarkerId: target.markerId,
    followPlayerId: target.followPlayerId,
  };

  const samplerRef = useRef<LandSampler | null>(null);

  useEffect(() => {
    const mount = mountRef.current;
    if (!mount || !region) return;

    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({
        antialias: true,
        alpha: false,
        powerPreference: "high-performance",
      });
    } catch {
      setWebglError("Brak wsparcia WebGL w tej przeglądarce.");
      return;
    }
    setWebglError(null);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.12;
    renderer.domElement.className = "ki-live-god-canvas";
    mount.innerHTML = "";
    mount.appendChild(renderer.domElement);

    const scene = new THREE.Scene();
    scene.background = new THREE.Color(palette.sky);
    scene.fog = new THREE.FogExp2(palette.fog, 0.00145);

    const camera = new THREE.PerspectiveCamera(46, 4 / 3, 2, 3400);

    // Lighting: warm directional sunlight + sky/ground hemisphere
    const hemi = new THREE.HemisphereLight(palette.hemiSky, palette.hemiGround, 0.95);
    scene.add(hemi);

    const sun = new THREE.DirectionalLight(palette.sun, 1.35);
    sun.position.set(region.size * 0.4, 480, region.size * 0.25);
    scene.add(sun);

    const rim = new THREE.DirectionalLight(palette.accent, 0.45);
    rim.position.set(-region.size * 0.3, 220, -region.size * 0.2);
    scene.add(rim);

    // Animated 3D Ocean Plane spanning beyond continent borders
    const oceanGeo = new THREE.PlaneGeometry(region.size * 2.2, region.size * 2.2, 32, 32);
    oceanGeo.rotateX(-Math.PI / 2);
    const oceanMat = new THREE.MeshStandardMaterial({
      color: palette.water,
      roughness: 0.26,
      metalness: 0.42,
      transparent: true,
      opacity: 0.9,
    });
    const oceanMesh = new THREE.Mesh(oceanGeo, oceanMat);
    oceanMesh.position.set(region.size / 2, -0.35, region.size / 2);
    scene.add(oceanMesh);

    // Continent 3D Terrain Mesh mapped with the REAL Android region atlas image
    const segs = 128;
    const terrainGeo = new THREE.PlaneGeometry(region.size, region.size, segs, segs);
    terrainGeo.rotateX(-Math.PI / 2);
    const terrainMat = new THREE.MeshStandardMaterial({
      color: 0xffffff,
      roughness: 0.88,
      metalness: 0.05,
    });
    const terrainMesh = new THREE.Mesh(terrainGeo, terrainMat);
    terrainMesh.position.set(region.size / 2, 0, region.size / 2);
    scene.add(terrainMesh);

    // Load real Android continent image for exact texture + water/elevation sampling
    const texLoader = new THREE.TextureLoader();
    const spriteTextures = new Map<string, THREE.Texture>();
    const getSpriteTex = (url: string): THREE.Texture => {
      const cached = spriteTextures.get(url);
      if (cached) return cached;
      const tex = texLoader.load(url);
      tex.colorSpace = THREE.SRGBColorSpace;
      spriteTextures.set(url, tex);
      return tex;
    };

    const atlasImg = new Image();
    atlasImg.crossOrigin = "anonymous";
    atlasImg.onload = () => {
      const tex = new THREE.Texture(atlasImg);
      tex.colorSpace = THREE.SRGBColorSpace;
      tex.anisotropy = Math.min(8, renderer.capabilities.getMaxAnisotropy());
      tex.needsUpdate = true;
      terrainMat.map = tex;
      terrainMat.needsUpdate = true;

      const sampler = createLandSampler(atlasImg, region.size);
      samplerRef.current = sampler;
      if (sampler) {
        const pos = terrainGeo.attributes["position"] as THREE.BufferAttribute;
        for (let i = 0; i < pos.count; i++) {
          const lx = pos.getX(i) + region.size / 2;
          const lz = pos.getZ(i) + region.size / 2;
          pos.setY(i, sampler.heightAt(lx, lz));
        }
        pos.needsUpdate = true;
        terrainGeo.computeVertexNormals();
      }
    };
    atlasImg.src = region.image;

    // Roads overlay from real region.roads
    const roadsGroup = new THREE.Group();
    const roadMat = new THREE.LineBasicMaterial({
      color: palette.road,
      transparent: true,
      opacity: 0.72,
    });
    for (const road of region.roads ?? []) {
      if (road.points.length < 2) continue;
      const pts = road.points.map((pt) => new THREE.Vector3(pt[0], 2.4, pt[1]));
      const geo = new THREE.BufferGeometry().setFromPoints(pts);
      roadsGroup.add(new THREE.Line(geo, roadMat));
    }
    scene.add(roadsGroup);

    // Dynamic groups for nearby 3D world objects & live players
    const objectsGroup = new THREE.Group();
    scene.add(objectsGroup);

    const playersGroup = new THREE.Group();
    scene.add(playersGroup);

    // Subtle atmospheric 3D particles (snow / embers / fireflies / cyber motes)
    const particleCount = 180;
    const pPositions = new Float32Array(particleCount * 3);
    for (let i = 0; i < particleCount; i++) {
      pPositions[i * 3] = (Math.random() - 0.5) * 340;
      pPositions[i * 3 + 1] = 4 + Math.random() * 85;
      pPositions[i * 3 + 2] = (Math.random() - 0.5) * 340;
    }
    const pGeo = new THREE.BufferGeometry();
    pGeo.setAttribute("position", new THREE.BufferAttribute(pPositions, 3));
    const pMat = new THREE.PointsMaterial({
      color: palette.particle,
      size: 2.8,
      transparent: true,
      opacity: 0.65,
      depthWrite: false,
    });
    const particles = new THREE.Points(pGeo, pMat);
    scene.add(particles);

    // Track last rebuilt center so we refresh nearby 3D props smoothly without stutter
    let lastBuildKey = "";
    const animatedRings: THREE.Object3D[] = [];
    const animatedSpinners: THREE.Object3D[] = [];

    const rebuildNearbyObjects = (
      markers: AndroidMarker[],
      cx: number,
      cz: number,
      sampler: LandSampler | null,
    ) => {
      while (objectsGroup.children.length > 0) {
        const ch = objectsGroup.children[0];
        if (ch) objectsGroup.remove(ch);
      }
      animatedRings.length = 0;
      animatedSpinners.length = 0;

      const groundY = (x: number, z: number) =>
        sampler ? Math.max(0.2, sampler.heightAt(x, z)) : 1.5;

      let sceneryCount = 0;
      for (const m of markers) {
        const [mx, mz] = m.position;
        if (Math.hypot(mx - cx, mz - cz) > 660) continue;
        // NEVER place land scenery/props in the ocean!
        if (sampler && sampler.isWater(mx, mz) && m.kind !== "boss") continue;
        const gy = groundY(mx, mz);

        if (
          m.kind === "capital" ||
          m.kind === "town" ||
          m.kind === "building" ||
          m.kind === "dungeon"
        ) {
          const bldg = createBuildingMesh(m, palette);
          bldg.position.set(mx, gy, mz);
          objectsGroup.add(bldg);
        } else if (m.kind === "waystone" || m.kind === "landmark" || m.kind === "secret") {
          const ws = createWaystoneMesh(palette);
          ws.position.set(mx, gy, mz);
          objectsGroup.add(ws);
          const sp = ws.getObjectByName("spin-crystal");
          if (sp) animatedSpinners.push(sp);
        } else if (m.kind === "scenery" || m.kind === "resource") {
          if (sceneryCount > 160) continue;
          sceneryCount++;
          const seed = hash2D(Math.round(mx), Math.round(mz));
          const obj = seed > 0.34 ? createTreeMesh(palette, seed) : createRockMesh(palette, seed);
          obj.position.set(mx, gy, mz);
          objectsGroup.add(obj);
        } else if (m.kind === "boss" || m.kind === "spawn" || m.kind === "npc") {
          const isBoss = m.kind === "boss";
          const isNpc = m.kind === "npc";
          const spriteUrl = isBoss
            ? (BOSS_CHAR_SPRITE[m.id.replace(/^boss[:-]/i, "").toLowerCase()] ??
              `/game/admin/godview/monster-${theme}.webp`)
            : isNpc
              ? `/game/admin/godview/npc-${theme}.webp`
              : `/game/admin/godview/monster-${theme}.webp`;
          const mat = new THREE.SpriteMaterial({
            map: getSpriteTex(spriteUrl),
            transparent: true,
          });
          const spr = new THREE.Sprite(mat);
          const scale = isBoss ? 28 : isNpc ? 14 : 16;
          spr.scale.set(scale, scale, 1);
          spr.position.set(mx, gy + scale * 0.48, mz);
          objectsGroup.add(spr);

          // Ground shadow + boss pulsing aura ring
          const ringColor = isBoss ? 0xff4d4d : isNpc ? 0x60d5ff : 0xffa94d;
          const ring = new THREE.Mesh(
            new THREE.RingGeometry(isBoss ? 7.5 : 3.2, isBoss ? 10.5 : 4.6, 24),
            new THREE.MeshBasicMaterial({
              color: ringColor,
              side: THREE.DoubleSide,
              transparent: true,
              opacity: isBoss ? 0.85 : 0.45,
            }),
          );
          ring.rotation.x = -Math.PI / 2;
          ring.position.set(mx, gy + 0.45, mz);
          objectsGroup.add(ring);
          if (isBoss) animatedRings.push(ring);
        }
      }
    };

    // Resize observer for crisp 3D + HUD canvas
    const resize = () => {
      const rect = mount.getBoundingClientRect();
      const w = Math.max(280, Math.round(rect.width));
      const h = Math.max(210, Math.round(rect.height));
      renderer.setSize(w, h, false);
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      const hud = hudCanvasRef.current;
      if (hud) {
        const dpr = Math.min(window.devicePixelRatio || 1, 2);
        hud.width = Math.round(w * dpr);
        hud.height = Math.round(h * dpr);
      }
    };
    resize();
    const ro = new ResizeObserver(resize);
    ro.observe(mount);

    // Smooth camera position state
    let smoothX = liveStateRef.current.camX;
    let smoothZ = liveStateRef.current.camZ;
    let rafId = 0;
    const projVec = new THREE.Vector3();

    const animate = (nowMs: number) => {
      const t = nowMs * 0.001;
      const st = liveStateRef.current;
      const sampler = samplerRef.current;

      // Smoothly ease camera toward target
      smoothX += (st.camX - smoothX) * 0.16;
      smoothZ += (st.camZ - smoothZ) * 0.16;

      const isWaterNow = sampler ? sampler.isWater(smoothX, smoothZ) : false;
      setOverWater((prev) => (prev === isWaterNow ? prev : isWaterNow));

      const focusY = sampler ? Math.max(0.0, sampler.heightAt(smoothX, smoothZ)) : 1.0;
      const dist = 230 / Math.max(0.55, st.camScale);
      const pitch = 0.72; // ~41° real 3D camera pitch
      const horiz = Math.cos(pitch) * dist;
      const vert = Math.sin(pitch) * dist;

      camera.position.set(
        smoothX + Math.sin(st.camYaw) * horiz,
        focusY + vert,
        smoothZ + Math.cos(st.camYaw) * horiz,
      );
      camera.lookAt(smoothX, focusY + 4, smoothZ);

      // Gentle 3D ocean shimmer
      oceanMesh.position.y = -0.35 + Math.sin(t * 1.4) * 0.22;

      // Atmosphere particles centered around camera
      particles.visible = st.showAtmosphere;
      if (st.showAtmosphere) {
        particles.position.set(smoothX, 0, smoothZ);
        particles.rotation.y = t * 0.03;
      }

      // Rebuild nearby 3D props when camera moves or sampler finishes loading
      const buildKey = `${Math.round(smoothX / 90)}:${Math.round(smoothZ / 90)}:${sampler ? 1 : 0}:${st.nearbyMarkers.length}`;
      if (buildKey !== lastBuildKey) {
        lastBuildKey = buildKey;
        rebuildNearbyObjects(st.nearbyMarkers, smoothX, smoothZ, sampler);
      }

      // Animate boss rings & waystone crystals
      for (const ring of animatedRings) {
        const s = 1.0 + Math.sin(t * 3.2) * 0.16;
        ring.scale.set(s, s, 1);
      }
      for (const sp of animatedSpinners) {
        sp.rotation.y = t * 1.5;
        sp.position.y = 7.5 + Math.sin(t * 2.4) * 0.8;
      }

      // Sync & interpolate live Android players in 3D
      while (playersGroup.children.length > 0) {
        const ch = playersGroup.children[0];
        if (ch) playersGroup.remove(ch);
      }
      const interpMap = interpRef.current;
      for (const p of st.landPlayers) {
        const prev = interpMap.get(p.id) ?? { x: p.x, z: p.z, moving: 0 };
        const dx = p.x - prev.x;
        const dz = p.z - prev.z;
        const nx = prev.x + dx * 0.18;
        const nz = prev.z + dz * 0.18;
        interpMap.set(p.id, { x: nx, z: nz, moving: Math.hypot(dx, dz) > 0.25 ? 1 : 0 });

        const gy = sampler ? Math.max(0.2, sampler.heightAt(nx, nz)) : 1.5;
        const flyAlt = p.gmFly ? 16 + Math.sin(t * 3.0) * 1.8 : 0;
        const raceCfg = RACE_HERO_SPRITE[p.race] ?? {
          base: "/game/admin/godview/hero-legend.webp",
          ki: "/game/admin/godview/hero-legend-ki.webp",
          color: "#ff8c42",
        };
        const sprUrl = p.transformed ? raceCfg.ki : raceCfg.base;
        const spr = new THREE.Sprite(
          new THREE.SpriteMaterial({ map: getSpriteTex(sprUrl), transparent: true }),
        );
        spr.scale.set(17, 17, 1);
        spr.position.set(nx, gy + flyAlt + 8.5, nz);
        playersGroup.add(spr);

        const ring = new THREE.Mesh(
          new THREE.RingGeometry(4.2, 6.2, 24),
          new THREE.MeshBasicMaterial({
            color: new THREE.Color(p.gmForm ? "#fbbf24" : raceCfg.color),
            side: THREE.DoubleSide,
            transparent: true,
            opacity: 0.9,
          }),
        );
        ring.rotation.x = -Math.PI / 2;
        ring.position.set(nx, gy + 0.5, nz);
        playersGroup.add(ring);
      }

      renderer.render(scene, camera);

      // 2D projected HUD overlay (crisp labels, boss plates, live player HP/KI, ocean badge)
      const hud = hudCanvasRef.current;
      if (hud) {
        const hctx = hud.getContext("2d");
        if (hctx) {
          const dpr = Math.min(window.devicePixelRatio || 1, 2);
          const cw = hud.width / dpr;
          const ch = hud.height / dpr;
          hctx.setTransform(dpr, 0, 0, dpr, 0, 0);
          hctx.clearRect(0, 0, cw, ch);

          const projectTo2D = (wx: number, wy: number, wz: number): [number, number] | null => {
            projVec.set(wx, wy, wz).project(camera);
            if (projVec.z > 1) return null;
            const sx = (projVec.x * 0.5 + 0.5) * cw;
            const sy = (-projVec.y * 0.5 + 0.5) * ch;
            if (sx < -40 || sx > cw + 40 || sy < -30 || sy > ch + 30) return null;
            return [sx, sy];
          };

          if (st.showLabels) {
            hctx.font = "600 11px system-ui, sans-serif";
            hctx.textAlign = "center";
            for (const m of st.nearbyMarkers) {
              if (
                m.kind !== "boss" &&
                m.kind !== "capital" &&
                m.kind !== "town" &&
                m.kind !== "dungeon" &&
                m.id !== st.targetMarkerId
              ) {
                continue;
              }
              const [mx, mz] = m.position;
              const gy = sampler ? Math.max(0.2, sampler.heightAt(mx, mz)) : 1.5;
              const lift = m.kind === "boss" ? 32 : m.kind === "capital" ? 36 : 22;
              const pt = projectTo2D(mx, gy + lift, mz);
              if (!pt) continue;
              const text = m.kind === "boss" ? `👑 ${m.title}` : m.title;
              const tw = hctx.measureText(text).width + 12;
              hctx.fillStyle =
                m.kind === "boss" ? "rgba(125, 18, 28, 0.86)" : "rgba(9, 19, 30, 0.80)";
              hctx.beginPath();
              hctx.roundRect(pt[0] - tw / 2, pt[1] - 11, tw, 18, 4);
              hctx.fill();
              hctx.fillStyle = m.kind === "boss" ? "#ffd29d" : "#e2f1ff";
              hctx.fillText(text, pt[0], pt[1] + 2);
            }

            // Live Android player nameplates + HP bar
            for (const p of st.landPlayers) {
              const cur = interpMap.get(p.id) ?? { x: p.x, z: p.z, moving: 0 };
              const gy = sampler ? Math.max(0.2, sampler.heightAt(cur.x, cur.z)) : 1.5;
              const flyAlt = p.gmFly ? 16 : 0;
              const pt = projectTo2D(cur.x, gy + flyAlt + 21, cur.z);
              if (!pt) continue;
              const label = `${p.gmForm ? "★ " : ""}${p.name} (Poz.${p.level})`;
              const tw = Math.max(76, hctx.measureText(label).width + 14);
              hctx.fillStyle = "rgba(8, 20, 32, 0.88)";
              hctx.beginPath();
              hctx.roundRect(pt[0] - tw / 2, pt[1] - 18, tw, 24, 5);
              hctx.fill();
              hctx.fillStyle = p.gmForm ? "#fde047" : "#7dd3fc";
              hctx.fillText(label, pt[0], pt[1] - 5);
              const hpFrac = p.maxHp > 0 ? Math.max(0, Math.min(1, p.hp / p.maxHp)) : 1;
              hctx.fillStyle = "rgba(255,255,255,0.18)";
              hctx.fillRect(pt[0] - tw / 2 + 6, pt[1], tw - 12, 3);
              hctx.fillStyle = "#22c55e";
              hctx.fillRect(pt[0] - tw / 2 + 6, pt[1], (tw - 12) * hpFrac, 3);
            }
          }

          // Top-left live camera badge
          hctx.textAlign = "left";
          hctx.fillStyle = "rgba(7, 16, 26, 0.78)";
          hctx.beginPath();
          hctx.roundRect(10, 10, 168, 22, 6);
          hctx.fill();
          hctx.fillStyle = "#34d399";
          hctx.beginPath();
          hctx.arc(21, 21, 4, 0, Math.PI * 2);
          hctx.fill();
          hctx.font = "700 10px system-ui, sans-serif";
          hctx.fillStyle = "#e2f1ff";
          hctx.fillText("LIVE 3D · KAMERA ŚWIATA", 31, 24);
        }
      }

      rafId = requestAnimationFrame(animate);
    };

    rafId = requestAnimationFrame(animate);

    return () => {
      cancelAnimationFrame(rafId);
      ro.disconnect();
      oceanGeo.dispose();
      oceanMat.dispose();
      terrainGeo.dispose();
      terrainMat.dispose();
      pGeo.dispose();
      pMat.dispose();
      roadMat.dispose();
      spriteTextures.forEach((tex) => tex.dispose());
      renderer.dispose();
    };
  }, [region, theme, palette]);

  async function sendBroadcast() {
    const text = broadcastText.trim();
    if (!text || sendingBroadcast) return;
    setSendingBroadcast(true);
    setBroadcastStatus("");
    try {
      const res = await fetch("/api/admin/world/broadcast", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-admin-token": token,
        },
        body: JSON.stringify({ text, land: target.land }),
      });
      if (!res.ok) {
        setBroadcastStatus(`Błąd wysyłania (HTTP ${res.status})`);
      } else {
        setBroadcastText("");
        setBroadcastStatus("Wysłano komunikat GM na żywo.");
      }
    } catch {
      setBroadcastStatus("Brak połączenia z serwerem.");
    } finally {
      setSendingBroadcast(false);
    }
  }

  const handlePointerDown = (e: React.PointerEvent<HTMLDivElement>) => {
    e.currentTarget.setPointerCapture(e.pointerId);
    dragRef.current = {
      startX: e.clientX,
      startY: e.clientY,
      camX,
      camZ,
      camYaw,
      isOrbit: e.button === 2 || e.shiftKey,
      moved: false,
    };
  };

  const handlePointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
    const drag = dragRef.current;
    if (!drag) return;
    const dx = e.clientX - drag.startX;
    const dy = e.clientY - drag.startY;
    if (Math.hypot(dx, dy) > 4) drag.moved = true;
    if (!drag.moved) return;

    if (drag.isOrbit) {
      setCamYaw(drag.camYaw - dx * 0.008);
      return;
    }

    // Pan along the camera's current XZ ground orientation
    const panScale = 0.72 / Math.max(0.55, camScale);
    const cosY = Math.cos(camYaw);
    const sinY = Math.sin(camYaw);
    const wx = drag.camX + (-dx * cosY - dy * sinY) * panScale;
    const wz = drag.camZ + (dx * sinY - dy * cosY) * panScale;
    const maxS = region?.size ?? 4096;
    const clampedX = Math.max(0, Math.min(maxS, wx));
    const clampedZ = Math.max(0, Math.min(maxS, wz));
    onMoveCamera({
      land: target.land,
      x: clampedX,
      z: clampedZ,
      label: `Punkt (${fmtCoord(clampedX)}, ${fmtCoord(clampedZ)})`,
    });
  };

  const handlePointerUp = (e: React.PointerEvent<HTMLDivElement>) => {
    const drag = dragRef.current;
    dragRef.current = null;
    if (!drag || drag.moved) return;
    // Click near center selects closest marker
    const hitTol = 65 / Math.max(0.65, camScale);
    const hitMarker = nearbyMarkers.find(
      (m) => Math.hypot(m.position[0] - camX, m.position[1] - camZ) <= hitTol,
    );
    if (hitMarker) {
      onSelectMarker?.(hitMarker);
    }
    e.currentTarget.releasePointerCapture?.(e.pointerId);
  };

  return (
    <aside
      className={`ki-live-god-window ${expanded ? "is-expanded" : ""}`}
      aria-label="Podgląd Live 3D świata Godot"
      data-testid="admin-godot-live-window"
    >
      <header className="ki-live-god-header">
        <div className="ki-live-god-title">
          <span className={`ki-live-dot ${livePaused ? "is-paused" : ""}`} aria-hidden="true" />
          <div>
            <strong>👁️ ZOBACZ LIVE · KAMERA 3D ŚWIATA</strong>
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
        <div className="ki-live-quick-jumps">
          {capitalMarker && (
            <button
              type="button"
              onClick={() =>
                onMoveCamera({
                  land: target.land,
                  x: capitalMarker.position[0],
                  z: capitalMarker.position[1],
                  label: capitalMarker.title,
                  markerId: capitalMarker.id,
                })
              }
            >
              ★ Stolica
            </button>
          )}
          {bossMarkers[0] && (
            <button
              type="button"
              onClick={() => {
                const idx = bossMarkers.findIndex((b) => b.id === target.markerId);
                const next = bossMarkers[(idx + 1) % bossMarkers.length] ?? bossMarkers[0];
                if (!next) return;
                onSelectMarker?.(next);
                onMoveCamera({
                  land: target.land,
                  x: next.position[0],
                  z: next.position[1],
                  label: next.title,
                  markerId: next.id,
                });
              }}
            >
              👑 Boss
            </button>
          )}
          <button
            type="button"
            onClick={() => setCamYaw((y) => y + Math.PI / 4)}
            title="Obróć kamerę 3D o 45°"
          >
            ↻ Obrót 3D
          </button>
        </div>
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

      <div
        className="ki-live-god-stage"
        onPointerDown={handlePointerDown}
        onPointerMove={handlePointerMove}
        onPointerUp={handlePointerUp}
        onContextMenu={(e) => e.preventDefault()}
        onWheel={(e) => {
          e.preventDefault();
          setCamScale((s) =>
            Math.max(0.55, Math.min(2.8, Number((s * (e.deltaY < 0 ? 1.15 : 0.87)).toFixed(2)))),
          );
        }}
      >
        {region ? (
          webglError ? (
            <div className="ki-live-god-loading">{webglError}</div>
          ) : (
            <>
              <div ref={mountRef} className="ki-live-god-webgl" />
              <canvas ref={hudCanvasRef} className="ki-live-god-hud" />
              {overWater && (
                <div className="ki-live-water-hint">
                  🌊 Ocean — kliknij ląd na mapie albo przycisk „★ Stolica” / „👑 Boss”
                </div>
              )}
            </>
          )
        ) : (
          <div className="ki-live-god-loading">Wczytywanie świata 3D ({landName})…</div>
        )}
      </div>

      <div className="ki-live-god-controls">
        <label className="ki-live-zoom-control">
          <span>Zbliżenie {Math.round(camScale * 100)}%</span>
          <input
            type="range"
            min={0.55}
            max={2.8}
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
            Kamera 3D WebGL zsynchronizowana na żywo z serwerem. Brak zalogowanych graczy Androida w
            tej krainie.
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
