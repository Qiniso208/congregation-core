# Congregation Core

A modern, headless API core for church congregation management. 

Built so churches and volunteer developers can stop rebuilding the same data layer from scratch. Churches deserve enterprise-grade software without the enterprise price tag.

## The Problem
Every church needs to track its people, its small groups, and its giving. Most churches either pay exorbitant fees for closed-source ChMS (Church Management Software) or rely on fragile spreadsheets. Developers who want to help their local church are forced to reinvent the wheel every time.

## The Solution
Congregation Core is a standardized, open-source FastAPI backend that handles the heavy lifting:
- **People Directory:** Members, visitors, contact info, and status tracking.
- **Groups:** Ministries, small groups, and teams with many-to-many membership.
- **Attendance:** Per-service tracking, filterable by date and person.
- **Giving:** A secure, transparent ledger to track donations by fund (General, Missions, Building) and aggregate totals.
- **Included Frontend:** A clean, vanilla JS dashboard to prove the API works and give churches a UI out of the box.

## Architecture
- **Backend:** Python / FastAPI (auto-generated OpenAPI docs at `/docs`)
- **Database:** SQLAlchemy + SQLite (PostgreSQL ready)
- **Migrations:** Alembic
- **Frontend:** Vanilla HTML/JS (Zero build steps, instantly deployable)
- **CI:** GitHub Actions (Ruff + Pytest)

## Getting Started

### 1. Backend (API)
```bash
# Clone the repo
git clone https://github.com/Qiniso208/congregation-core.git
cd congregation-core

# Install dependencies
pip install fastapi uvicorn sqlalchemy alembic pytest httpx

# Run database migrations
alembic upgrade head

# Start the server
uvicorn app.main:app --reload


## License
MIT
EOF
