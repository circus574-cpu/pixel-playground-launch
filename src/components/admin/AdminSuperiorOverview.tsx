import { lazy, Suspense, useCallback, useEffect, useMemo, useState } from "react";
import {
  ANDROID_LAYERS,
  type AndroidAtlasIndex,
  type AndroidAtlasRegion,
  type AndroidLayer,
  type AndroidMarker,
  type AndroidPoint,
  type LiveWorldSnapshot,
} from "@/game/world/androidOverviewTypes";
import { BOSS_CATALOG } from "@/game/bosses/catalog";
import { MONSTER_BASE } from "@/game/monsters/base.generated";
import { ITEM_CATALOG } from "@/game/items";
import { AdminGodotLiveViewport, type LiveCameraTarget } from "./AdminGodotLiveViewport";
import {
  AdminBossesCatalog,
  AdminItemsCatalog,
  AdminMonstersCatalog,
} from "./AdminSuperiorCatalogs";
import "./android-superior.css";

const BrowserOverview = lazy(() =>
  import("./AdminWorldOverview").then((module) => ({ default: module.AdminWorldOverview })),
);
const layers = Object.keys(ANDROID_LAYERS) as AndroidLayer[];
const initialLayers = layers.filter((layer) =>
  ["boss", "spawn", "quest", "objective", "npc", "dungeon", "capital", "town", "secret"].includes(
    layer,
  ),
);
const fmt = (n: number) => n.toLocaleString("pl-PL", { maximumFractionDigits: 2 });

function loadAtlas<T>(token: string, signal: AbortSignal, land = ""): Promise<T> {
  const query = land ? `?land=${encodeURIComponent(land)}` : "";
  return fetch("/ws/world/android-superior" + query, {
    headers: { Authorization: "Bearer " + token },
    cache: "no-store",
    signal,
  }).then((response) => {
    if (!response.ok) throw Error(`Atlas Androida jest niedostępny (HTTP ${response.status}).`);
    return response.json() as Promise<T>;
  });
}

export default function AdminSuperiorOverview({ token }: { token: string }) {
  const [source, setSource] = useState<"android" | "browser">("android");
  return (
    <>
      <nav className="ki-android-atlas-switch" aria-label="Wersja świata">
        <button
          type="button"
          onClick={() => setSource("android")}
          aria-pressed={source === "android"}
        >
          Android · Godot
        </button>
        <button
          type="button"
          onClick={() => setSource("browser")}
          aria-pressed={source === "browser"}
        >
          Przeglądarka · Phaser
        </button>
      </nav>
      {source === "android" ? (
        <AndroidAtlas token={token} />
      ) : (
        <Suspense fallback={<p>Wczytywanie atlasu przeglądarki…</p>}>
          <BrowserOverview />
        </Suspense>
      )}
    </>
  );
}

type SuperiorSubTab = "map" | "bosses" | "monsters" | "items";

