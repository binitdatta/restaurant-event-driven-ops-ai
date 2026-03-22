"""
app.py — GlobalBite AI Intelligence Flask Application
Python 3.12 | Flask 3.1 | Anthropic Claude | SQLAlchemy → MySQL
"""
import os
import json
import traceback
from datetime import datetime
from flask import Flask, render_template, request, jsonify, session
from dotenv import load_dotenv

load_dotenv()

from services.db_service import run_query, health_check
from services.llm_service import nl_to_sql, narrate_result

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", "globalbite-dev-secret")


# ════════════════════════════════════════════════════════════
#  UI Routes
# ════════════════════════════════════════════════════════════

@app.route("/")
def landing():
    """Landing page — system overview."""
    db_ok = health_check()
    return render_template("landing.html", db_ok=db_ok)


@app.route("/chat")
def chat():
    """Chat interface — natural language analytics."""
    if "chat_history" not in session:
        session["chat_history"] = []
    return render_template("chat.html", history=session["chat_history"])


@app.route("/chat/clear", methods=["POST"])
def clear_chat():
    session["chat_history"] = []
    return jsonify({"ok": True})


# ════════════════════════════════════════════════════════════
#  Chat API
# ════════════════════════════════════════════════════════════

@app.route("/api/chat", methods=["POST"])
def api_chat():
    """
    Main chat endpoint.

    Flow:
      1. Receive operator question (natural language)
      2. LLM → SQL plan (intent + query + display_mode)
      3. Execute SQL against MySQL via SQLAlchemy
      4. If display_mode == text/metric → LLM narrates result
      5. Return structured response to frontend
    """
    data = request.get_json()
    question = (data.get("question") or "").strip()

    if not question:
        return jsonify({"error": "No question provided"}), 400

    try:
        # Stage 1: NL → SQL
        plan = nl_to_sql(question)

        sql        = plan.get("sql", "")
        intent     = plan.get("intent", "")
        display    = plan.get("display_mode", "table")
        explanation= plan.get("explanation", "")
        followups  = plan.get("followup_suggestions", [])

        # Safety guard — read-only
        sql_upper = sql.upper()
        for forbidden in ("INSERT", "UPDATE", "DELETE", "DROP", "ALTER", "CREATE", "TRUNCATE"):
            if forbidden in sql_upper:
                return jsonify({"error": f"Query contains forbidden operation: {forbidden}"}), 400

        # Stage 2: Execute query
        rows, cols = run_query(sql)

        # Stage 3: Narrate if needed
        narrative = None
        if display in ("text", "metric") or len(rows) <= 3:
            narrative = narrate_result(question, sql, rows, cols)

        # Build response
        response = {
            "question":    question,
            "intent":      intent,
            "sql":         sql,
            "explanation": explanation,
            "display_mode": display if len(rows) > 3 else "metric",
            "columns":     cols,
            "rows":        _serialise_rows(rows),
            "row_count":   len(rows),
            "narrative":   narrative,
            "followups":   followups,
            "timestamp":   datetime.utcnow().isoformat(),
        }

        # Persist to session history (lightweight summary only)
        if "chat_history" not in session:
            session["chat_history"] = []
        session["chat_history"].append({
            "role":    "user",
            "content": question,
            "ts":      datetime.utcnow().isoformat(),
        })
        session["chat_history"].append({
            "role":      "assistant",
            "content":   narrative or f"{len(rows)} rows returned.",
            "intent":    intent,
            "row_count": len(rows),
            "ts":        datetime.utcnow().isoformat(),
        })
        session.modified = True

        return jsonify(response)

    except ValueError as ve:
        return jsonify({"error": str(ve), "detail": "LLM parsing error"}), 422
    except Exception as ex:
        traceback.print_exc()
        return jsonify({"error": str(ex)}), 500


# ════════════════════════════════════════════════════════════
#  Health check
# ════════════════════════════════════════════════════════════

@app.route("/api/health")
def api_health():
    return jsonify({
        "status": "ok" if health_check() else "db_error",
        "db":     health_check(),
        "ts":     datetime.utcnow().isoformat(),
    })


# ════════════════════════════════════════════════════════════
#  Helpers
# ════════════════════════════════════════════════════════════

def _serialise_rows(rows: list[dict]) -> list[dict]:
    """Convert non-JSON-serialisable types (Decimal, datetime, date) to strings."""
    import decimal
    from datetime import date

    clean = []
    for row in rows:
        r = {}
        for k, v in row.items():
            if isinstance(v, decimal.Decimal):
                r[k] = float(v)
            elif isinstance(v, (datetime, date)):
                r[k] = str(v)
            else:
                r[k] = v
        clean.append(r)
    return clean


# ════════════════════════════════════════════════════════════
#  Entry point
# ════════════════════════════════════════════════════════════

if __name__ == "__main__":
    port = int(os.getenv("FLASK_PORT", 5001))
    debug = os.getenv("FLASK_DEBUG", "true").lower() == "true"
    print(f"\n🔥  GlobalBite AI Intelligence")
    print(f"    http://localhost:{port}/\n")
    app.run(host="0.0.0.0", port=port, debug=debug)
