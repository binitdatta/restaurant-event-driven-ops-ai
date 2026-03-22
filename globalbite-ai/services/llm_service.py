"""
llm_service.py — Anthropic Claude integration.

Two-stage pipeline:
  Stage 1: NL → SQL  (structured JSON response with intent + query)
  Stage 2: Data → Natural language summary or table recommendation
"""
import os
import json
import re
import anthropic
from dotenv import load_dotenv
from services.db_service import SCHEMA_CONTEXT

load_dotenv()

_client = anthropic.Anthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))
MODEL = "claude-sonnet-4-20250514"

# ── System prompt for SQL generation ────────────────────────
SQL_SYSTEM = f"""You are a senior data analyst for GlobalBite, a global restaurant chain
with 26,000+ locations. You translate operator questions into MySQL SELECT queries.

{SCHEMA_CONTEXT}

Respond ONLY with a JSON object — no markdown fences, no preamble — in this exact shape:
{{
  "intent": "one-line description of what the operator is asking",
  "display_mode": "table" | "text" | "metric",
  "sql": "SELECT ... FROM ... WHERE ... LIMIT ...",
  "explanation": "one sentence explaining the query approach",
  "followup_suggestions": ["suggestion 1", "suggestion 2"]
}}

display_mode rules:
- "table"  → query returns multiple rows with multiple columns (grids, lists, comparisons)
- "metric" → query returns a single aggregate number or a small set of KPI values (≤3 rows, ≤3 cols)
- "text"   → query result needs narrative interpretation (trends, rankings, advice)

SQL rules:
- ALWAYS add LIMIT (default 50, max 200)
- NEVER use INSERT / UPDATE / DELETE / DROP / ALTER / CREATE
- Use backticks for column names that are SQL keywords
- For "today" use CURDATE(), for "this week" use DATE_SUB(CURDATE(), INTERVAL 7 DAY)
- For "this month" use DATE_FORMAT(CURDATE(), '%Y-%m')
- Prefer gb_sales_summary for revenue queries (no PII)
- Use gb_order_events only when customer PII is explicitly requested
"""

# ── System prompt for response narration ────────────────────
NARRATE_SYSTEM = """You are a concise, sharp operations analyst for GlobalBite.
Given a SQL query result, write a crisp 2-4 sentence insight.
Focus on what's notable: highs, lows, outliers, trends.
Use restaurant/operations language. Be direct. No padding.
If the result is empty, say so clearly and suggest why.
Never repeat all the data back — highlight only what matters."""


def nl_to_sql(question: str) -> dict:
    """
    Convert a natural language question to a SQL query plan.
    Returns the parsed JSON dict from the LLM.
    """
    message = _client.messages.create(
        model=MODEL,
        max_tokens=1024,
        system=SQL_SYSTEM,
        messages=[{"role": "user", "content": question}]
    )

    raw = message.content[0].text.strip()

    # Strip any accidental markdown fences
    raw = re.sub(r"^```json\s*", "", raw)
    raw = re.sub(r"^```\s*",     "", raw)
    raw = re.sub(r"\s*```$",     "", raw)

    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        # Best-effort extraction if LLM adds surrounding text
        match = re.search(r'\{.*\}', raw, re.DOTALL)
        if match:
            return json.loads(match.group())
        raise ValueError(f"LLM returned unparseable response: {raw[:300]}")


def narrate_result(question: str, sql: str, rows: list[dict], cols: list[str]) -> str:
    """
    Given query results, ask the LLM to write a natural language insight.
    """
    preview = rows[:20]  # don't send huge payloads
    prompt = f"""Operator question: {question}

SQL executed:
{sql}

Result ({len(rows)} rows returned, showing first {len(preview)}):
{json.dumps(preview, indent=2, default=str)}

Columns: {cols}

Write a concise operational insight."""

    message = _client.messages.create(
        model=MODEL,
        max_tokens=512,
        system=NARRATE_SYSTEM,
        messages=[{"role": "user", "content": prompt}]
    )
    return message.content[0].text.strip()


def generate_followup_context(history: list[dict]) -> list[dict]:
    """Format chat history for multi-turn context (kept lightweight)."""
    return [
        {"role": h["role"], "content": h["content"]}
        for h in history[-6:]  # last 3 exchanges
    ]
