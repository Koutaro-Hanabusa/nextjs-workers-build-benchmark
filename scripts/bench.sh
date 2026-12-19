#!/bin/sh
# Cold build time of the four variants. Every run starts with no build output and no build cache.
set -eu
cd "$(dirname "$0")/.."
sh scripts/sync-app.sh
mkdir -p results/hyperfine
hyperfine --warmup 1 --runs "${RUNS:-5}" \
  --export-json results/hyperfine/build.json \
  --export-markdown results/hyperfine/build.md \
  --prepare 'rm -rf apps/next/.next' \
  -n 'Next.js (next build)' 'cd apps/next && ./node_modules/.bin/next build' \
  --prepare 'rm -rf apps/opennext/.next apps/opennext/.open-next' \
  -n 'OpenNext (opennextjs-cloudflare build)' 'cd apps/opennext && ./node_modules/.bin/opennextjs-cloudflare build' \
  --prepare 'rm -rf apps/vinext/dist apps/vinext/.cloudflare/output apps/vinext/.vinext apps/vinext/node_modules/.vite' \
  -n 'Vinext (vite build)' 'cd apps/vinext && ./node_modules/.bin/vite build' \
  --prepare 'rm -rf apps/upwind/.next apps/upwind/.arkor' \
  -n 'Upwind (upwind build)' 'cd apps/upwind && ./node_modules/.bin/upwind build'
