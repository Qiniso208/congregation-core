#!/bin/bash
mkdir -p app/routers tests .github/workflows

cat > pyproject.toml << 'EOF'
[project]
name = "congregation-core"
version = "0.1.0"
description = "Headless API core for church congregation management"
requires-python = ">=3.11"
dependencies = [
    "fastapi>=0.110",
    "uvicorn[standard]>=0.29",
    "sqlalchemy>=2.0",
    "alembic>=1.13",
    "pydantic>=2.6",
    "pydantic-settings>=2.2",
    "psycopg[binary]>=3.1",
]

[project.optional-dependencies]
dev = [
    "pytest>=8.0",
    "httpx>=0.27",
    "ruff>=0.4",
    "mypy>=1.10",
]

[tool.ruff]
line-length = 100
target-version = "py311"

[tool.pytest.ini_options]
testpaths = ["tests"]
EOF

cat > app/__init__.py << 'EOF'
EOF

cat > app/routers/__init__.py << 'EOF'
EOF

cat > app/config.py << 'EOF'
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    database_url: str = "sqlite:///./congregation.db"
    api_title: str = "Congregation Core"
    api_version: str = "0.1.0"

    class Config:
        env_prefix = "CONG_"

settings = Settings()
EOF

cat > app/db.py << 'EOF'
from collections.abc import Generator
from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker
from app.config import settings

connect_args = {"check_same_thread": False} if settings.database_url.startswith("sqlite") else {}
engine = create_engine(settings.database_url, connect_args=connect_args)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)

class Base(DeclarativeBase):
    pass

def get_db() -> Generator[Session, None, None]:
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
EOF

cat > app/models.py << 'EOF'
import uuid
from datetime import date, datetime
from sqlalchemy import Date, DateTime, ForeignKey, String, Table, Column, func
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.db import Base

def _uuid() -> str:
    return str(uuid.uuid4())

person_group = Table(
    "person_group",
    Base.metadata,
    Column("person_id", String, ForeignKey("people.id", ondelete="CASCADE"), primary_key=True),
    Column("group_id", String, ForeignKey("groups.id", ondelete="CASCADE"), primary_key=True),
)

class Person(Base):
    __tablename__ = "people"
    id: Mapped[str] = mapped_column(String, primary_key=True, default=_uuid)
    first_name: Mapped[str] = mapped_column(String(100), nullable=False)
    last_name: Mapped[str] = mapped_column(String(100), nullable=False)
    email: Mapped[str | None] = mapped_column(String(255), unique=True)
    phone: Mapped[str | None] = mapped_column(String(40))
    membership_status: Mapped[str] = mapped_column(String(30), default="visitor")
    joined_on: Mapped[date | None] = mapped_column(Date)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())
    groups: Mapped[list["Group"]] = relationship(secondary=person_group, back_populates="members")
    attendance: Mapped[list["AttendanceRecord"]] = relationship(back_populates="person", cascade="all, delete-orphan")

class Group(Base):
    __tablename__ = "groups"
    id: Mapped[str] = mapped_column(String, primary_key=True, default=_uuid)
    name: Mapped[str] = mapped_column(String(150), nullable=False)
    kind: Mapped[str] = mapped_column(String(50), default="ministry")
    description: Mapped[str | None] = mapped_column(String(1000))
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())
    members: Mapped[list[Person]] = relationship(secondary=person_group, back_populates="groups")

class AttendanceRecord(Base):
    __tablename__ = "attendance"
    id: Mapped[str] = mapped_column(String, primary_key=True, default=_uuid)
    person_id: Mapped[str] = mapped_column(String, ForeignKey("people.id", ondelete="CASCADE"), nullable=False)
    service_date: Mapped[date] = mapped_column(Date, nullable=False)
    event_name: Mapped[str] = mapped_column(String(150), default="service")
    present: Mapped[bool] = mapped_column(default=True)
    person: Mapped[Person] = relationship(back_populates="attendance")
