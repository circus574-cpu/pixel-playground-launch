import { useEffect, useMemo, useRef, useState } from "react";
import {
  ANDROID_LAYERS,
  type AndroidAtlasRegion,
  type AndroidMarker,
  type AndroidPoint,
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

const RACE_COLORS: Record<string, string> = {
  planetary: "#6ee787",
  sage: "#5eead4",
  android: "#60a5fa",
  legend: "#fb923c",
};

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

const FACING_ANGLES = [
  Math.PI * 0.5, // 0: south
  Math.PI * 0.75, // 1: sw
  Math.PI, // 2: west
  -Math.PI * 0.75, // 3: nw
  -Math.PI * 0.5, // 4: north
  -Math.PI * 0.25, // 5: ne
  0, // 6: east
  Math.PI * 0.25, // 7: se
];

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

/**
 * Side-by-side real-time "God View" live viewport over the Godot Android world.
 * Renders the actual high-res terrain slice, roads, bosses, spawns, NPCs, and live
 * Android players smoothly interpolated at 60 FPS with pan/zoom and player follow.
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
  const bgImgRef = useRef<{ src: string; img: HTMLImageElement | null; ready: boolean }>({
    src: "",
    img: null,
    ready: false,
  });
  const bossSpritesRef = useRef<Map<string, HTMLImageElement>>(new Map());
  const interpRef = useRef<Map<string, { x: number; z: number }>>(new Map());
  const dragRef = useRef<{
    startX: number;
    startY: number;
    camX: number;
    camZ: number;
    moved: boolean;
  } | null>(null);

  const [zoom, setZoom] = useState(8);
  const [expanded, setExpanded] = useState(false);
  const [showGrid, setShowGrid] = useState(true);
  const [showLabels, setShowLabels] = useState(true);
  const [broadcastText, setBroadcastText] = useState("");
  const [broadcastStatus, setBroadcastStatus] = useState("");
  const [sendingBroadcast, setSendingBroadcast] = useState(false);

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

  // Load region terrain image when region changes.
  useEffect(() => {
    if (!region?.image) return;
    if (bgImgRef.current.src === region.image) return;
    const img = new Image();
    bgImgRef.current = { src: region.image, img, ready: false };
    img.onload = () => {
      if (bgImgRef.current.src === region.image) bgImgRef.current.ready = true;
    };
    img.src = region.image;
  }, [region?.image]);

  // Preload boss portrait thumbnails for bosses in this region.
  useEffect(() => {
    if (!region) return;
    for (const point of region.points) {
      if (point.kind !== "boss") continue;
      const bossKey = point.id.replace(/^boss[:-]/i, "");
      if (bossSpritesRef.current.has(bossKey)) continue;
      const img = new Image();
      img.src = `/game/bosses/premium/${bossKey}.webp`;
      bossSpritesRef.current.set(bossKey, img);
    }
  }, [region]);

  // Nearby markers & players inside tactical view radius.
  const viewRadius = useMemo(() => (region ? region.size / zoom / 2 : 256), [region, zoom]);

  const nearbyMarkers = useMemo(() => {
    if (!region) return [];
    const limit = viewRadius * 1.35;
    return region.points
      .filter((p) => {
        if (p.kind === "scenery" || p.kind === "biome") return false;
        return Math.abs(p.position[0] - camX) <= limit && Math.abs(p.position[1] - camZ) <= limit;
      })
      .slice(0, 120);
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

  // 60 FPS live tactical God-View canvas loop.
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas || !region) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    let raf = 0;
    const render = (now: number) => {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const cssW = canvas.clientWidth || 380;
      const cssH = canvas.clientHeight || 300;
      const targetW = Math.round(cssW * dpr);
      const targetH = Math.round(cssH * dpr);
      if (canvas.width !== targetW || canvas.height !== targetH) {
        canvas.width = targetW;
        canvas.height = targetH;
      }

      ctx.save();
      ctx.scale(dpr, dpr);

      const worldSpanX = region.size / zoom;
      const worldSpanZ = worldSpanX * (cssH / cssW);
      const minX = camX - worldSpanX / 2;
      const minZ = camZ - worldSpanZ / 2;
      const toScreenX = (wx: number) => ((wx - minX) / worldSpanX) * cssW;
      const toScreenY = (wz: number) => ((wz - minZ) / worldSpanZ) * cssH;
      const pxPerUnit = cssW / worldSpanX;

      // Backdrop ocean/abyss
      ctx.fillStyle = "#08131d";
      ctx.fillRect(0, 0, cssW, cssH);

      // High-res Godot terrain image slice
      const bg = bgImgRef.current;
      if (bg.ready && bg.img) {
        const iw = bg.img.naturalWidth;
        const ih = bg.img.naturalHeight;
        const dx = toScreenX(0);
        const dy = toScreenY(0);
        const dw = region.size * pxPerUnit;
        const dh = region.size * pxPerUnit;
        ctx.imageSmoothingEnabled = true;
        ctx.drawImage(bg.img, 0, 0, iw, ih, dx, dy, dw, dh);
        // Subtle contrast glaze so tactical markers pop cleanly
        ctx.fillStyle = "rgba(6, 13, 22, 0.18)";
        ctx.fillRect(0, 0, cssW, cssH);
      }

      // Tactical meter grid
      if (showGrid) {
        const step = zoom >= 12 ? 25 : zoom >= 6 ? 50 : 100;
        const firstX = Math.floor(minX / step) * step;
        const firstZ = Math.floor(minZ / step) * step;
        ctx.strokeStyle = "rgba(130, 210, 240, 0.12)";
        ctx.lineWidth = 1;
        ctx.beginPath();
        for (let gx = firstX; gx <= minX + worldSpanX; gx += step) {
          const sx = toScreenX(gx);
          ctx.moveTo(sx, 0);
          ctx.lineTo(sx, cssH);
        }
        for (let gz = firstZ; gz <= minZ + worldSpanZ; gz += step) {
          const sy = toScreenY(gz);
          ctx.moveTo(0, sy);
          ctx.lineTo(cssW, sy);
        }
        ctx.stroke();
      }

      // Roads
      ctx.lineCap = "round";
      ctx.lineJoin = "round";
      for (const road of region.roads) {
        if (road.points.length < 2) continue;
        ctx.beginPath();
        road.points.forEach((pt, idx) => {
          const sx = toScreenX(pt[0]);
          const sy = toScreenY(pt[1]);
          if (idx === 0) ctx.moveTo(sx, sy);
          else ctx.lineTo(sx, sy);
        });
        ctx.strokeStyle =
          road.tier === "highway" ? "rgba(255, 224, 152, 0.45)" : "rgba(235, 200, 132, 0.25)";
        ctx.lineWidth = road.tier === "highway" ? 2.5 : 1.4;
        ctx.stroke();
      }

      const t = now * 0.001;

      // Nearby static/world entities: zones, capitals, dungeons, spawns, NPCs, bosses
      for (const m of nearbyMarkers) {
        const sx = toScreenX(m.position[0]);
        const sy = toScreenY(m.position[1]);
        if (sx < -40 || sx > cssW + 40 || sy < -40 || sy > cssH + 40) continue;
        const [, color, glyph] = ANDROID_LAYERS[m.kind];

        if (m.radius && (m.kind === "capital" || m.kind === "zone" || m.kind === "boss")) {
          const sr = m.radius * pxPerUnit;
          ctx.beginPath();
          ctx.arc(sx, sy, Math.max(8, sr), 0, Math.PI * 2);
          ctx.fillStyle =
            m.kind === "boss"
              ? "rgba(255, 76, 60, 0.14)"
              : m.kind === "capital"
                ? "rgba(255, 232, 160, 0.10)"
                : "rgba(250, 158, 172, 0.08)";
          ctx.fill();
          ctx.strokeStyle = color;
          ctx.globalAlpha = 0.55;
          ctx.lineWidth = m.kind === "boss" ? 1.8 : 1.1;
          ctx.stroke();
          ctx.globalAlpha = 1;
        }

        if (m.kind === "boss") {
          // Animated crimson boss aura + portrait sprite
          const pulse = 18 + Math.sin(t * 3.5) * 4;
          const grad = ctx.createRadialGradient(sx, sy, 2, sx, sy, pulse + 10);
          grad.addColorStop(0, "rgba(255, 82, 66, 0.65)");
          grad.addColorStop(1, "rgba(255, 82, 66, 0)");
          ctx.fillStyle = grad;
          ctx.beginPath();
          ctx.arc(sx, sy, pulse + 10, 0, Math.PI * 2);
          ctx.fill();

          const bossKey = m.id.replace(/^boss[:-]/i, "");
          const sprite = bossSpritesRef.current.get(bossKey);
          if (sprite && sprite.complete && sprite.naturalWidth > 0) {
            ctx.save();
            ctx.beginPath();
            ctx.arc(sx, sy, 18, 0, Math.PI * 2);
            ctx.clip();
            ctx.fillStyle = "#1d0b0e";
            ctx.fillRect(sx - 18, sy - 18, 36, 36);
            ctx.drawImage(sprite, sx - 18, sy - 18, 36, 36);
            ctx.restore();
            ctx.strokeStyle = "#ff6f5c";
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.arc(sx, sy, 18, 0, Math.PI * 2);
            ctx.stroke();
          } else {
            ctx.fillStyle = "#ff5a47";
            ctx.beginPath();
            ctx.arc(sx, sy, 10, 0, Math.PI * 2);
            ctx.fill();
          }
        } else if (m.kind === "spawn") {
          // Ambient patrol motion around spawn point so monsters feel alive
          const hash = m.id.split("").reduce((acc, c) => acc + c.charCodeAt(0), 0);
          const roamR = Math.min(12, Math.max(4, (m.radius ?? 16) * pxPerUnit * 0.28));
          const ox = Math.cos(t * 0.8 + hash) * roamR;
          const oy = Math.sin(t * 0.65 + hash * 1.7) * roamR;
          ctx.fillStyle = "rgba(255, 179, 117, 0.25)";
          ctx.beginPath();
          ctx.arc(sx, sy, roamR + 2, 0, Math.PI * 2);
          ctx.fill();
          ctx.fillStyle = "#ffb375";
          ctx.strokeStyle = "#2b1208";
          ctx.lineWidth = 1.5;
          ctx.beginPath();
          ctx.arc(sx + ox, sy + oy, 4.5, 0, Math.PI * 2);
          ctx.fill();
          ctx.stroke();
        } else {
          ctx.fillStyle = color;
          ctx.strokeStyle = "#0b141d";
          ctx.lineWidth = 1.5;
          ctx.beginPath();
          ctx.arc(sx, sy, m.kind === "npc" ? 5.5 : 6.5, 0, Math.PI * 2);
          ctx.fill();
          ctx.stroke();
          ctx.fillStyle = "#081018";
          ctx.font = "bold 9px system-ui, sans-serif";
          ctx.textAlign = "center";
          ctx.textBaseline = "middle";
          ctx.fillText(glyph, sx, sy + 0.5);
        }

        if (
          showLabels &&
          (m.kind === "boss" ||
            m.kind === "capital" ||
            m.kind === "town" ||
            m.kind === "dungeon" ||
            m.kind === "npc" ||
            m.id === target.markerId ||
            zoom >= 10)
        ) {
          const shortTitle = m.title.length > 26 ? m.title.slice(0, 25) + "…" : m.title;
          ctx.font =
            m.kind === "boss" ? "700 11px system-ui, sans-serif" : "600 10px system-ui, sans-serif";
          ctx.textAlign = "center";
          ctx.textBaseline = "top";
          const yOff = m.kind === "boss" ? 21 : 8;
          ctx.fillStyle = "rgba(8, 15, 24, 0.78)";
          const w = ctx.measureText(shortTitle).width + 8;
          ctx.fillRect(sx - w / 2, sy + yOff - 1, w, 14);
          ctx.fillStyle = m.kind === "boss" ? "#ff9e8f" : "#eaf2f7";
          ctx.fillText(shortTitle, sx, sy + yOff + 1);
        }
      }

      // Live Android Godot players with smooth 60 FPS interpolation
      const activeIds = new Set<string>();
      for (const p of landPlayers) {
        activeIds.add(p.id);
        const prev = interpRef.current.get(p.id) ?? { x: p.x, z: p.z };
        const dist = Math.hypot(p.x - prev.x, p.z - prev.z);
        const lerp = dist > 180 ? 1 : 0.16;
        const curX = prev.x + (p.x - prev.x) * lerp;
        const curZ = prev.z + (p.z - prev.z) * lerp;
        interpRef.current.set(p.id, { x: curX, z: curZ });

        const sx = toScreenX(curX);
        const sy = toScreenY(curZ);
        if (sx < -40 || sx > cssW + 40 || sy < -40 || sy > cssH + 40) continue;

        const raceColor = RACE_COLORS[p.race] ?? "#38bdf8";

        // Ki Aura / GM Flight glow
        if (p.transformed || p.gmFly) {
          const auraR = 16 + Math.sin(t * 6) * 3.5;
          const auraGrad = ctx.createRadialGradient(sx, sy, 3, sx, sy, auraR);
          auraGrad.addColorStop(
            0,
            p.gmFly ? "rgba(255, 224, 110, 0.75)" : "rgba(72, 238, 255, 0.7)",
          );
          auraGrad.addColorStop(1, "rgba(72, 238, 255, 0)");
          ctx.fillStyle = auraGrad;
          ctx.beginPath();
          ctx.arc(sx, sy, auraR, 0, Math.PI * 2);
          ctx.fill();
        }

        // Facing direction wedge
        const angle = FACING_ANGLES[p.facing] ?? 0;
        ctx.save();
        ctx.translate(sx, sy);
        ctx.rotate(angle);
        ctx.fillStyle = "rgba(255, 255, 255, 0.35)";
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.arc(0, 0, 17, -0.42, 0.42);
        ctx.closePath();
        ctx.fill();
        ctx.restore();

        // Player beacon core
        ctx.fillStyle = p.gmForm ? "#ffd86b" : raceColor;
        ctx.strokeStyle = target.followPlayerId === p.id ? "#ffffff" : "#071019";
        ctx.lineWidth = target.followPlayerId === p.id ? 2.6 : 1.8;
        ctx.beginPath();
        ctx.arc(sx, sy, 7.5, 0, Math.PI * 2);
        ctx.fill();
        ctx.stroke();

        // HP bar + name tag + pose
        const barW = 42;
        const hpRatio = p.maxHp > 0 ? Math.max(0, Math.min(1, p.hp / p.maxHp)) : 1;
        ctx.fillStyle = "rgba(8, 12, 18, 0.85)";
        ctx.fillRect(sx - barW / 2, sy - 20, barW, 4);
        ctx.fillStyle = "#4ade80";
        ctx.fillRect(sx - barW / 2, sy - 20, barW * hpRatio, 4);

        const tag = `${p.guildTag ? `[${p.guildTag}] ` : ""}${p.name} Lv.${p.level}`;
        ctx.font = "700 10.5px system-ui, sans-serif";
        ctx.textAlign = "center";
        ctx.textBaseline = "bottom";
        const tw = ctx.measureText(tag).width + 8;
        ctx.fillStyle = "rgba(6, 15, 24, 0.86)";
        ctx.fillRect(sx - tw / 2, sy - 35, tw, 14);
        ctx.fillStyle = p.gmForm ? "#ffe184" : "#ffffff";
        ctx.fillText(tag, sx, sy - 22);

        if (p.pose && p.pose !== "idle") {
          const poseText = POSE_LABELS[p.pose] ?? p.pose;
          ctx.font = "600 9.5px system-ui, sans-serif";
          ctx.textBaseline = "top";
          ctx.fillStyle = "#7ce8ff";
          ctx.fillText(poseText, sx, sy + 10);
        }
      }
      for (const id of [...interpRef.current.keys()]) {
        if (!activeIds.has(id)) interpRef.current.delete(id);
      }

      // God-View reticle at exact target coordinates
      const cx = toScreenX(camX);
      const cy = toScreenY(camZ);
      ctx.strokeStyle = "rgba(126, 232, 250, 0.78)";
      ctx.lineWidth = 1.3;
      const gap = 8;
      const arm = 18;
      ctx.beginPath();
      ctx.moveTo(cx - arm, cy);
      ctx.lineTo(cx - gap, cy);
      ctx.moveTo(cx + gap, cy);
      ctx.lineTo(cx + arm, cy);
      ctx.moveTo(cx, cy - arm);
      ctx.lineTo(cx, cy - gap);
      ctx.moveTo(cx, cy + gap);
      ctx.lineTo(cx, cy + arm);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(cx, cy, 4 + Math.sin(t * 4) * 1.2, 0, Math.PI * 2);
      ctx.stroke();

      // Scale bar bottom-left
      const meterBarWorld = zoom >= 12 ? 25 : zoom >= 6 ? 50 : 100;
      const meterBarPx = meterBarWorld * pxPerUnit;
      ctx.fillStyle = "rgba(6, 14, 22, 0.78)";
      ctx.fillRect(10, cssH - 26, Math.max(66, meterBarPx + 16), 18);
      ctx.strokeStyle = "#8ee8da";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(16, cssH - 13);
      ctx.lineTo(16 + meterBarPx, cssH - 13);
      ctx.stroke();
      ctx.fillStyle = "#dce9f2";
      ctx.font = "600 10px monospace";
      ctx.textAlign = "left";
      ctx.textBaseline = "middle";
      ctx.fillText(`${meterBarWorld} m`, 16 + meterBarPx + 6, cssH - 15);

      ctx.restore();
      raf = requestAnimationFrame(render);
    };

    raf = requestAnimationFrame(render);
    return () => cancelAnimationFrame(raf);
  }, [region, camX, camZ, zoom, showGrid, showLabels, nearbyMarkers, landPlayers, target]);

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
    const worldSpanX = region.size / zoom;
    const worldSpanZ = worldSpanX * (canvas.clientHeight / Math.max(1, canvas.clientWidth));
    const nx = Math.max(
      0,
      Math.min(region.size, drag.camX - (dx / canvas.clientWidth) * worldSpanX),
    );
    const nz = Math.max(
      0,
      Math.min(region.size, drag.camZ - (dy / canvas.clientHeight) * worldSpanZ),
    );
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
    // Click inside live canvas: check if a player or marker was clicked!
    const rect = canvasRef.current.getBoundingClientRect();
    const worldSpanX = region.size / zoom;
    const worldSpanZ = worldSpanX * (rect.height / Math.max(1, rect.width));
    const wx = camX - worldSpanX / 2 + ((event.clientX - rect.left) / rect.width) * worldSpanX;
    const wz = camZ - worldSpanZ / 2 + ((event.clientY - rect.top) / rect.height) * worldSpanZ;
    const hitTol = worldSpanX * 0.045;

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
            <strong>👁️ ZOBACZ LIVE · GOD VIEW</strong>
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
              setZoom((z) =>
                Math.max(2, Math.min(24, Number((z * (e.deltaY < 0 ? 1.2 : 0.84)).toFixed(1)))),
              );
            }}
          />
        ) : (
          <div className="ki-live-god-loading">Wczytywanie terenu Godota ({landName})…</div>
        )}
      </div>

      <div className="ki-live-god-controls">
        <label className="ki-live-zoom-control">
          <span>Zoom {zoom.toFixed(0)}×</span>
          <input
            type="range"
            min={2}
            max={24}
            step={1}
            value={zoom}
            onChange={(e) => setZoom(Number(e.target.value))}
          />
        </label>
        <label className="ki-live-check">
          <input
            type="checkbox"
            checked={showGrid}
            onChange={(e) => setShowGrid(e.target.checked)}
          />
          Siatka
        </label>
        <label className="ki-live-check">
          <input
            type="checkbox"
            checked={showLabels}
            onChange={(e) => setShowLabels(e.target.checked)}
          />
          Etykiety
        </label>
      </div>

      <div className="ki-live-god-section">
        <strong>Gracze na żywo w krainie ({landPlayers.length})</strong>
        {nearbyPlayers.length === 0 ? (
          <p className="ki-live-empty">
            Brak zalogowanych graczy Android w {landName}. Kamera monitoruje teren i aktywne punkty
            (bossowie, spawny, NPC) w czasie rzeczywistym.
          </p>
        ) : (
          <ul className="ki-live-player-list">
            {nearbyPlayers.map(({ player, dist }) => (
              <li key={player.id}>
                <button
                  type="button"
                  aria-pressed={target.followPlayerId === player.id}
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
                  <span>
                    <b style={{ color: RACE_COLORS[player.race] ?? "#9ee8ff" }}>
                      {player.gmForm ? "👑 " : ""}
                      {player.name}
                    </b>{" "}
                    <small>
                      Lv.{player.level} · {POSE_LABELS[player.pose] ?? player.pose}
                      {player.transformed ? " · ⚡KI" : ""}
                      {player.gmFly ? " · 🕊️Lot" : ""}
                    </small>
                  </span>
                  <small>{Math.round(dist)} m</small>
                </button>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="ki-live-god-section">
        <strong>Dziennik zdarzeń Live</strong>
        {regionFeed.length === 0 ? (
          <p className="ki-live-empty">Oczekiwanie na zdarzenia graczy z serwera Godot…</p>
        ) : (
          <ul className="ki-live-feed-list">
            {regionFeed.map((item) => (
              <li key={item.id}>
                <span className="ki-live-feed-time">{fmtTime(item.at)}</span> <b>{item.actor}</b>:{" "}
                {item.text}
                {item.x !== undefined && item.z !== undefined && (
                  <button
                    type="button"
                    className="ki-live-jump-tiny"
                    onClick={() => {
                      const pos: AndroidPoint = [item.x!, item.z!];
                      onMoveCamera({
                        land: item.land || target.land,
                        x: pos[0],
                        z: pos[1],
                        label: `${item.actor} (${fmtCoord(pos[0])}, ${fmtCoord(pos[1])})`,
                      });
                    }}
                  >
                    📍
                  </button>
                )}
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="ki-live-god-broadcast">
        <input
          value={broadcastText}
          onChange={(e) => setBroadcastText(e.target.value)}
          placeholder="Komunikat GM do wszystkich graczy online…"
          maxLength={240}
          onKeyDown={(e) => {
            if (e.key === "Enter") void sendBroadcast();
          }}
        />
        <button
          type="button"
          disabled={sendingBroadcast || !broadcastText.trim()}
          onClick={() => void sendBroadcast()}
        >
          📢 Wyślij
        </button>
      </div>
      {broadcastStatus && <small className="ki-live-broadcast-status">{broadcastStatus}</small>}
    </aside>
  );
}
