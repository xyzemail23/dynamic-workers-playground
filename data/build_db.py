#!/usr/bin/env python3
"""Build agentic_ai.db (SQLite) and the web viewer's data.json from agentic_ai_database.csv."""

import csv
import json
import sqlite3
from pathlib import Path

DATA_DIR = Path(__file__).parent
CSV_PATH = DATA_DIR / "agentic_ai_database.csv"
DB_PATH = DATA_DIR / "agentic_ai.db"
SCHEMA_PATH = DATA_DIR / "schema.sql"
JSON_PATH = DATA_DIR.parent / "public" / "agents" / "data.json"

# Ordered keyword rules mapping fine-grained categories to viewer filter groups.
# First match wins.
GROUP_RULES = [
    ("Coding", ["coding", "code review", "ide", "app-building", "spec-driven",
                "qa testing", "terminal"]),
    ("Harnesses & Fleet Control", ["fleet", "control plane", "harness / sdk",
                                   "agent harness", "computer-control",
                                   "agent manager"]),
    ("Frameworks & Swarms", ["swarm", "multi-agent", "agent framework",
                             "orchestration", "programming framework",
                             "durable execution", "agent platform / models",
                             "platform + framework", "framework + blueprints"]),
    ("Observability & Evals", ["observability", "evals", "guardrails",
                               "security & governance", "simulation"]),
    ("Voice Agents", ["voice", "contact center"]),
    ("Security Agents", ["security"]),
    ("Sales & Support", ["support", "customer", "cx agents", "sales", "gtm",
                         "marketing", "commerce"]),
    ("Vertical Agents", ["legal", "financ", "accounting", "regulatory",
                         "healthcare", "sre", "devops", "data a", "data science",
                         "data agent", "research", "compliance"]),
    ("Infrastructure", ["infrastructure", "gateway", "tooling", "cloud platform",
                        "payments", "marketplace", "sandboxes", "browser"]),
    ("Enterprise Platforms", ["enterprise", "automation", "low-code", "builder",
                              "employee", "workforce", "crm", "workspace",
                              "process", "development platform"]),
    ("Autonomous Agents", ["autonomous agent", "computer-use", "personal",
                           "search", "web agents", "models for coding"]),
    ("Decentralized", ["decentralized"]),
]


def group_of(category: str) -> str:
    c = category.lower()
    for group, keywords in GROUP_RULES:
        if any(k in c for k in keywords):
            return group
    return "Other"


def main() -> None:
    DB_PATH.unlink(missing_ok=True)
    conn = sqlite3.connect(DB_PATH)
    conn.executescript(SCHEMA_PATH.read_text())

    with open(CSV_PATH, newline="", encoding="utf-8") as f:
        rows = [
            (r["company_name"], r["website"], r["category"], r["description"])
            for r in csv.DictReader(f)
        ]

    conn.executemany(
        "INSERT INTO agentic_systems (company_name, website, category, description)"
        " VALUES (?, ?, ?, ?)",
        rows,
    )
    conn.commit()

    count = conn.execute("SELECT COUNT(*) FROM agentic_systems").fetchone()[0]
    categories = conn.execute(
        "SELECT COUNT(DISTINCT category) FROM agentic_systems"
    ).fetchone()[0]
    conn.close()
    print(f"Built {DB_PATH.name}: {count} records across {categories} categories")

    records = [
        {
            "company_name": name,
            "website": website,
            "category": category,
            "description": description,
            "group": group_of(category),
        }
        for name, website, category, description in rows
    ]
    JSON_PATH.parent.mkdir(parents=True, exist_ok=True)
    JSON_PATH.write_text(
        json.dumps({"records": records}, indent=1, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    groups = {}
    for r in records:
        groups[r["group"]] = groups.get(r["group"], 0) + 1
    print(f"Wrote {JSON_PATH.relative_to(DATA_DIR.parent)}")
    for g, n in sorted(groups.items(), key=lambda kv: -kv[1]):
        print(f"  {n:3d}  {g}")


if __name__ == "__main__":
    main()
