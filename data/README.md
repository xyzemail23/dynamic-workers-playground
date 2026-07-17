# Agentic AI Systems Database

A curated database of **235 companies and projects** building agentic AI systems —
autonomous agents, multi-agent swarms, and the harnesses/control planes used to
run and govern fleets of agentic workers.

## Files

| File | Purpose |
|------|---------|
| `agentic_ai_database.csv` | Source of truth — one row per company/offering |
| `schema.sql` | SQLite schema for the `agentic_systems` table |
| `build_db.py` | Rebuilds `agentic_ai.db` from the CSV |
| `agentic_ai.db` | Generated SQLite database |

## Schema

Every record contains the three required fields plus a category tag:

| Column | Description |
|--------|-------------|
| `company_name` | Company (with product in parentheses when a company has multiple distinct agentic offerings) |
| `website` | Primary website / product URL |
| `category` | What kind of agentic offering it is |
| `description` | Description of the agentic service provided |

## Coverage

The database spans the full agentic AI landscape:

- **Autonomous coding agents** — Devin (Cognition), OpenAI Codex, Claude Code,
  Google Jules, Factory Droids, OpenHands, GitHub Copilot coding agent, Replit …
- **Agent harnesses** (CLI/IDE tooling that wraps a model in an agentic loop) —
  Claude Code / Claude Agent SDK, Codex CLI, Gemini CLI, Aider, Cline, Roo Code,
  Goose, OpenCode, Open Interpreter …
- **Fleet controllers / control planes for agentic workers** — OpenHands Agent
  Control Plane, Conductor, Terragon, Vibe Kanban, Claude Squad, Omnara,
  Imbue Sculptor, AWS Bedrock AgentCore, CrewAI Agent Control Plane …
- **Multi-agent swarm frameworks** — LangGraph, CrewAI, Swarms AI, Microsoft
  Agent Framework (AutoGen/Semantic Kernel), OpenAI Agents SDK, MetaGPT,
  CAMEL/OWL, elizaOS, ChatDev …
- **Enterprise agent platforms** — Salesforce Agentforce, Microsoft Copilot
  Studio, ServiceNow, SAP Joule, IBM watsonx Orchestrate, UiPath, Glean, Writer …
- **Vertical agents** — customer support (Sierra, Decagon, Fin), sales (11x,
  Artisan, Clay), security (XBOW, Dropzone, 7AI), legal/finance (Harvey, Hebbia,
  Rogo), healthcare (Hippocratic AI, Tennr), SRE (Resolve AI, Cleric, Traversal) …
- **Agent infrastructure** — sandboxes (E2B, Daytona, Runloop), browsers
  (Browserbase, Browser Use, Steel), tools/auth (Composio, Arcade), memory
  (Letta, Zep, Mem0), gateways (LiteLLM, Portkey, OpenRouter) …
- **Observability / eval harnesses** — AgentOps, Langfuse, Arize, Braintrust,
  Galileo, Patronus, W&B Weave …
- **Decentralized agent networks** — Fetch.ai, SingularityNET, Olas, Virtuals …

## Usage

Rebuild the database after editing the CSV:

```bash
python3 data/build_db.py
```

Query examples:

```bash
sqlite3 data/agentic_ai.db "SELECT company_name, website FROM agentic_systems WHERE category LIKE '%swarm%';"
sqlite3 data/agentic_ai.db "SELECT category, COUNT(*) FROM agentic_systems GROUP BY category ORDER BY 2 DESC;"
```

> Curated July 2026. The agentic AI market moves fast — websites, product names,
> and ownership (acquisitions) change frequently; verify before relying on any row.
