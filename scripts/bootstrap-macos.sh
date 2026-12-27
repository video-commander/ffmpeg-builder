#!/usr/bin/env bash
set -euo pipefail
if ! command -v brew >/dev/null; then
  echo "Homebrew required."; exit 1
fi
# Keeps tools the runner image already has instead of upgrading them. Intel
# runners get no Homebrew bottles, so an upgrade there builds from source
# (yq's pulls in go and pandoc).
export HOMEBREW_NO_INSTALL_UPGRADE=1
brew update
# No ccache: nothing routes the compiler through it, and on Intel runners,
# where Homebrew no longer publishes bottles, it builds llvm, rust and gcc
# from source.
brew install automake autoconf libtool pkg-config cmake ninja nasm yasm git
# Homebrew's meson depends on its newest Python, which Intel runners build from
# source. pipx installs meson on the Python the runner already has.
if command -v pipx >/dev/null; then
  pipx install meson==1.13.1
  if [[ -n "${GITHUB_PATH:-}" ]]; then
    pipx environment --value PIPX_BIN_DIR >> "$GITHUB_PATH"
  fi
else
  brew install meson
fi
brew install yq
