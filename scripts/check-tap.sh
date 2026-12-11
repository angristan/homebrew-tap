#!/usr/bin/env bash
# Tap the committed HEAD of this repository under a temporary name, then load
# every formula and cask for every OS and architecture. `brew tap` runs the same
# check for users and refuses the whole tap if one file fails.
# Uncommitted changes are not checked.
set -euo pipefail

tap="angristan/tap-check"
root=$(git rev-parse --show-toplevel)

# Homebrew skips formulae and casks that are not trusted on this machine, so
# without this a broken file can pass the check.
export HOMEBREW_NO_REQUIRE_TAP_TRUST=1

brew untap --force "$tap" >/dev/null 2>&1 || true
trap 'brew untap --force "$tap" >/dev/null 2>&1 || true' EXIT

brew tap "$tap" "$root"
brew readall --aliases --os=all --arch=all "$tap"
