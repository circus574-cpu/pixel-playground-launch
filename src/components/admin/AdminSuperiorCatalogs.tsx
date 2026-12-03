import { useMemo, useState } from "react";
import { BOSS_CATALOG } from "@/game/bosses/catalog";
import { MONSTER_BASE } from "@/game/monsters/base.generated";
import { monsterDef } from "@/game/monsters/catalog";
import { ITEM_CATALOG, getItemById, getItemIconUrl } from "@/game/items";
import type { ItemCategory, ItemRarity } from "@/game/items/types";
import { itemBonuses, itemSourceGroups, monsterDrops, percent } from "@/game/admin/contentCatalog";
import { MonsterThumbnail } from "./AdminCatalogInfo";

type CatalogActionProps = {
  onOpenOnMap: (land: string, search?: string) => void;
  onOpenLive: (land: string, x: number, z: number, label: string, markerId?: string) => void;
};

const CONTINENT_NAMES: Record<string, string> = {
  verdant: "Verdantia",
  aether: "Aetheria",
  nexus: "Nexus-9",
  pyra: "Pyra",
  all: "Wszystkie",
  neutral: "Neutralne",
};

const RARITY_META: Record<ItemRarity, { label: string; color: string }> = {
  common: { label: "Zwykły", color: "#cbd5e1" },
  uncommon: { label: "Niepospolity", color: "#4ade80" },
  rare: { label: "Rzadki", color: "#38bdf8" },
  epic: { label: "Epicki", color: "#f59e0b" },
  legendary: { label: "Legendarny", color: "#fb7185" },
};

const CATEGORY_LABELS: Record<ItemCategory, string> = {
  weapon: "Broń",
  armor: "Zbroja",
  helmet: "Hełm",
  gloves: "Rękawice",
  boots: "Buty",
  legs: "Spodnie",
  shield: "Tarcza",
  accessory: "Akcesorium",
  amulet: "Amulet",
  ring: "Pierścień",
  artifact: "Artefakt",
  buff: "Pasywny buff",
  consumable: "Użytkowy",
  material: "Materiał",
  tool: "Narzędzie",
  quest: "Zadaniowy",
};

const fmt = (n: number) => n.toLocaleString("pl-PL", { maximumFractionDigits: 1 });

/** Exact Godot arena coordinates for all 8 world bosses (client-safe mirror of stage4Data). */
const GODOT_BOSS_ARENAS: Record<string, { continent: string; x: number; z: number }> = {
  ygdrasha: { continent: "verdant", x: 1899.3, z: 3176.8 },
  thorgar: { continent: "verdant", x: 2678.3, z: 1193.2 },
  "arcykaplan-pustki": { continent: "aether", x: 1772.6, z: 3038.1 },
  aurelith: { continent: "aether", x: 3582.5, z: 2070.3 },
  "arbiter-zero": { continent: "nexus", x: 3406.2, z: 3078.2 },
  "hydra-rdzen": { continent: "nexus", x: 3501.1, z: 1661.9 },
  kharzul: { continent: "pyra", x: 647.2, z: 2158.2 },
  pyrrhax: { continent: "pyra", x: 3434.3, z: 1597.2 },
};

