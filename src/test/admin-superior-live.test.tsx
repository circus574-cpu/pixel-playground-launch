import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { GodotLive } from "../server/godot/live";
import AdminSuperiorOverview from "../components/admin/AdminSuperiorOverview";

beforeEach(() => {
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
});

afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

describe("GodotLive worldSnapshot", () => {
  it("returns structured live world snapshot and records system broadcasts in feed", () => {
    const live = new GodotLive(() => null);
    live.broadcastSystem("Start testowego bossa na Pyrze");
    const snap = live.worldSnapshot();
    expect(snap.count).toBe(0);
    expect(snap.players).toEqual([]);
    expect(snap.feed.length).toBe(1);
    expect(snap.feed[0]?.kind).toBe("system");
    expect(snap.feed[0]?.text).toContain("Start testowego bossa");
  });
});

describe("AdminSuperiorOverview catalogs and God-View Live window", () => {
  const mockIndex = {
    version: "1.14.42",
    createdAt: "2026-12-03T00:00:00Z",
    packHashes: { "core-c101": "abc", "world-regions": "def" },
    width: 1000,
    height: 500,
    image: "/game/admin/android-superior/planet.webp",
    bosses: [{ id: "pyrrhax", land: "pyra", title: "Pyrrhax", position: [400, 200] }],
    regions: [
      {
        id: "pyra",
        kind: "continent",
        name: "Pyra",
        outline: [
          [100, 100],
          [300, 100],
          [300, 300],
        ],
        label: { x: 200, y: 200 },
        islandPin: null,
      },
    ],
    pendingBosses: [],
  };

  const mockRegion = {
    id: "pyra",
    size: 1024,
    image: "/game/admin/android-superior/pyra.webp",
    procedural: false,
    points: [
      {
        id: "pyrrhax",
        kind: "boss",
        title: "Pyrrhax, Władca Żaru",
        position: [512, 512],
        detail: "Arena wulkaniczna",
        level: 16,
      },
    ],
    roads: [],
    quests: [],
    unmapped: [],
  };

  it("exposes Bossowie, Potwory, and Przedmioty catalogs and opens side-by-side Zobacz Live window", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn((input: RequestInfo | URL) => {
        const url = String(input);
        if (url.includes("/ws/godot/admin/live-world")) {
          return Promise.resolve(
            new Response(
              JSON.stringify({
                serverTime: "2026-12-03T10:00:00Z",
                count: 1,
                byLand: { pyra: 1 },
                players: [
                  {
                    id: "p1",
                    account: "acc-1",
                    nick: "HeroPL",
                    name: "Ignis",
                    race: "legend",
                    level: 14,
                    land: "pyra",
                    x: 520,
                    z: 505,
                    facing: 4,
                    pose: "run",
                    transformed: true,
                    isStaff: false,
                    gmForm: false,
                    gmFly: false,
                    gmBoost: false,
                    visible: true,
                    guildTag: "KI",
                    partyId: null,
                    hp: 400,
                    maxHp: 500,
                    ki: 120,
                    maxKi: 150,
                    power: 2400,
                    lastPosAgeMs: 120,
                  },
                ],
                feed: [],
              }),
              { status: 200, headers: { "Content-Type": "application/json" } },
            ),
          );
        }
        if (url.includes("land=pyra")) {
          return Promise.resolve(
            new Response(JSON.stringify(mockRegion), {
              status: 200,
              headers: { "Content-Type": "application/json" },
            }),
          );
        }
        return Promise.resolve(
          new Response(JSON.stringify(mockIndex), {
            status: 200,
            headers: { "Content-Type": "application/json" },
          }),
        );
      }),
    );

    render(<AdminSuperiorOverview token="test-admin-token" />);

    // Open Bossowie tab
    const bossesTab = await screen.findByRole("button", { name: /Bossowie/i });
    fireEvent.click(bossesTab);
    expect(await screen.findByText(/Ygdrasha/i)).toBeTruthy();

    // Open Potwory tab
    fireEvent.click(screen.getByRole("button", { name: /Potwory/i }));
    expect(await screen.findByText(/Mchowy Szlamak/i)).toBeTruthy();

    // Open Przedmioty tab
    fireEvent.click(screen.getByRole("button", { name: /Przedmioty/i }));
    expect(await screen.findByPlaceholderText(/Szukaj przedmiotu/i)).toBeTruthy();

    // Jump from Bossowie directly to side-by-side Zobacz Live window
    fireEvent.click(screen.getByRole("button", { name: /Bossowie/i }));
    const liveButtons = await screen.findAllByRole("button", { name: /Zobacz Live/i });
    fireEvent.click(liveButtons[liveButtons.length - 1]!);

    await waitFor(() => {
      expect(screen.getByTestId("admin-godot-live-window")).toBeTruthy();
    });
    expect(screen.getAllByText(/Ignis/).length).toBeGreaterThanOrEqual(2);
  }, 15_000);
});
