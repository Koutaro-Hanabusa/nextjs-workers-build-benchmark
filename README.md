# Next.js on Workers: build benchmark

This repository builds one small Next.js app four ways and compares the build time and what each build writes:

| Variant | Build | Writes | Version |
| --- | --- | --- | --- |
| Next.js | `next build` | `.next/` | `next@16.5.2` |
| OpenNext | `opennextjs-cloudflare build` (runs `next build`, then reshapes `.next/`) | `.open-next/` | `@opennextjs/cloudflare@1.21.2`, `wrangler@4.176.0` |
| Vinext | `vite build` (no `next build`) | `dist/`, `.cloudflare/output/` | `vinext@1.4.9`, `@vinext/cloudflare@1.5.1`, `vite@8.4.4` |
| Upwind | `upwind build` (runs `next build` with the adapter on the Adapter API) | `.arkor/` | `upwind@0.6.0`, `@stayingupwind/adapter@0.6.0` |

Nothing is deployed. Plain Next.js is the baseline: OpenNext and Upwind run `next build` inside their own build, and Vinext replaces it.

## Latest result

Measured on 2026-12-19 on Apple M4, macOS 27.0.1, Node v24.20.0, with hyperfine 1.20.0 (1 warmup, 5 runs) by [`scripts/bench.sh`](./scripts/bench.sh). Every run starts with no build output and no build cache.

| Variant | Mean | Min–max | Relative |
| --- | ---: | ---: | ---: |
| Next.js | 1.77 s ± 0.12 | 1.56–1.86 s | 1.00 |
| OpenNext | 6.44 s ± 0.10 | 6.31–6.56 s | 3.65 |
| Vinext | 2.31 s ± 0.04 | 2.25–2.34 s | 1.31 |
| Upwind | 6.95 s ± 0.58 | 6.68–7.99 s | 3.94 |

hyperfine flagged a statistical outlier in the Upwind runs (one run at 7.99 s). The raw measurements are in [`results/hyperfine/`](./results/hyperfine).

Build output, by [`scripts/inspect.mjs`](./scripts/inspect.mjs) ([full report](./results/inspect.md)):

| Variant | Output | Files | Size | Server modules | Server size | Server gzip |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Next.js | `.next/` | 207 | 7186.1 KiB | 121 | 1084.1 KiB | 314.5 KiB |
| OpenNext | `.open-next/` | 1130 | 21336.8 KiB | 4 | 6887.7 KiB | 1740.3 KiB |
| Vinext | `dist/`, `.cloudflare/output/` | 181 | 4018.5 KiB | 159 | 3508.2 KiB | 1266.5 KiB |
| Upwind | `.arkor/` | 58 | 5166.9 KiB | 49 | 4546.6 KiB | 1448.2 KiB |

"Server" is what a Worker uploads: OpenNext's `wrangler deploy --dry-run` output, Vinext's Worker bundle, and the Functions listed in Upwind's `bundle.json`. Next.js has no Worker; its `.next/server` is listed for reference and does not hold `@vercel/og`, which `next start` loads from `node_modules`.

## The app and the conditions

[`shared/app`](./shared/app) is copied into each variant by [`scripts/sync-app.sh`](./scripts/sync-app.sh):

- `/`: a static page
- `/dynamic`: reads `cookies()`
- `/posts/[slug]`, with an `opengraph-image.tsx` and no `generateStaticParams`, so `next/og` is drawn per request and `@vercel/og` ships with the server

Each variant uses the smallest setup its documentation shows:

- **Next.js 16.5.2**: the lowest version `@opennextjs/cloudflare@1.21.2` accepts (`>=16.5.2`), and within Upwind's `>=16.2.0 <17`.
- **Type checking is off** in every `next build` (`typescript.ignoreBuildErrors`), because `vite build` does not type-check.
- **OpenNext** has no incremental cache (`defineCloudflareConfig({})`).
- **Vinext** was set up with `vinext init --platform=cloudflare --cdn-cache=none --data-cache=none --image-optimization=none --no-prerender`. Unlike the other three, it prerenders nothing at build time: it renders `/` and `/dynamic` on request, and reports them as "Unknown" because it cannot tell at build time that `/dynamic` reads `cookies()`.
- **Upwind** runs with its defaults, the adapter set through `adapterPath`.

## Reproduce

The Nix flake provides Node 24.20.0, pnpm 12.6.0 and hyperfine 1.20.0 for arm64 macOS. With direnv, run `direnv allow` once; otherwise enter `nix develop`. Then:

```sh
sh scripts/sync-app.sh
for v in next opennext vinext upwind; do (cd apps/$v && pnpm install --frozen-lockfile); done
sh scripts/bench.sh        # build time; RUNS=10 for more runs
node scripts/inspect.mjs   # build output, after the builds
```
