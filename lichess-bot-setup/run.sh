#!/usr/bin/env bash
# Step 5 of the Lichess bot setup: start the bot.
# Extra arguments are passed straight to lichess-bot (e.g. bash run.sh -v).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOT_DIR="$HERE/lichess-bot"

die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

[ -d "$BOT_DIR" ] || die "lichess-bot is not installed yet — run setup.sh first"
VENV_PY="$BOT_DIR/venv/bin/python"
[ -x "$VENV_PY" ] || VENV_PY="$BOT_DIR/venv/Scripts/python.exe"
[ -x "$VENV_PY" ] || die "virtual environment missing — run setup.sh first"

if [ -z "${LICHESS_BOT_TOKEN:-}" ] && grep -q 'token: "xxx' "$BOT_DIR/config.yml" 2>/dev/null; then
  die 'no token configured — export LICHESS_BOT_TOKEN or set token: in lichess-bot/config.yml'
fi

cd "$BOT_DIR"
exec "$VENV_PY" lichess-bot.py "$@"
