# Contributing to Congregation Core

Thanks for helping. This project exists so churches stop rebuilding the same data layer alone.

## Getting started
1. Fork and clone.
2. `python -m venv .venv && source .venv/bin/activate`
3. `pip install -e ".[dev]"`
4. `alembic upgrade head`
5. `uvicorn app.main:app --reload` → docs at http://localhost:8000/docs

## What we want
- New routers/endpoints (giving, events, volunteers) — open an issue first.
- Frontend clients in any framework — we list community frontends in the README.
- Tests for every endpoint you touch.
- Migrations via Alembic, never hand-edited schema.

## Ground rules
- One feature per PR. Keep it small.
- `ruff check .` and `pytest` must pass.
- Be kind. This is church software; act like it.