/** Visual catalog of all 8 World Bosses with portraits, live animation toggle, phases, loot and God-View jump. */
export function AdminBossesCatalog({ onOpenOnMap, onOpenLive }: CatalogActionProps) {
  const [continent, setContinent] = useState("all");
  const [animatedId, setAnimatedId] = useState<string | null>(null);
  const [expandedId, setExpandedId] = useState<string | null>(null);

  const bosses = useMemo(
    () => BOSS_CATALOG.filter((b) => continent === "all" || b.continent === continent),
    [continent],
  );

  return (
    <section className="ki-superior-catalog" aria-label="Katalog bossów Superior">
      <div className="ki-superior-catalog-bar">
        <div className="ki-superior-filter-pills">
          {["all", "verdant", "aether", "nexus", "pyra"].map((c) => (
            <button
              key={c}
              type="button"
              aria-pressed={continent === c}
              onClick={() => setContinent(c)}
            >
              {CONTINENT_NAMES[c] ?? c}
            </button>
          ))}
        </div>
        <small>
          Wyświetlono {bosses.length} z {BOSS_CATALOG.length} bossów świata Superior
        </small>
      </div>

      <div className="ki-superior-boss-grid">
        {bosses.map((boss) => {
          const androidMeta = GODOT_BOSS_ARENAS[boss.id];
          const isAnim = animatedId === boss.id;
          const isOpen = expandedId === boss.id;
          const fallbackPortrait = `/game/bosses/premium/${boss.id}.webp`;
          const portraitSrc = isAnim && boss.animWebpUrl ? boss.animWebpUrl : fallbackPortrait;
          const effHp = Math.round(boss.stats.hp * (boss.mult?.hp ?? 1));
          const effAtk = Math.round(boss.stats.atk * (boss.mult?.atk ?? 1));
          const effDef = Math.round(boss.stats.def * (boss.mult?.def ?? 1));

          return (
            <article key={boss.id} className="ki-superior-boss-card">
              <div className="ki-superior-boss-media">
                <img
                  src={portraitSrc}
                  alt={boss.name}
                  loading="lazy"
                  onError={(e) => {
                    const img = e.currentTarget as HTMLImageElement;
                    if (boss.animWebpUrl && !img.src.endsWith(boss.animWebpUrl)) {
                      img.src = boss.animWebpUrl;
                    }
                  }}
                />
                <span className="ki-superior-badge-lv">Poz. {boss.level}</span>
                <button
                  type="button"
                  className="ki-superior-anim-toggle"
                  onClick={() => setAnimatedId(isAnim ? null : boss.id)}
                >
                  {isAnim ? "⏸ Portret" : "▶ Animacja 3D"}
                </button>
              </div>
              <div className="ki-superior-boss-body">
                <p className="ki-superior-meta-top">
                  {CONTINENT_NAMES[boss.continent] ?? boss.continent} · {boss.locationName}
                </p>
                <h3>{boss.name}</h3>
                <p className="ki-superior-subtitle">{boss.title}</p>

                <div className="ki-superior-stat-row">
                  <span>❤️ {fmt(effHp)} HP</span>
                  <span>⚔️ {effAtk} ATK</span>
                  <span>🛡️ {effDef} DEF</span>
                  <span>✨ {fmt(boss.stats.xp)} XP</span>
                </div>

                {androidMeta && (
                  <p className="ki-superior-coords">
                    Arena Godot:{" "}
                    <code>
                      X {fmt(androidMeta.x)} · Z {fmt(androidMeta.z)}
                    </code>
                  </p>
                )}

                <p className="ki-superior-weakness">
                  <b>Słabość:</b> {boss.weakness}
                </p>

                <div className="ki-superior-card-actions">
                  {androidMeta && (
                    <>
                      <button
                        type="button"
                        className="ki-superior-live-btn"
                        onClick={() =>
                          onOpenLive(
                            androidMeta.continent,
                            androidMeta.x,
                            androidMeta.z,
                            boss.name,
                            boss.id,
                          )
                        }
                      >
                        👁️ Zobacz Live
                      </button>
                      <button
                        type="button"
                        onClick={() => onOpenOnMap(androidMeta.continent, boss.id)}
                      >
                        📍 Pokaż na mapie
                      </button>
                    </>
                  )}
                  <button type="button" onClick={() => setExpandedId(isOpen ? null : boss.id)}>
                    {isOpen ? "Zwiń szczegóły" : "Fazy i łup"}
                  </button>
                </div>

                {isOpen && (
                  <div className="ki-superior-boss-details">
                    <p>{boss.lore}</p>
                    <h4>Fazy walki ({boss.phases.length})</h4>
                    <ul>
                      {boss.phases.map((ph) => (
                        <li key={ph.phaseNumber}>
                          <b>
                            Faza {ph.phaseNumber} ({ph.hpThresholdPercent}% HP) — {ph.name}:
                          </b>{" "}
                          {ph.description}
                        </li>
                      ))}
                    </ul>
                    <h4>Tabela łupów ({boss.lootTable.length})</h4>
                    <ul className="ki-superior-loot-list">
                      {boss.lootTable.map((drop) => {
                        const itemDef = getItemById(drop.itemId);
                        return (
                          <li key={drop.itemId}>
                            <img
                              src={getItemIconUrl(drop.itemId)}
                              alt=""
                              width={22}
                              height={22}
                              loading="lazy"
                              onError={(e) => {
                                (e.currentTarget as HTMLImageElement).style.visibility = "hidden";
                              }}
                            />
                            <span>
                              <b>{itemDef?.name ?? drop.itemId}</b> ({drop.minCount}–{drop.maxCount}{" "}
                              szt.)
                            </span>
                            <span className="ki-superior-drop-pct">{drop.chancePercent}%</span>
                          </li>
                        );
                      })}
                    </ul>
                  </div>
                )}
              </div>
            </article>
          );
        })}
      </div>
    </section>
  );
}