EOF

cat > app/schemas.py << 'EOF'
from datetime import date, datetime
from pydantic import BaseModel, ConfigDict, EmailStr, Field

class PersonBase(BaseModel):
    first_name: str = Field(..., max_length=100)
    last_name: str = Field(..., max_length=100)
    email: EmailStr | None = None
    phone: str | None = None
    membership_status: str = "visitor"
    joined_on: date | None = None

class PersonCreate(PersonBase):
    pass

class PersonUpdate(BaseModel):
    first_name: str | None = None
    last_name: str | None = None
    email: EmailStr | None = None
    phone: str | None = None
    membership_status: str | None = None
    joined_on: date | None = None

class GroupOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    name: str
    kind: str
    description: str | None = None

class PersonOut(PersonBase):
    model_config = ConfigDict(from_attributes=True)
    id: str
    created_at: datetime
    groups: list[GroupOut] = []

class GroupCreate(BaseModel):
    name: str = Field(..., max_length=150)
    kind: str = "ministry"
    description: str | None = None

class AttendanceCreate(BaseModel):
    person_id: str
    service_date: date
    event_name: str = "service"
    present: bool = True

class AttendanceOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    person_id: str
    service_date: date
    event_name: str
    present: bool
EOF

cat > app/deps.py << 'EOF'
# Authentication dependencies reserved for future JWT/API key integration.
EOF

cat > app/routers/people.py << 'EOF'
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.db import get_db
from app.models import Person
from app.schemas import PersonCreate, PersonOut, PersonUpdate

router = APIRouter(prefix="/people", tags=["people"])

@router.get("", response_model=list[PersonOut])
def list_people(db: Session = Depends(get_db), limit: int = 100, offset: int = 0):
    rows = db.scalars(select(Person).order_by(Person.last_name).limit(limit).offset(offset))
    return list(rows)

@router.post("", response_model=PersonOut, status_code=status.HTTP_201_CREATED)
def create_person(payload: PersonCreate, db: Session = Depends(get_db)):
    person = Person(**payload.model_dump())
    db.add(person)
    db.commit()
    db.refresh(person)
    return person

