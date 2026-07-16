# Lichess Bot Setup

Everything needed to stand up a [Lichess](https://lichess.org) bot: a fresh BOT
account driven by [lichess-bot](https://github.com/lichess-bot-devs/lichess-bot)
and the [Stockfish](https://stockfishchess.org) engine.

Two of the five steps (creating the account and generating the token) must be
done by a human in a browser. Everything else is automated by the scripts in
this directory.

## Requirements

- Python **3.10+**, `git`, `curl`, `tar` (and `unzip` on Windows/Git Bash)
- Linux, macOS, or Windows (via Git Bash or WSL)

## Step 1 — Create the account (manual)

Register a **brand-new** account at <https://lichess.org/signup>.
It must have **exactly 0 games played** — accounts with any games cannot be
upgraded to BOT, and the upgrade is **irreversible**, so never use your
personal account.

## Step 2 — Generate an API token (manual)

While logged in as the bot account, create a personal access token with
**only** the **"Play games with the bot API"** (`bot:play`) scope selected —
no other scopes are needed. This pre-filled link does it in one click:

> <https://lichess.org/account/oauth/token/create?scopes[]=bot:play&description=lichess-bot>

Copy the token immediately — Lichess shows it only once. Then export it
(the scripts and lichess-bot itself read it from this variable, so the secret
never has to be written to a file):

```sh
export LICHESS_BOT_TOKEN=lip_xxxxxxxxxxxxxxxx
```

> ⚠️ Note: some third-party guides say to select every permission *except*
> "Play games with the bot API". That is backwards — `bot:play` is the one
> scope the bot needs, both to upgrade the account and to play games.

## Step 3 — Install the bot + engine (automated)

```sh
bash setup.sh
```

This clones the official `lichess-bot` repository into `lichess-bot/`
(gitignored), creates a Python virtual environment, installs the
dependencies, downloads the latest stable Stockfish build for your OS/CPU
into `lichess-bot/engines/`, and writes a ready-to-run `config.yml` pointed
at that engine.

Useful flags:

- `bash setup.sh --skip-engine` — skip the Stockfish download (e.g. to use your
  own engine: drop its binary in `lichess-bot/engines/` and set
  `engine.name` in `lichess-bot/config.yml`).
- `STOCKFISH_VERSION=sf_17.1 bash setup.sh` — pin a specific Stockfish release.

## Step 4 — Upgrade the account to BOT (automated, irreversible)

```sh
bash upgrade-to-bot.sh
```

This verifies the token, shows which account it belongs to and how many games
it has played, asks for confirmation, and then calls
`POST https://lichess.org/api/bot/account/upgrade`. After this the account is
permanently a BOT account.

## Step 5 — Run the bot (automated)

```sh
bash run.sh       # arguments are passed through, e.g. bash run.sh -v
```

The bot connects to Lichess and automatically accepts and plays challenges.
Try it by challenging your bot from your own account, or visit
`https://lichess.org/@/<botname>`. Stop it with `Ctrl+C`.

## Tuning

All behaviour (which challenges to accept, time controls, variants,
matchmaking, engine options like `Threads`/`Hash`) lives in
`lichess-bot/config.yml`. Every option is documented inline and in the
[lichess-bot wiki](https://github.com/lichess-bot-devs/lichess-bot/wiki).

## Layout

```
lichess-bot-setup/
├── README.md            this file
├── setup.sh             step 3: install lichess-bot + Stockfish, write config
├── upgrade-to-bot.sh    step 4: one-time BOT account upgrade
├── run.sh               step 5: start the bot
└── lichess-bot/         (created by setup.sh, gitignored) upstream clone,
                         venv, engines/, config.yml
```
