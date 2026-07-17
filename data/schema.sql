-- Agentic AI Systems Database
-- One row per company/product offering an agentic AI system, agent swarm
-- platform, or a harness for controlling agentic workers.

CREATE TABLE IF NOT EXISTS agentic_systems (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    company_name TEXT NOT NULL,
    website      TEXT NOT NULL,
    category     TEXT NOT NULL,
    description  TEXT NOT NULL,
    UNIQUE (company_name, website)
);

CREATE INDEX IF NOT EXISTS idx_agentic_systems_category
    ON agentic_systems (category);