@router.get("/{person_id}", response_model=PersonOut)
def get_person(person_id: str, db: Session = Depends(get_db)):
    person = db.get(Person, person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")
    return person

@router.patch("/{person_id}", response_model=PersonOut)
def update_person(person_id: str, payload: PersonUpdate, db: Session = Depends(get_db)):
    person = db.get(Person, person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(person, field, value)
    db.commit()
    db.refresh(person)
    return person

@router.delete("/{person_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_person(person_id: str, db: Session = Depends(get_db)):
    person = db.get(Person, person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")
    db.delete(person)
    db.commit()
EOF

cat > app/routers/groups.py << 'EOF'
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.db import get_db
from app.models import Group, Person
from app.schemas import GroupCreate, GroupOut

router = APIRouter(prefix="/groups", tags=["groups"])

@router.get("", response_model=list[GroupOut])
def list_groups(db: Session = Depends(get_db)):
    return list(db.scalars(select(Group).order_by(Group.name)))

@router.post("", response_model=GroupOut, status_code=status.HTTP_201_CREATED)
def create_group(payload: GroupCreate, db: Session = Depends(get_db)):
    group = Group(**payload.model_dump())
    db.add(group)
    db.commit()
    db.refresh(group)
    return group

@router.post("/{group_id}/members/{person_id}", response_model=GroupOut)
def add_member(group_id: str, person_id: str, db: Session = Depends(get_db)):
    group = db.get(Group, group_id)
    person = db.get(Person, person_id)
    if not group or not person:
        raise HTTPException(status_code=404, detail="Group or person not found")
    if person not in group.members:
        group.members.append(person)
        db.commit()
    db.refresh(group)
    return group

@router.delete("/{group_id}/members/{person_id}", response_model=GroupOut)
def remove_member(group_id: str, person_id: str, db: Session = Depends(get_db)):
    group = db.get(Group, group_id)
    person = db.get(Person, person_id)
    if not group or not person:
        raise HTTPException(status_code=404, detail="Group or person not found")
    if person in group.members:
        group.members.remove(person)
        db.commit()
    db.refresh(group)
    return group
EOF

cat > app/routers/attendance.py << 'EOF'
from datetime import date
from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.db import get_db
from app.models import AttendanceRecord
from app.schemas import AttendanceCreate, AttendanceOut

router = APIRouter(prefix="/attendance", tags=["attendance"])

@router.get("", response_model=list[AttendanceOut])
def list_attendance(
    db: Session = Depends(get_db),
    service_date: date | None = None,
    person_id: str | None = None,
):
    stmt = select(AttendanceRecord)
    if service_date:
        stmt = stmt.where(AttendanceRecord.service_date == service_date)
    if person_id:
        stmt = stmt.where(AttendanceRecord.person_id == person_id)
    return list(db.scalars(stmt.order_by(AttendanceRecord.service_date.desc())))

@router.post("", response_model=AttendanceOut, status_code=status.HTTP_201_CREATED)
def record_attendance(payload: AttendanceCreate, db: Session = Depends(get_db)):
    record = AttendanceRecord(**payload.model_dump())
    db.add(record)
    db.commit()
    db.refresh(record)
    return record
EOF

cat > app/main.py << 'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.routers import attendance, groups, people

app = FastAPI(title=settings.api_title, version=settings.api_version)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(people.router)
app.include_router(groups.router)
app.include_router(attendance.router)

@app.get("/health", tags=["meta"])
def health():
    return {"status": "ok", "version": settings.api_version}
EOF

cat > alembic.ini << 'EOF'
[alembic]
script_location = alembic
prepend_sys_path = .
EOF

cat > tests/conftest.py << 'EOF'
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.db import Base, get_db
from app.main import app

engine = create_engine("sqlite:///:memory:", connect_args={"check_same_thread": False})
TestingSession = sessionmaker(bind=engine, autoflush=False, autocommit=False)

@pytest.fixture(autouse=True)
def _schema():
    Base.metadata.create_all(engine)
    yield
    Base.metadata.drop_all(engine)

@pytest.fixture
def client():
    def _get_db():
        db = TestingSession()
        try:
            yield db
        finally:
            db.close()
    app.dependency_overrides[get_db] = _get_db
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()
EOF

cat > tests/test_people.py << 'EOF'
def test_create_and_get_person(client):
    r = client.post("/people", json={"first_name": "Ada", "last_name": "Lovelace"})
    assert r.status_code == 201
    pid = r.json()["id"]
    r2 = client.get(f"/people/{pid}")
    assert r2.status_code == 200
    assert r2.json()["last_name"] == "Lovelace"

def test_list_people_paginates(client):
    for i in range(3):
        client.post("/people", json={"first_name": f"P{i}", "last_name": "Test"})
    r = client.get("/people?limit=2")
    assert len(r.json()) == 2
EOF

cat > .github/workflows/ci.yml << 'EOF'
name: CI
on:
  push:
    branches: [main]
  pull_request:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - run: pip install -e ".[dev]"
      - run: ruff check .
      - run: pytest -q
EOF

cat > .gitignore << 'EOF'
__pycache__/
*.py[cod]
*.egg-info/
.venv/
venv/
congregation.db
.pytest_cache/
.ruff_cache/
.env
EOF

cat > README.md << 'EOF'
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
EOF

cat > CONTRIBUTING.md << 'EOF'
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
EOF

git init
git add -A
git commit -m "Initial commit: Congregation Core API scaffold"

echo "Done. Now run:"
echo "git remote add origin https://github.com/YOURNAME/congregation-core.git"
echo "git branch -M main"
echo "git push -u origin main"


