import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import {
  Outlet,
  Link,
  createRootRouteWithContext,
  useRouter,
  HeadContent,
  Scripts,
  type ErrorComponentProps,
} from "@tanstack/react-router";
import { useEffect, type ReactNode } from "react";

import { installStaleChunkReload, isStaleChunkError, reloadForFreshBuild } from "../lib/staleChunk";

import appCss from "../styles.css?url";

function NotFoundComponent() {
  return (
    <div className="flex min-h-screen items-center justify-center bg-[#070c14] px-4 text-[#f5efe0]">
      <div className="max-w-md text-center">
        <h1 className="text-7xl font-bold text-[#f5c451]">404</h1>
        <h2 className="mt-4 text-xl font-semibold">Nie znaleziono strony · Page not found</h2>
        <p className="mt-2 text-sm text-[#b8c6d4]">
          Szukana strona nie istnieje lub została przeniesiona.
        </p>
        <div className="mt-6">
          <Link
            to="/"
            className="inline-flex items-center justify-center rounded-md bg-[#f5c451] px-5 py-2.5 text-sm font-bold text-[#140c04] transition-opacity hover:opacity-90"
          >
            Wróć na stronę główną
          </Link>
        </div>
      </div>
    </div>
  );
}

function ErrorComponent({ error, reset }: ErrorComponentProps) {
  console.error(error);
  const router = useRouter();
  const stale = isStaleChunkError(error);
  useEffect(() => {
    if (stale) reloadForFreshBuild();
  }, [stale]);

  return (
    <div className="flex min-h-screen items-center justify-center bg-[#070c14] px-4 text-[#f5efe0]">
      <div className="max-w-md text-center">
        <h1 className="text-xl font-semibold tracking-tight text-[#f5c451]">
          Strona nie wczytała się poprawnie
        </h1>
        <p className="mt-2 text-sm text-[#b8c6d4]">
          Wystąpił chwilowy błąd. Odśwież stronę lub wróć na stronę główną Ki Legends.
        </p>
        <div className="mt-6 flex flex-wrap justify-center gap-2">
          <button
            onClick={() => {
              if (stale) {
                window.location.reload();
                return;
              }
              router.invalidate();
              reset();
            }}
            className="inline-flex items-center justify-center rounded-md bg-[#f5c451] px-4 py-2 text-sm font-bold text-[#140c04] transition-opacity hover:opacity-90"
          >
            Spróbuj ponownie
          </button>
          <a
            href="/"
            className="inline-flex items-center justify-center rounded-md border border-[#3a4e63] bg-[#0e1724] px-4 py-2 text-sm font-medium text-[#f5efe0] transition-colors hover:bg-[#172538]"
          >
            Strona główna
          </a>
        </div>
      </div>
    </div>
  );
}

export const Route = createRootRouteWithContext<{ queryClient: QueryClient }>()({
  head: () => ({
    meta: [
      { charSet: "utf-8" },
      { name: "viewport", content: "width=device-width, initial-scale=1, viewport-fit=cover" },
      { title: "Ki Legends" },
      { name: "description", content: "Ki Legends — Anime Action RPG (Android & Prototyp Beta)" },
      { name: "author", content: "Ki Legends" },
      { property: "og:title", content: "Ki Legends" },
      {
        property: "og:description",
        content: "Ki Legends — Anime Action RPG (Android & Prototyp Beta)",
      },
      { property: "og:image", content: "/game/assets/brand/key-art.webp" },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
    links: [
      {
        rel: "stylesheet",
        href: appCss,
      },
      { rel: "icon", href: "/ki-favicon.svg?v=20261029", type: "image/svg+xml" },
    ],
  }),
  shellComponent: RootShell,
  component: RootComponent,
  notFoundComponent: NotFoundComponent,
  errorComponent: ErrorComponent,
});

function RootShell({ children }: { children: ReactNode }) {
  return (
    <html lang="pl">
      <head>
        <HeadContent />
      </head>
      <body>
        {children}
        <Scripts />
      </body>
    </html>
  );
}

function RootComponent() {
  const { queryClient } = Route.useRouteContext();
  useEffect(() => installStaleChunkReload(), []);
  useEffect(() => {
    if (new URLSearchParams(window.location.search).get("ki-world-v1") !== "1") {
      document.documentElement.dataset["kiWorldV2"] = "1";
    } else {
      delete document.documentElement.dataset["kiWorldV2"];
    }
  }, []);

  return (
    <QueryClientProvider client={queryClient}>
      {/* Required: nested routes render here. Removing <Outlet /> breaks all child routes. */}
      <Outlet />
    </QueryClientProvider>
  );
}
