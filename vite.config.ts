import { existsSync } from "node:fs";
import { resolve, sep } from "node:path";
import { Readable } from "node:stream";
import { pipeline } from "node:stream/promises";
import type { IncomingMessage, ServerResponse } from "node:http";
import type { Plugin } from "vite";
import { defineConfig } from "@lovable.dev/vite-tanstack-config";

const liveAssets = "https://kilegends.pl";

function studioAssets(): Plugin {
  const attach = (server: {
    config: { root: string; publicDir: string };
    middlewares: {
      use(handler: (req: IncomingMessage, res: ServerResponse, next: () => void) => void): unknown;
    };
  }) => {
    const publicRoot = resolve(server.config.root, server.config.publicDir);
    server.middlewares.use((req, res, next) => {
      const reqPath = req.url?.split("?", 1)[0];
      if ((req.method === "GET" || req.method === "HEAD") && reqPath === "/ws/godot/status") {
        const body = JSON.stringify({
          ok: true,
          serverTime: new Date().toISOString(),
          maintenance: false,
          message: "",
          canEnter: true,
          canPreview: true,
          activeVersion: "1.14.46",
          minClientCode: 1,
          online: 0,
        });
        res.statusCode = 200;
        res.setHeader("content-type", "application/json; charset=utf-8");
        res.setHeader("cache-control", "no-store");
        return res.end(req.method === "HEAD" ? undefined : body);
      }
      if ((req.method !== "GET" && req.method !== "HEAD") || !req.url?.startsWith("/game/")) {
        return next();
      }
      const path = req.url.split("?", 1)[0]!;
      let decoded: string;
      try {
        decoded = decodeURIComponent(path);
      } catch {
        res.statusCode = 400;
        return res.end();
      }
      // Only public static game files; no redirects, sessions or project secrets.
      if (
        decoded.split("/").some((part) => part === ".." || part === ".") ||
        /[\\%\x00-\x1f]/.test(decoded) ||
        !/\.(?:webp|avif|png|jpe?g|gif|svg|ico|json|mp3|wav|ogg|webm|mp4|woff2?|ttf|bin|glb|gltf|wasm|txt|md|zip)$/i.test(
          decoded,
        )
      )
        return next();
      const local = resolve(publicRoot, "." + decoded);
      if (!local.startsWith(publicRoot + sep) || existsSync(local)) return next();

      void (async () => {
        try {
          const headers = new Headers();
          if (req.headers.range) headers.set("range", req.headers.range);
          const upstream = await fetch(liveAssets + path, {
            method: req.method,
            headers,
            redirect: "manual",
            signal: AbortSignal.timeout(20000),
          });
          const mime = upstream.headers.get("content-type") ?? "";
          if (upstream.status === 416) {
            const range = upstream.headers.get("content-range");
            if (range) res.setHeader("content-range", range);
            await upstream.body?.cancel();
            res.statusCode = 416;
            return res.end();
          }
          if (!upstream.ok || mime.startsWith("text/html") || !mime) {
            await upstream.body?.cancel();
            res.statusCode = upstream.status >= 500 ? 502 : 404;
            return res.end();
          }
          res.statusCode = upstream.status;
          for (const name of ["content-type", "content-range", "accept-ranges"]) {
            const value = upstream.headers.get(name);
            if (value) res.setHeader(name, value);
          }
          res.setHeader("cache-control", "no-cache");
          res.setHeader("x-content-type-options", "nosniff");
          res.setHeader("content-security-policy", "default-src 'none'; sandbox");
          if (!upstream.body || req.method === "HEAD") return res.end();
          await pipeline(
            Readable.fromWeb(upstream.body as Parameters<typeof Readable.fromWeb>[0]),
            res,
          );
        } catch {
          if (res.headersSent) res.destroy();
          else {
            res.statusCode = 502;
            res.end();
          }
        }
      })();
    });
  };
  return { name: "ki-studio-assets", configureServer: attach, configurePreviewServer: attach };
}

export default defineConfig({
  plugins: [studioAssets()],
  vite: {
    server: {
      host: "0.0.0.0",
      port: Number(process.env["PORT"] || 3000),
      allowedHosts: true,
      hmr: process.env["DISABLE_HMR"] !== "true",
    },
  },
  tanstackStart: { server: { entry: "server" } },
});
