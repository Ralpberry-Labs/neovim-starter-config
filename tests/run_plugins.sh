#!/usr/bin/env sh
# Installs all plugins into a throwaway directory (needs network + git) and
# checks that every plugin loads and is configured. Your real config is untouched.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export XDG_CONFIG_HOME="$TMP/config" XDG_DATA_HOME="$TMP/data" XDG_STATE_HOME="$TMP/state" XDG_CACHE_HOME="$TMP/cache"
cd "$ROOT"
# Skip the interactive install prompt that vim.pack shows on first start.
PATCH="lua local add = vim.pack.add; vim.pack.add = function(s, o) return add(s, vim.tbl_extend('force', o or {}, { confirm = false })) end"
nvim --headless --cmd "set rtp^=$ROOT" --cmd "$PATCH" -u "$ROOT/init.lua" -c "luafile $ROOT/tests/plugins_test.lua"
