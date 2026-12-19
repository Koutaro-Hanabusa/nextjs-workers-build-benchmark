#!/bin/sh
# Copies the one shared app into every variant, so the four builds compile the same source.
set -eu
cd "$(dirname "$0")/.."
for v in next opennext vinext upwind; do
  rm -rf "apps/$v/app"
  cp -R shared/app "apps/$v/app"
done