function AndroidAtlas({ token }: { token: string }) {
  const [subTab, setSubTab] = useState<SuperiorSubTab>("map");
  const [index, setIndex] = useState<AndroidAtlasIndex | null>(null);
  const [land, setLand] = useState("");
  const [region, setRegion] = useState<AndroidAtlasRegion | null>(null);
  const [error, setError] = useState("");
  const [attempt, setAttempt] = useState(0);
  const [enabled, setEnabled] = useState(initialLayers);
  const [roads, setRoads] = useState(true);
  const [query, setQuery] = useState("");
  const [selected, setSelected] = useState<AndroidMarker | null>(null);
  const [pickedCoord, setPickedCoord] = useState<AndroidPoint | null>(null);
  const [godClickLive, setGodClickLive] = useState(true);
  const [liveTarget, setLiveTarget] = useState<LiveCameraTarget | null>(null);
  const [liveSnap, setLiveSnap] = useState<LiveWorldSnapshot | null>(null);
  const [livePaused, setLivePaused] = useState(false);
  const [questId, setQuestId] = useState("");
  const [page, setPage] = useState(0);
  const [zoom, setZoom] = useState(1);
  const [center, setCenter] = useState<AndroidPoint | null>(null);

  useEffect(() => {
    const abort = new AbortController();
    setError("");
    setIndex(null);
    loadAtlas<AndroidAtlasIndex>(token, abort.signal)
      .then(setIndex)
      .catch((failure: Error) => {
        if (!abort.signal.aborted) setError(failure.message);
      });
    return () => abort.abort();
  }, [token, attempt]);

  useEffect(() => {
    if (!land) return;
    const abort = new AbortController();
    setError("");
    setRegion(null);
    loadAtlas<AndroidAtlasRegion>(token, abort.signal, land)
      .then(setRegion)
      .catch((failure: Error) => {
        if (!abort.signal.aborted) setError(failure.message);
      });
    return () => abort.abort();
  }, [token, land, attempt]);

  // Live God-View polling (every 1.5s) from /ws/godot/admin/live-world.
  useEffect(() => {
    if (livePaused) return;
    let cancelled = false;
    const poll = async () => {
      try {
        const response = await fetch("/ws/godot/admin/live-world", {
          headers: { Authorization: "Bearer " + token },
          cache: "no-store",
        });
        if (!response.ok) return;
        const data = (await response.json()) as LiveWorldSnapshot;
        if (!cancelled) setLiveSnap(data);
      } catch {
        // Silent fallback in offline/mocked environments
      }
    };
    void poll();
    const timer = setInterval(() => void poll(), 1500);
    return () => {
      cancelled = true;
      clearInterval(timer);
    };
  }, [token, livePaused]);

  const matches = useMemo(() => {
    const needle = query.trim().toLocaleLowerCase("pl");
    return (region?.points ?? []).filter(
      (p) =>
        enabled.includes(p.kind) &&
        (!needle || `${p.id} ${p.title} ${p.detail}`.toLocaleLowerCase("pl").includes(needle)),
    );
  }, [enabled, query, region]);

  const pointIndex = useMemo(() => new Map((region?.points ?? []).map((p) => [p.id, p])), [region]);
  const counts = useMemo(() => {
    const result = new Map<AndroidLayer, number>();
    for (const point of region?.points ?? [])
      result.set(point.kind, (result.get(point.kind) ?? 0) + 1);
    return result;
  }, [region]);
  const quest = region?.quests.find((q) => q.id === questId);

  const changeLand = useCallback((id: string, search = "") => {
    setLand(id);
    setRegion(null);
    setSelected(null);
    setPickedCoord(null);
    setQuestId("");
    setQuery(search);
    setPage(0);
    setZoom(1);
    setCenter(null);
    if (!id) setLiveTarget(null);
  }, []);

  const openLiveAt = useCallback(
    (
      targetLand: string,
      x: number,
      z: number,
      label: string,
      markerId?: string,
      followPlayerId?: string,
    ) => {
      setSubTab("map");
      if (targetLand && targetLand !== land) {
        setLand(targetLand);
        setRegion(null);
        setSelected(null);
        setQuestId("");
        setQuery("");
        setPage(0);
        setZoom(2);
      }
      setCenter([x, z]);
      setPickedCoord([x, z]);
      setLiveTarget({
        land: targetLand,
        x,
        z,
        label,
        ...(markerId ? { markerId } : {}),
        ...(followPlayerId ? { followPlayerId } : {}),
      });
    },
    [land],
  );

  const openOnMapFromCatalog = useCallback(
    (targetLand: string, search = "") => {
      setSubTab("map");
      changeLand(targetLand, search);
    },
    [changeLand],
  );

  const showPoint = (p: AndroidMarker) => {
    setSelected(p);
    setCenter(p.position);
    setPickedCoord(p.position);
    if (p.questId) setQuestId(p.questId);
    if (liveTarget && land) {
      setLiveTarget({
        land,
        x: p.position[0],
        z: p.position[1],
        label: p.title,
        markerId: p.id,
      });
    }
  };

  const toggleLayer = (layer: AndroidLayer) => {
    setEnabled((old) =>
      old.includes(layer) ? old.filter((value) => value !== layer) : [...old, layer],
    );
    setPage(0);
  };

  const landPlayers = useMemo(
    () => (liveSnap?.players ?? []).filter((p) => p.land === land),
    [liveSnap, land],
  );

  const span = region ? region.size / zoom : 1;
  const origin = (axis: 0 | 1) =>
    Math.min(
      (region?.size ?? 1) - span,
      Math.max(0, (center?.[axis] ?? (region?.size ?? 1) / 2) - span / 2),
    );
  const order = [...matches].sort((a, b) => layers.indexOf(b.kind) - layers.indexOf(a.kind));
  const view = order
    .slice()
    .reverse()
    .slice(page * 60, (page + 1) * 60);

  const currentLandName =
    index?.regions.find((row) => row.id === (liveTarget?.land || land))?.name ??
    (liveTarget?.land || land);

  return (
    <section className="ki-android-atlas" aria-label="Świat Superior w Androidzie">
      <header>
        <div>
          <h2>Świat Superior</h2>
          <p>
            {index
              ? `Android · aktualizacja ${index.version} · ${new Date(index.createdAt).toLocaleDateString("pl-PL", { timeZone: "UTC" })}`
              : "Android · Godot"}
            {liveSnap && (
              <>
                {" · "}
                <span className="ki-live-inline-pill">● LIVE: {liveSnap.count} online</span>
              </>
            )}
          </p>
        </div>
        {index && subTab === "map" && (
          <label>
            Obszar
            <select value={land} onChange={(event) => changeLand(event.target.value)}>
              <option value="">Cała planeta</option>
              {index.regions.map((r) => (
                <option key={r.id} value={r.id}>
                  {r.name}
                  {(liveSnap?.byLand[r.id] ?? 0) > 0 ? ` (${liveSnap!.byLand[r.id]} online)` : ""}
                </option>
              ))}
            </select>
          </label>
        )}
      </header>

      <nav className="ki-superior-subtabs" aria-label="Widoki Świata Superior">
        <button type="button" aria-pressed={subTab === "map"} onClick={() => setSubTab("map")}>
          🗺️ Mapa i Monitoring Live
        </button>
        <button
          type="button"
          aria-pressed={subTab === "bosses"}
          onClick={() => setSubTab("bosses")}
        >
          👑 Bossowie ({BOSS_CATALOG.length})
        </button>
        <button
          type="button"
          aria-pressed={subTab === "monsters"}
          onClick={() => setSubTab("monsters")}
        >
          👹 Potwory ({MONSTER_BASE.length})
        </button>
        <button type="button" aria-pressed={subTab === "items"} onClick={() => setSubTab("items")}>
          🎒 Przedmioty ({ITEM_CATALOG.length})
        </button>
      </nav>

      {subTab === "bosses" && (
        <AdminBossesCatalog onOpenOnMap={openOnMapFromCatalog} onOpenLive={openLiveAt} />
      )}
      {subTab === "monsters" && (
        <AdminMonstersCatalog onOpenOnMap={openOnMapFromCatalog} onOpenLive={openLiveAt} />
      )}
      {subTab === "items" && <AdminItemsCatalog />}

      {subTab === "map" && (
        <>
          {error && (
            <p className="ki-android-atlas-error" role="alert">
              {error}{" "}
              <button type="button" onClick={() => setAttempt((n) => n + 1)}>
                Ponów
              </button>
            </p>
          )}
          {!error && (!index || (land && !region)) && (
            <p role="status">Wczytywanie danych Androida…</p>
          )}

          {index && !land && (
            <div className="ki-android-planet">
              {liveSnap && liveSnap.players.length > 0 && (
                <div className="ki-planet-live-bar">
                  <strong>👁️ Aktywni gracze w Świecie Godot ({liveSnap.players.length}):</strong>
                  <div className="ki-android-region-links">
                    {liveSnap.players.map((p) => (
                      <button
                        key={p.id}
                        type="button"
                        className="ki-superior-live-btn"
                        onClick={() =>
                          openLiveAt(p.land, p.x, p.z, `Gracz: ${p.name}`, undefined, p.id)
                        }
                      >
                        👁️ {p.name} (Lv.{p.level} · {p.land})
                      </button>
                    ))}
                  </div>
                </div>
              )}
              <svg
                viewBox={`0 0 ${index.width} ${index.height}`}
                aria-label="Kontury planety z atlasu Godota"
              >
                <image href={index.image} width={index.width} height={index.height} />
                {index.regions.map((r) => (
                  <g key={r.id}>
                    {r.islandPin ? (
                      <circle
                        cx={r.islandPin[0]}
                        cy={r.islandPin[1]}
                        r={19}
                        fill="#073746"
                        stroke="#98eff0"
                        strokeWidth={4}
                        onClick={() => changeLand(r.id)}
                      >
                        <title>{r.name}</title>
                      </circle>
                    ) : (
                      <>
                        {r.outline.map((p, i) => {
                          const next = r.outline[(i + 1) % r.outline.length];
                          if (!next || Math.abs(p[0] - next[0]) > 800) return null;
                          return (
                            <line
                              key={i}
                              x1={p[0]}
                              y1={p[1]}
                              x2={next[0]}
                              y2={next[1]}
                              stroke="#ffe4ae"
                              strokeOpacity={0.62}
                              strokeWidth={2}
                            />
                          );
                        })}
                        <text
                          className="ki-android-atlas-continent"
                          x={r.label.x}
                          y={Math.min(index.height - 32, r.label.y)}
                          onClick={() => changeLand(r.id)}
                        >
                          {r.name}
                          {(liveSnap?.byLand[r.id] ?? 0) > 0 ? ` ● ${liveSnap!.byLand[r.id]}` : ""}
                        </text>
                      </>
                    )}
                  </g>
                ))}
                {index.bosses.map((boss) => (
                  <g
                    className="ki-android-atlas-planet-boss"
                    key={boss.id}
                    transform={`translate(${boss.position[0]} ${boss.position[1]})`}
                    onClick={() => changeLand(boss.land, boss.id)}
                  >
                    <path
                      d="M 0 -16 L 16 0 L 0 16 L -16 0 Z"
                      fill="#f66a59"
                      stroke="#240e12"
                      strokeWidth={4}
                    >
                      <title>{boss.title}</title>
                    </path>
                  </g>
                ))}
              </svg>
              <div className="ki-android-region-links">
                {index.regions.map((r) => (
                  <button type="button" key={r.id} onClick={() => changeLand(r.id)}>
                    {r.name}
                    {(liveSnap?.byLand[r.id] ?? 0) > 0 ? ` · 🟢 ${liveSnap!.byLand[r.id]}` : ""}
                  </button>
                ))}
              </div>
              <details>
                <summary>Aktywni bossowie ({index.bosses.length})</summary>
                <div className="ki-android-region-links">
                  {index.bosses.map((boss) => (
                    <button
                      type="button"
                      key={boss.id}
                      onClick={() => changeLand(boss.land, boss.id)}
                    >
                      {boss.title}
                    </button>
                  ))}
                </div>
              </details>
              <details>
                <summary>Bossowie w przygotowaniu ({index.pendingBosses.length})</summary>
                <p>Modele bez aktywnych aren w tej aktualizacji Androida.</p>
                <ul>
                  {index.pendingBosses.map((name) => (
                    <li key={name}>{name}</li>
                  ))}
                </ul>
              </details>
            </div>
          )}

          {region && land === region.id && (
            <>
              <div className="ki-android-atlas-toolbar">
                <label>
                  Szukaj punktu{" "}
                  <input
                    value={query}
                    onChange={(event) => {
                      setQuery(event.target.value);
                      setPage(0);
                    }}
                    placeholder="Nazwa, ID, potwór, quest…"
                  />
                </label>
                <label>
                  <input
                    type="checkbox"
                    checked={roads}
                    onChange={(event) => setRoads(event.target.checked)}
                  />{" "}
                  Drogi
                </label>
                <button
                  type="button"
                  aria-pressed={godClickLive}
                  className={godClickLive ? "ki-superior-live-btn" : ""}
                  onClick={() => setGodClickLive((v) => !v)}
                  title="Po włączeniu każde kliknięcie na mapie od razu otwiera lub przesuwa okno Zobacz Live"
                >
                  👁️ Tryb Boga (klik = Live)
                </button>
                <button
                  type="button"
                  className="ki-superior-live-btn"
                  onClick={() => {
                    const pt = pickedCoord ??
                      selected?.position ?? [region.size / 2, region.size / 2];
                    openLiveAt(
                      land,
                      pt[0],
                      pt[1],
                      selected?.title ?? `Punkt (${fmt(pt[0])}, ${fmt(pt[1])})`,
                      selected?.id,
                    );
                  }}
                >
                  👁️ Zobacz Live
                </button>
                <button
                  type="button"
                  disabled={zoom <= 1}
                  onClick={() => setZoom((z) => z / 2)}
                  aria-label="Oddal"
                >
                  −
                </button>
                <button
                  type="button"
                  disabled={zoom >= 16}
                  onClick={() => setZoom((z) => z * 2)}
                  aria-label="Przybliż"
                >
                  +
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setZoom(1);
                    setCenter(null);
                  }}
                >
                  Cały obszar
                </button>
              </div>
              <div className="ki-android-atlas-layers" aria-label="Warstwy mapy">
                {layers
                  .filter((k) => counts.has(k))
                  .map((k) => (
                    <button
                      type="button"
                      key={k}
                      aria-pressed={enabled.includes(k)}
                      onClick={() => toggleLayer(k)}
                    >
                      <span style={{ color: ANDROID_LAYERS[k][1] }}>{ANDROID_LAYERS[k][2]}</span>{" "}
                      {ANDROID_LAYERS[k][0]} {counts.get(k)}
                    </button>
                  ))}
              </div>

              <div className={`ki-android-atlas-content ${liveTarget ? "has-live-viewport" : ""}`}>
                <div>
                  <svg
                    className="ki-android-land"
                    data-testid="android-superior-map"
                    viewBox={`${origin(0)} ${origin(1)} ${span} ${span}`}
                    aria-label={`Mapa terenu ${index?.regions.find((row) => row.id === land)?.name ?? land}`}
                    onClick={(event) => {
                      const rect = event.currentTarget.getBoundingClientRect();
                      const gx = origin(0) + ((event.clientX - rect.left) / rect.width) * span;
                      const gz = origin(1) + ((event.clientY - rect.top) / rect.height) * span;
                      setCenter([gx, gz]);
                      setPickedCoord([gx, gz]);
                      if (godClickLive) {
                        setLiveTarget({
                          land,
                          x: gx,
                          z: gz,
                          label: `Punkt (${fmt(gx)}, ${fmt(gz)})`,
                        });
                      }
                    }}
                  >
                    <image href={region.image} width={region.size} height={region.size} />
                    {roads &&
                      region.roads.map((road, i) => (
                        <polyline
                          key={i}
                          points={road.points.map((p) => p.join(",")).join(" ")}
                          className={`android-road android-road-${road.tier}`}
                        />
                      ))}
                    {order.map((p) => (
                      <g
                        key={p.id}
                        transform={`translate(${p.position[0]} ${p.position[1]})`}
                        onClick={(event) => {
                          event.stopPropagation();
                          showPoint(p);
                        }}
                      >
                        {(p.kind === "capital" || selected?.id === p.id) && p.radius && (
                          <circle r={p.radius} fill={ANDROID_LAYERS[p.kind][1]} fillOpacity=".13" />
                        )}
                        <circle
                          r={span / (p.kind === "scenery" ? 405 : p.kind === "spawn" ? 195 : 106)}
                          fill={ANDROID_LAYERS[p.kind][1]}
                          stroke={selected?.id === p.id ? "white" : "#17222b"}
                          strokeWidth={span / 450}
                        >
                          <title>{p.title}</title>
                        </circle>
                      </g>
                    ))}
                    {/* Live Android Godot players directly on the continent map */}
                    {landPlayers.map((p) => (
                      <g
                        key={`live-player-${p.id}`}
                        transform={`translate(${p.x} ${p.z})`}
                        onClick={(event) => {
                          event.stopPropagation();
                          openLiveAt(p.land, p.x, p.z, `Gracz: ${p.name}`, undefined, p.id);
                        }}
                      >
                        <circle
                          r={span / 52}
                          fill="#38bdf8"
                          fillOpacity="0.24"
                          stroke="#7ce8ff"
                          strokeWidth={span / 350}
                        />
                        <circle
                          r={span / 95}
                          fill={p.gmForm ? "#ffd86b" : "#38f2ff"}
                          stroke="#06121c"
                          strokeWidth={span / 400}
                        >
                          <title>
                            {p.name} (Lv.{p.level}) — kliknij, aby śledzić Live
                          </title>
                        </circle>
                      </g>
                    ))}
                    {liveTarget && liveTarget.land === land && (
                      <rect
                        x={liveTarget.x - span * 0.08}
                        y={liveTarget.z - span * 0.06}
                        width={span * 0.16}
                        height={span * 0.12}
                        fill="rgba(72, 232, 255, 0.12)"
                        stroke="#7ce8ff"
                        strokeWidth={span / 320}
                        strokeDasharray={`${span / 80} ${span / 120}`}
                        pointerEvents="none"
                      />
                    )}
                    {selected && (
                      <circle
                        cx={selected.position[0]}
                        cy={selected.position[1]}
                        r={span / 77}
                        fill="none"
                        stroke="white"
                        strokeWidth={span / 290}
                        pointerEvents="none"
                      />
                    )}
                  </svg>
                  {pickedCoord && (
                    <div className="ki-picked-coord-bar">
                      <span>
                        Wybrany punkt:{" "}
                        <code>
                          X {fmt(pickedCoord[0])} · Z {fmt(pickedCoord[1])}
                        </code>
                      </span>
                      <button
                        type="button"
                        className="ki-superior-live-btn"
                        onClick={() =>
                          openLiveAt(
                            land,
                            pickedCoord[0],
                            pickedCoord[1],
                            `Punkt (${fmt(pickedCoord[0])}, ${fmt(pickedCoord[1])})`,
                          )
                        }
                      >
                        👁️ Zobacz Live tutaj
                      </button>
                    </div>
                  )}
                  {region.procedural && (
                    <small>Podkład odtworzony z algorytmu wyspy w Godocie.</small>
                  )}
                </div>

                {liveTarget && liveTarget.land === land && (
                  <AdminGodotLiveViewport
                    token={token}
                    target={liveTarget}
                    region={region}
                    landName={currentLandName}
                    players={liveSnap?.players ?? []}
                    feed={liveSnap?.feed ?? []}
                    onlineTotal={liveSnap?.count ?? 0}
                    livePaused={livePaused}
                    onTogglePause={() => setLivePaused((p) => !p)}
                    onMoveCamera={(next) => {
                      setLiveTarget(next);
                      setCenter([next.x, next.z]);
                      setPickedCoord([next.x, next.z]);
                    }}
                    onSelectMarker={(marker) => setSelected(marker)}
                    onClose={() => setLiveTarget(null)}
                  />
                )}

                <aside>
                  {selected && (
                    <MarkerDetails
                      point={selected}
                      onOpenLive={() =>
                        openLiveAt(
                          land,
                          selected.position[0],
                          selected.position[1],
                          selected.title,
                          selected.id,
                        )
                      }
                    />
                  )}
                  <label>
                    Zadania w krainie
                    <select value={questId} onChange={(e) => setQuestId(e.target.value)}>
                      <option value="">Wybierz zadanie · {region.quests.length}</option>
                      {region.quests.map((q) => (
                        <option key={q.id} value={q.id}>
                          {q.id} · {q.title}
                        </option>
                      ))}
                    </select>
                  </label>
                  {quest && (
                    <section className="ki-android-atlas-selection">
                      <strong>
                        {quest.title} · poz. {quest.level}
                      </strong>
                      <p>{quest.summary}</p>
                      <p>
                        {quest.active
                          ? `Zleca ${quest.giver}`
                          : "Pozycja z katalogu · wyłączona w tej aktualizacji"}
                      </p>
                      {quest.sourceLand !== land && (
                        <button
                          type="button"
                          onClick={() => {
                            changeLand(quest.sourceLand);
                            setQuestId(quest.id);
                          }}
                        >
                          Kraina zlecenia ·{" "}
                          {index?.regions.find((entry) => entry.id === quest.sourceLand)?.name}
                        </button>
                      )}
                      {quest.giverPoints.map((id) => (
                        <PointLink key={id} marker={pointIndex.get(id)} select={showPoint} />
                      ))}
                      <ol>
                        {quest.objectives.map((o) => (
                          <li key={o.id}>
                            {o.title}
                            {o.refs.length === 0 && <small> · brak pozycji w tej krainie</small>}
                            {o.refs.length > 0 && (
                              <details>
                                <summary>Punkty ({o.refs.length})</summary>
                                {o.refs.map((id) => (
                                  <PointLink
                                    key={id}
                                    marker={pointIndex.get(id)}
                                    select={showPoint}
                                  />
                                ))}
                              </details>
                            )}
                          </li>
                        ))}
                      </ol>
                    </section>
                  )}
                  <div className="ki-android-atlas-list" aria-label="Wyniki wyszukiwania">
                    <strong>Widoczne punkty · {matches.length}</strong>
                    {view.map((p) => (
                      <PointLink key={p.id} marker={p} select={showPoint} />
                    ))}
                    {matches.length === 0 && <p>Brak punktów dla wybranych filtrów.</p>}
                  </div>
                  <div className="ki-android-atlas-pages">
                    <button
                      type="button"
                      onClick={() => setPage((p) => p - 1)}
                      disabled={page === 0}
                    >
                      Wstecz
                    </button>
                    <button
                      type="button"
                      onClick={() => setPage((p) => p + 1)}
                      disabled={(page + 1) * 60 >= matches.length}
                    >
                      Dalej
                    </button>
                  </div>
                  {region.unmapped.length > 0 && (
                    <details>
                      <summary>
                        Pozycje katalogowe bez współrzędnych Godota ({region.unmapped.length})
                      </summary>
                      <ul>
                        {region.unmapped.map((p) => (
                          <li key={p.id}>
                            <strong>{p.title}</strong> · {p.detail}
                          </li>
                        ))}
                      </ul>
                    </details>
                  )}
                </aside>
              </div>
            </>
          )}
        </>
      )}
    </section>
  );
}