/** Visual Bestiary of all 40+ monsters with actual rendered game sprites, combat stats, abilities and drops. */
export function AdminMonstersCatalog({ onOpenOnMap }: CatalogActionProps) {
  const [continent, setContinent] = useState("all");
  const [query, setQuery] = useState("");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const list = useMemo(() => {
    const needle = query.trim().toLocaleLowerCase("pl");
    return MONSTER_BASE.filter((m) => {
      if (continent !== "all" && m.world !== continent) return false;
      if (!needle) return true;
      return `${m.id} ${m.name} ${m.archetype} ${m.loot.join(" ")}`
        .toLocaleLowerCase("pl")
        .includes(needle);
    }).sort((a, b) => a.level - b.level || a.name.localeCompare(b.name, "pl"));
  }, [continent, query]);

  return (
    <section className="ki-superior-catalog" aria-label="Bestiariusz potworów Superior">
      <div className="ki-superior-catalog-bar">
        <input
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Szukaj potwora, ID lub łupu…"
          aria-label="Szukaj potwora"
        />
        <div className="ki-superior-filter-pills">
          {["all", "verdant", "aether", "nexus", "pyra"].map((c) => (
            <button
              key={c}
              type="button"
              aria-pressed={continent === c}
              onClick={() => setContinent(c)}
            >
              {CONTINENT_NAMES[c] ?? c}
            </button>
          ))}
        </div>
        <small>
          Potwory: {list.length} / {MONSTER_BASE.length}
        </small>
      </div>

      <div className="ki-superior-monster-grid">
        {list.map((m) => {
          const def = monsterDef(m.id);
          const drops = monsterDrops(m.id);
          const expanded = selectedId === m.id;
          return (
            <article key={m.id} className="ki-superior-monster-card">
              <div className="ki-superior-monster-head">
                <MonsterThumbnail id={m.id} />
                <div>
                  <p className="ki-superior-meta-top">
                    {CONTINENT_NAMES[m.world] ?? m.world} · Poz. {m.level} · {m.size}
                  </p>
                  <h3>{m.name}</h3>
                  <small>
                    <code>{m.id}</code>
                  </small>
                </div>
              </div>
              <div className="ki-superior-stat-row">
                <span>❤️ {fmt(m.hp)}</span>
                <span>⚔️ {m.atk}</span>
                <span>🛡️ {m.def}</span>
                <span>✨ {m.xp} XP</span>
              </div>
              <p className="ki-superior-monster-meta">
                Zasięg: {m.range} · Aggro: {m.agro} · Szybkość: {m.speed} · Typ: {m.archetype}
              </p>
              <div className="ki-superior-card-actions">
                <button type="button" onClick={() => onOpenOnMap(m.world, m.name)}>
                  📍 Spawny na mapie
                </button>
                <button type="button" onClick={() => setSelectedId(expanded ? null : m.id)}>
                  {expanded ? "Zwiń" : "Skille i łup"}
                </button>
              </div>
              {expanded && (
                <div className="ki-superior-monster-details">
                  {def.skills && def.skills.length > 0 && (
                    <>
                      <h4>Umiejętności ({def.skills.length})</h4>
                      <ul>
                        {def.skills.map((sk) => (
                          <li key={sk.id}>
                            <b>{sk.name}</b> ({sk.mode}, CD {(sk.cd / 1000).toFixed(1)}s, zasięg{" "}
                            {sk.range})
                          </li>
                        ))}
                      </ul>
                    </>
                  )}
                  <h4>Łup gatunkowy</h4>
                  <ul>
                    {drops.map((d) => (
                      <li key={d.id}>
                        <b>{d.name}</b> · {percent(d.chance)}
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </article>
          );
        })}
      </div>
    </section>
  );
}

/** Complete visual catalog of all 366 game items with icons, rarity frames, stats, crafting recipes and drop sources. */
export function AdminItemsCatalog() {
  const [query, setQuery] = useState("");
  const [category, setCategory] = useState<string>("all");
  const [rarity, setRarity] = useState<string>("all");
  const [continent, setContinent] = useState<string>("all");
  const [page, setPage] = useState(0);
  const [expandedId, setExpandedId] = useState<string | null>(null);

  const categories = useMemo(() => {
    const set = new Set<ItemCategory>();
    for (const item of ITEM_CATALOG) set.add(item.category);
    return [...set];
  }, []);

  const filtered = useMemo(() => {
    const needle = query.trim().toLocaleLowerCase("pl");
    return ITEM_CATALOG.filter((item) => {
      if (category !== "all" && item.category !== category) return false;
      if (rarity !== "all" && item.rarity !== rarity) return false;
      if (continent !== "all" && item.sourceContinent !== continent) return false;
      if (!needle) return true;
      return `${item.id} ${item.name} ${item.description} ${item.effectDescription ?? ""}`
        .toLocaleLowerCase("pl")
        .includes(needle);
    });
  }, [query, category, rarity, continent]);

  const pageSize = 48;
  const pageItems = filtered.slice(page * pageSize, (page + 1) * pageSize);

  return (
    <section className="ki-superior-catalog" aria-label="Katalog przedmiotów Superior">
      <div className="ki-superior-catalog-bar">
        <input
          value={query}
          onChange={(e) => {
            setQuery(e.target.value);
            setPage(0);
          }}
          placeholder="Szukaj przedmiotu, ID, efektu…"
          aria-label="Szukaj przedmiotu"
        />
        <select
          value={category}
          aria-label="Kategoria przedmiotu"
          onChange={(e) => {
            setCategory(e.target.value);
            setPage(0);
          }}
        >
          <option value="all">Wszystkie kategorie</option>
          {categories.map((cat) => (
            <option key={cat} value={cat}>
              {CATEGORY_LABELS[cat] ?? cat}
            </option>
          ))}
        </select>
        <select
          value={rarity}
          aria-label="Rzadkość przedmiotu"
          onChange={(e) => {
            setRarity(e.target.value);
            setPage(0);
          }}
        >
          <option value="all">Wszystkie rzadkości</option>
          {(Object.keys(RARITY_META) as ItemRarity[]).map((r) => (
            <option key={r} value={r}>
              {RARITY_META[r].label}
            </option>
          ))}
        </select>
        <select
          value={continent}
          aria-label="Kontynent przedmiotu"
          onChange={(e) => {
            setContinent(e.target.value);
            setPage(0);
          }}
        >
          <option value="all">Wszystkie kontynenty</option>
          {["verdant", "aether", "nexus", "pyra", "neutral"].map((c) => (
            <option key={c} value={c}>
              {CONTINENT_NAMES[c] ?? c}
            </option>
          ))}
        </select>
        <small>
          Znaleziono {filtered.length} z {ITEM_CATALOG.length} przedmiotów
        </small>
      </div>

      <div className="ki-superior-item-grid">
        {pageItems.map((item) => {
          const rm = RARITY_META[item.rarity] ?? RARITY_META.common;
          const bonuses = itemBonuses(item.stats);
          const isOpen = expandedId === item.id;
          const sources = isOpen ? itemSourceGroups(item.id) : null;

          return (
            <article
              key={item.id}
              className="ki-superior-item-card"
              style={{ borderColor: `${rm.color}66` }}
            >
              <div className="ki-superior-item-head">
                <div className="ki-superior-item-icon" style={{ borderColor: rm.color }}>
                  <img
                    src={getItemIconUrl(item.id)}
                    alt={item.name}
                    width={44}
                    height={44}
                    loading="lazy"
                    onError={(e) => {
                      (e.currentTarget as HTMLImageElement).src = "/game/icons-v2/coin.webp";
                    }}
                  />
                </div>
                <div>
                  <span className="ki-superior-rarity-tag" style={{ color: rm.color }}>
                    {rm.label} · {CATEGORY_LABELS[item.category] ?? item.category}
                  </span>
                  <h3>{item.name}</h3>
                  <small>
                    <code>{item.id}</code>
                    {item.level ? ` · Poz. ${item.level}` : ""}
                    {item.price > 0 ? ` · 🪙 ${fmt(item.price)}` : ""}
                  </small>
                </div>
              </div>

              <p className="ki-superior-item-desc">{item.description}</p>
              {bonuses.length > 0 && (
                <div className="ki-superior-stat-row">
                  {bonuses.map((b) => (
                    <span key={b}>{b}</span>
                  ))}
                </div>
              )}
              {item.effectDescription && (
                <p className="ki-superior-item-effect">{item.effectDescription}</p>
              )}

              <button
                type="button"
                className="ki-superior-item-more"
                onClick={() => setExpandedId(isOpen ? null : item.id)}
              >
                {isOpen ? "Ukryj źródła zdobycia" : "Skąd zdobyć (drop / craft / boss)"}
              </button>

              {isOpen && sources && (
                <div className="ki-superior-item-sources">
                  {sources.shop !== null && <p>🛒 Sklep: {fmt(sources.shop)} monet</p>}
                  {sources.bosses.length > 0 && (
                    <div>
                      <b>👑 Bossowie:</b>
                      <ul>
                        {sources.bosses.map((b) => (
                          <li key={b.boss}>
                            {b.boss} ({b.chancePercent}%, {b.min}–{b.max} szt.)
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}
                  {sources.recipes.length > 0 && (
                    <div>
                      <b>⚒️ Crafting:</b>
                      <ul>
                        {sources.recipes.map((r) => (
                          <li key={r.name}>
                            {r.name} (Poz. {r.level}, {r.coins} monet) — {r.ingredients}
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}
                  {sources.drops.length > 0 && (
                    <div>
                      <b>👹 Drop ({sources.drops.length}):</b>
                      <ul>
                        {sources.drops.slice(0, 6).map((d) => (
                          <li key={`${d.monster}-${d.level}`}>
                            {d.monster} ({d.world}, Poz. {d.level}) · {percent(d.chance)}
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}
                  {sources.quests.length > 0 && (
                    <div>
                      <b>📜 Questy:</b>
                      <ul>
                        {sources.quests.map((q) => (
                          <li key={q.title}>
                            {q.title} ×{q.count}
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}
                  {sources.shop === null &&
                    sources.bosses.length === 0 &&
                    sources.recipes.length === 0 &&
                    sources.drops.length === 0 &&
                    sources.quests.length === 0 && (
                      <small>Brak przypisanego źródła w katalogu.</small>
                    )}
                </div>
              )}
            </article>
          );
        })}
      </div>

      {filtered.length > pageSize && (
        <div className="ki-android-atlas-pages">
          <button type="button" disabled={page === 0} onClick={() => setPage((p) => p - 1)}>
            ← Poprzednia
          </button>
          <span>
            Strona {page + 1} / {Math.ceil(filtered.length / pageSize)}
          </span>
          <button
            type="button"
            disabled={(page + 1) * pageSize >= filtered.length}
            onClick={() => setPage((p) => p + 1)}
          >
            Następna →
          </button>
        </div>
      )}
    </section>
  );
}
