#!/usr/bin/env sh
# Runs the headless smoke test against this repo without touching your real config.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$ROOT"
XDG_CONFIG_HOME="$TMP/config" XDG_DATA_HOME="$TMP/data" XDG_STATE_HOME="$TMP/state" \
XDG_CACHE_HOME="$TMP/cache" NVIM_STARTER_SKIP_PLUGINS=1 \
  nvim --headless --cmd "set rtp^=$ROOT" -u "$ROOT/init.lua" -c "luafile $ROOT/tests/smoke_test.lua"
