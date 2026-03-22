# GlobalBite AI Intelligence — PyCharm Setup Guide

## Prerequisites
- Python 3.12 installed (`python3 --version`)
- MySQL 8 running with `globalbite_ops` database seeded
- Spring Boot GlobalBite app running on port 7081
- Anthropic API key (get one at console.anthropic.com)

---

## Step 1 — Open the project in PyCharm

1. Open **PyCharm**
2. Click **File → Open…**
3. Navigate to the `globalbite-ai/` folder and click **Open**
4. PyCharm will detect it as a Python project

---

## Step 2 — Create a virtual environment (.venv)

### Option A: Via PyCharm UI (recommended)

1. Go to **PyCharm → Settings** (⌘, on Mac)
2. Navigate to **Project: globalbite-ai → Python Interpreter**
3. Click the gear icon ⚙ → **Add Interpreter → Add Local Interpreter**
4. Select **Virtualenv Environment**
5. Set:
   - **Location**: `<project-root>/.venv`
   - **Base interpreter**: Python 3.12
6. Click **OK**

PyCharm will create `.venv/` automatically.

### Option B: Via Terminal (inside PyCharm)

Open the Terminal tab at the bottom of PyCharm and run:

```bash
cd /path/to/globalbite-ai

# Create the venv
python3.12 -m venv .venv

# Activate it
source .venv/bin/activate

# Confirm Python version
python --version   # should print Python 3.12.x
```

---

## Step 3 — Install dependencies

In the PyCharm Terminal (with `.venv` activated):

```bash
pip install -r requirements.txt
```

You should see all packages install:
- flask 3.1.0
- anthropic 0.49.0
- sqlalchemy 2.0.40
- pymysql 1.1.1
- python-dotenv 1.0.1
- cryptography 44.0.2

---

## Step 4 — Configure your .env file

Open `.env` in PyCharm and fill in your values:

```env
# Anthropic — get key at console.anthropic.com
ANTHROPIC_API_KEY=sk-ant-api03-...your-key-here...

# MySQL — same credentials as your Spring Boot app
DB_HOST=localhost
DB_PORT=3306
DB_NAME=globalbite_ops
DB_USER=root
DB_PASSWORD=root        # ← change to your actual password

# Flask
FLASK_SECRET_KEY=globalbite-ai-secret-change-in-prod
FLASK_DEBUG=true
FLASK_PORT=5001
```

**Important**: `.env` is already in `.gitignore`. Never commit your API key.

---

## Step 5 — Create a Run Configuration in PyCharm

1. Click the **Run** dropdown at the top right → **Edit Configurations…**
2. Click **+** → **Python**
3. Fill in:
   - **Name**: `GlobalBite AI`
   - **Script path**: `<project-root>/app.py`
   - **Python interpreter**: the `.venv` you just created
   - **Working directory**: `<project-root>/`
4. Click **OK**

---

## Step 6 — Run the app

### Via PyCharm Run button
Click the green ▶ button (or press Shift+F10)

### Via Terminal
```bash
source .venv/bin/activate
python app.py
```

You should see:

```
🔥  GlobalBite AI Intelligence
    http://localhost:5001/
```

---

## Step 7 — Open in browser

| URL | Page |
|-----|------|
| http://localhost:5001/ | Landing page / Architecture overview |
| http://localhost:5001/chat | AI Analyst chat interface |
| http://localhost:5001/api/health | JSON health check |

---

## Verify everything is connected

Visit http://localhost:5001/api/health — you should see:

```json
{
  "status": "ok",
  "db": true,
  "ts": "2026-03-21T..."
}
```

If `db: false`, check your MySQL credentials in `.env`.

---

## Troubleshooting

**`ModuleNotFoundError: No module named 'flask'`**
→ The wrong Python interpreter is selected. Make sure PyCharm is using `.venv`.

**`Access denied for user 'root'@'localhost'`**
→ Check `DB_PASSWORD` in `.env` matches your MySQL root password.

**`anthropic.AuthenticationError`**
→ Check `ANTHROPIC_API_KEY` in `.env`. Must start with `sk-ant-`.

**Port 5001 already in use**
→ Change `FLASK_PORT=5002` in `.env` and restart.

**`pymysql.err.OperationalError: (2003, "Can't connect to MySQL server")`**
→ Confirm MySQL is running: `brew services list | grep mysql`

---

## Architecture decision — why SQLAlchemy over REST API

The Flask app connects **directly and read-only** to the same MySQL database that Spring Boot writes to. This is better than calling the Spring Boot REST API because:

1. **Richer queries** — JOINs, aggregations, window functions are trivial in SQL but need multiple REST round-trips
2. **Claude generates SQL directly** — the LLM understands the schema and writes precise queries without mapping to API endpoints
3. **No auth complexity** — no JWT tokens, no CORS, no API versioning
4. **Performance** — one DB round-trip vs. multiple HTTP hops
5. **Spring Boot stays the write layer** — zero risk of Flask corrupting data (read-only connection)

Spring Boot owns all writes (via RabbitMQ consumers). Flask is the analytics lens.

## Running the app in production

Yes, Gunicorn is the right choice for serving Flask in any non-dev context. Here's exactly what to do:

**1. Add Gunicorn to requirements.txt**

Open `requirements.txt` and add one line:

```
flask==3.1.0
anthropic==0.49.0
sqlalchemy==2.0.40
pymysql==1.1.1
python-dotenv==1.0.1
cryptography==44.0.2
gunicorn==23.0.0
```

**2. Install it**

```bash
source .venv/bin/activate
pip install gunicorn==23.0.0
```

**3. Run with Gunicorn**

```bash
# From inside the globalbite-ai/ directory, with .venv activated:
gunicorn --workers 4 --bind 0.0.0.0:5001 --timeout 120 app:app
```

That's it — the app will be served at `http://localhost:5001`.

---

**What each flag means:**

| Flag | Value | Why |
|---|---|---|
| `--workers 4` | 4 processes | Rule of thumb: 2× CPU cores + 1. Good for a 2-core Mac. |
| `--bind` | `0.0.0.0:5001` | Listen on all interfaces, same port as before |
| `--timeout 120` | 120 seconds | Claude API calls can take a few seconds — prevents Gunicorn killing the worker mid-request |
| `app:app` | module:object | `app.py` file, `app = Flask(...)` object |

---

**4. Nicer — add a `gunicorn.conf.py` file** in the project root:

```python
# gunicorn.conf.py
bind        = "0.0.0.0:5001"
workers     = 4
timeout     = 120
loglevel    = "info"
accesslog   = "-"   # stdout
errorlog    = "-"   # stdout
reload      = True  # auto-reload on code changes (dev only — remove in prod)
```

Then just run:

```bash
gunicorn -c gunicorn.conf.py app:app
```

---

**5. PyCharm Run Configuration for Gunicorn**

If you want to run it via the PyCharm ▶ button instead of the terminal:

1. **Run → Edit Configurations → +** → **Python**
2. Fill in:
   - **Name**: `GlobalBite AI (Gunicorn)`
   - **Module name**: `gunicorn` ← switch from Script to Module
   - **Parameters**: `-c gunicorn.conf.py app:app`
   - **Working directory**: your `globalbite-ai/` folder
   - **Interpreter**: your `.venv`

---

**One important note on Flask sessions with multiple workers**

The chat history currently uses Flask's default cookie-based session, which works fine with multiple Gunicorn workers because the session is stored client-side. No extra configuration needed for that.

However, if you ever switch to server-side sessions (`flask-session`), you'd need Redis or a shared store — otherwise each worker has its own memory and sessions break across requests. For now you're fine.
