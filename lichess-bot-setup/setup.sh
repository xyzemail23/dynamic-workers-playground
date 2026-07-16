#!/usr/bin/env bash
# Step 3 of the Lichess bot setup: install lichess-bot, its dependencies,
# and a Stockfish engine, then generate a ready-to-run config.yml.
#
# Usage:
#   bash setup.sh                          full setup
#   bash setup.sh --skip-engine            skip the Stockfish download
#   STOCKFISH_VERSION=sf_17.1 bash setup.sh   pin a Stockfish release
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOT_DIR="$HERE/lichess-bot"
LICHESS_BOT_REPO="https://github.com/lichess-bot-devs/lichess-bot.git"
STOCKFISH_VERSION="${STOCKFISH_VERSION:-sf_18}"
SKIP_ENGINE=0

for arg in "$@"; do
  case "$arg" in
    --skip-engine) SKIP_ENGINE=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# --- Preflight -------------------------------------------------------------
command -v git  >/dev/null || die "git is required"
command -v curl >/dev/null || die "curl is required"

PYTHON="${PYTHON:-python3}"
command -v "$PYTHON" >/dev/null || die "python3 is required (3.10 or later)"
"$PYTHON" - <<'EOF' || die "lichess-bot requires Python 3.10 or later"
import sys
sys.exit(0 if sys.version_info >= (3, 10) else 1)
EOF

# --- Clone / update lichess-bot --------------------------------------------
if [ -d "$BOT_DIR/.git" ]; then
  info "lichess-bot already cloned; pulling latest"
  git -C "$BOT_DIR" pull --ff-only
else
  info "Cloning lichess-bot into $BOT_DIR"
  git clone --depth 1 "$LICHESS_BOT_REPO" "$BOT_DIR"
fi

# --- Virtual environment + dependencies ------------------------------------
if [ ! -d "$BOT_DIR/venv" ]; then
  info "Creating virtual environment"
  "$PYTHON" -m venv "$BOT_DIR/venv"
fi
VENV_PY="$BOT_DIR/venv/bin/python"
[ -x "$VENV_PY" ] || VENV_PY="$BOT_DIR/venv/Scripts/python.exe"  # Windows venv layout
[ -x "$VENV_PY" ] || die "could not find the venv's python interpreter"

info "Installing Python dependencies"
"$VENV_PY" -m pip install --quiet --upgrade pip
"$VENV_PY" -m pip install --quiet -r "$BOT_DIR/requirements.txt"

# --- Stockfish --------------------------------------------------------------
ENGINE_NAME=""
if [ "$SKIP_ENGINE" -eq 1 ]; then
  info "Skipping engine download (--skip-engine)"
else
  os="$(uname -s)"
  arch="$(uname -m)"
  asset="" archive_ext="tar"
  case "$os" in
    Linux)
      case "$arch" in
        x86_64)
          # Pick the fastest build the CPU supports.
          flags="$(grep -m1 -o 'flags.*' /proc/cpuinfo 2>/dev/null || true)"
          if   grep -q bmi2 <<<"$flags"; then asset="stockfish-ubuntu-x86-64-bmi2"
          elif grep -q avx2 <<<"$flags"; then asset="stockfish-ubuntu-x86-64-avx2"
          elif grep -q sse4_1 <<<"$flags" && grep -q popcnt <<<"$flags"; then
            asset="stockfish-ubuntu-x86-64-sse41-popcnt"
          else asset="stockfish-ubuntu-x86-64"; fi ;;
        aarch64|arm64) asset="stockfish-android-armv8" ;;  # runs on ARM Linux
      esac ;;
    Darwin)
      case "$arch" in
        arm64)  asset="stockfish-macos-m1-apple-silicon" ;;
        x86_64) asset="stockfish-macos-x86-64-avx2" ;;
      esac ;;
    MINGW*|MSYS*|CYGWIN*)
      asset="stockfish-windows-x86-64-avx2"; archive_ext="zip" ;;
  esac
  [ -n "$asset" ] || die "unsupported platform: $os/$arch — download Stockfish manually from
  https://stockfishchess.org/download/ into $BOT_DIR/engines/ and rerun with --skip-engine"

  url="https://github.com/official-stockfish/Stockfish/releases/download/${STOCKFISH_VERSION}/${asset}.${archive_ext}"
  mkdir -p "$BOT_DIR/engines"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT

  info "Downloading Stockfish ${STOCKFISH_VERSION} (${asset})"
  curl -fL --retry 3 -o "$tmp/stockfish.$archive_ext" "$url" \
    || die "download failed: $url"

  if [ "$archive_ext" = "zip" ]; then
    command -v unzip >/dev/null || die "unzip is required to extract $asset.zip"
    unzip -q "$tmp/stockfish.zip" -d "$tmp/extracted"
  else
    mkdir -p "$tmp/extracted"
    tar -xf "$tmp/stockfish.tar" -C "$tmp/extracted"
  fi

  binary="$(find "$tmp/extracted" -type f -name 'stockfish*' ! -name '*.txt' ! -name '*.md' | head -n1)"
  [ -n "$binary" ] || die "could not locate the stockfish binary in the downloaded archive"
  ENGINE_NAME="$(basename "$binary")"
  mv "$binary" "$BOT_DIR/engines/$ENGINE_NAME"
  chmod +x "$BOT_DIR/engines/$ENGINE_NAME"
  info "Installed engine: engines/$ENGINE_NAME"
fi

# --- config.yml --------------------------------------------------------------
if [ -f "$BOT_DIR/config.yml" ]; then
  info "config.yml already exists; leaving it untouched"
  if [ -n "$ENGINE_NAME" ]; then
    info "If you want the new engine, set engine.name to \"$ENGINE_NAME\" in $BOT_DIR/config.yml"
  fi
else
  info "Creating config.yml from config.yml.default"
  cp "$BOT_DIR/config.yml.default" "$BOT_DIR/config.yml"
  if [ -n "$ENGINE_NAME" ]; then
    # Point the config at the engine we just installed.
    sed -i.bak "s|name: \"engine_name\"|name: \"$ENGINE_NAME\"|" "$BOT_DIR/config.yml"
    rm -f "$BOT_DIR/config.yml.bak"
  fi
fi

echo
info "Setup complete."
cat <<'EOF'

Next steps:
  1. Export your bot account's token (created with only the bot:play scope):
       export LICHESS_BOT_TOKEN=lip_xxxxxxxxxxxxxxxx
     (lichess-bot reads this variable, so the token never needs to be
      written into config.yml.)
  2. One-time, irreversible account upgrade:  bash upgrade-to-bot.sh
  3. Start the bot:                           bash run.sh
EOF
