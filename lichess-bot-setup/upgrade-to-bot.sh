#!/usr/bin/env bash
# Step 4 of the Lichess bot setup: upgrade the account to BOT status.
#
# IRREVERSIBLE. The account must have played 0 games. Requires a token with
# the bot:play scope in $LICHESS_BOT_TOKEN (or entered at the prompt).
set -euo pipefail

LICHESS_URL="${LICHESS_URL:-https://lichess.org}"

die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

TOKEN="${LICHESS_BOT_TOKEN:-}"
if [ -z "$TOKEN" ]; then
  read -r -s -p "Paste the bot account's API token (input hidden): " TOKEN
  echo
fi
[ -n "$TOKEN" ] || die "no token provided"

# Look up the account the token belongs to so the user confirms the right one.
account_json="$(curl -fsS -H "Authorization: Bearer $TOKEN" "$LICHESS_URL/api/account")" \
  || die "token check failed — is the token valid and does it have the bot:play scope?"

read -r username games title <<<"$(python3 - "$account_json" <<'EOF'
import json, sys
a = json.loads(sys.argv[1])
print(a.get("username", "?"), a.get("count", {}).get("all", "?"), a.get("title", "none"))
EOF
)"

echo "Account:      $username"
echo "Games played: $games"
echo "Title:        $title"

[ "$title" = "BOT" ] && { echo "This account is already a BOT — nothing to do."; exit 0; }
if [ "$games" != "0" ] && [ "$games" != "?" ]; then
  die "this account has played $games games; only accounts with 0 games can become bots"
fi

echo
echo "Upgrading '$username' to a BOT account is PERMANENT and cannot be undone."
read -r -p "Type the account name to confirm: " confirm
[ "$confirm" = "$username" ] || die "confirmation did not match; aborting"

curl -fsS -X POST -H "Authorization: Bearer $TOKEN" \
  "$LICHESS_URL/api/bot/account/upgrade" >/dev/null \
  || die "upgrade request failed"

echo "Done — $username is now a BOT account. Start it with: bash run.sh"
