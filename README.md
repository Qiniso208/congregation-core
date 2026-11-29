# Congregation Core

A headless API core for church congregation management. Built so churches stop rebuilding the same data layer from scratch.

## Features
- **People directory** — members, visitors, contact info, status.
- **Groups** — ministries, small groups, teams; many-to-many membership.
- **Attendance** — per-service tracking, filterable by date and person.

## API
OpenAPI docs auto-generated at `/docs` when running locally.

## Getting started
1. `python -m venv .venv && source .venv/bin/activate`
2. `pip install -e ".[dev]"`
3. `uvicorn app.main:app --reload`

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md). We welcome frontends, giving modules, events, and volunteer scheduling.