function PointLink({
  marker,
  select,
}: {
  marker: AndroidMarker | undefined;
  select: (point: AndroidMarker) => void;
}) {
  if (!marker) return null;
  const [, color, glyph] = ANDROID_LAYERS[marker.kind];
  return (
    <button className="ki-android-atlas-point" type="button" onClick={() => select(marker)}>
      <span style={{ color }} aria-hidden="true">
        {glyph}
      </span>{" "}
      {marker.title}
    </button>
  );
}

function MarkerDetails({ point, onOpenLive }: { point: AndroidMarker; onOpenLive: () => void }) {
  return (
    <section className="ki-android-atlas-selection" aria-label="Szczegóły punktu">
      <h3>{point.title}</h3>
      <p>
        {ANDROID_LAYERS[point.kind][0]}
        {point.level === undefined ? "" : ` · poz. ${point.level}`}
      </p>
      <div style={{ marginBottom: "0.55rem" }}>
        <button type="button" className="ki-superior-live-btn" onClick={onOpenLive}>
          👁️ Zobacz Live
        </button>
      </div>
      <dl>
        <dt>Identyfikator</dt>
        <dd>{point.id}</dd>
        <dt>Pozycja Godot</dt>
        <dd>
          X {fmt(point.position[0])} · Z {fmt(point.position[1])}
        </dd>
        {point.arena && (
          <>
            <dt>Arena</dt>
            <dd>{point.arena}</dd>
          </>
        )}
        {point.radius !== undefined && (
          <>
            <dt>Promień</dt>
            <dd>{fmt(point.radius)}</dd>
          </>
        )}
        {point.stats && (
          <>
            <dt>Statystyki</dt>
            <dd>
              {fmt(point.stats.hp)} HP · {point.stats.atk} ATK · {point.stats.def} DEF ·{" "}
              {point.stats.xp} PD
            </dd>
          </>
        )}
        {point.gold !== undefined && (
          <>
            <dt>Złoto</dt>
            <dd>{fmt(point.gold)}</dd>
          </>
        )}
        {point.item && (
          <>
            <dt>Przedmiot</dt>
            <dd>{point.item}</dd>
          </>
        )}
      </dl>
      {point.detail && <p>{point.detail}</p>}
      {point.eventSpawn && (
        <p>
          Po aktywacji · {point.eventSpawnCount} × {point.eventSpawn}
        </p>
      )}
      {point.loot && point.loot.length > 0 && (
        <details>
          <summary>Łup bossa</summary>
          <ul>
            {point.loot.map((item) => (
              <li key={item.itemId}>
                {item.itemName} · {item.chancePercent}%
              </li>
            ))}
          </ul>
        </details>
      )}
      {point.grid && (
        <details>
          <summary>Plan podziemia</summary>
          <pre>
            {point.grid
              .map((row, z) =>
                [...row]
                  .map((cell, x) =>
                    point.entryCell?.[0] === x && point.entryCell[1] === z
                      ? "E"
                      : point.exitCell?.[0] === x && point.exitCell[1] === z
                        ? "X"
                        : cell,
                  )
                  .join(""),
              )
              .join("\n")}
          </pre>
          <small>E · wejście, X · wyjście</small>
        </details>
      )}
    </section>
  );
}
