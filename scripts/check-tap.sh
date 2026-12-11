#!/usr/bin/env bash
# Tap the committed HEAD of this repository under a temporary name, then load
# every formula and cask for every OS and architecture. `brew tap` runs the same
# check for users who trust the tap, and refuses the whole tap if one file fails.
# Uncommitted changes are not checked.
set -euo pipefail

tap="angristan/tap-check"
root=$(git rev-parse --show-toplevel)

# Homebrew skips files from untrusted taps, so a broken file would pass unless
# the tap is trusted. Keep the trust list in a temporary directory so this
# check does not change the real one.
brew untap --force "$tap" >/dev/null 2>&1 || true
XDG_CONFIG_HOME=$(mktemp -d)
export XDG_CONFIG_HOME
trap 'brew untap --force "$tap" >/dev/null 2>&1 || true; rm -rf "$XDG_CONFIG_HOME"' EXIT

brew tap "$tap" "$root"
brew trust --tap "$tap"
brew readall --aliases --os=all --arch=all "$tap"
