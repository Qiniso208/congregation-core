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

    id: Mapped[str] = mapped_column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    first_name: Mapped[str] = mapped_column(String(100), nullable=False)
    last_name: Mapped[str] = mapped_column(String(100), nullable=False)
    email: Mapped[str | None] = mapped_column(String(255), unique=True)
    phone: Mapped[str | None] = mapped_column(String(40))
    membership_status: Mapped[str] = mapped_column(String(30), default="visitor")
    joined_on: Mapped[date | None] = mapped_column(Date)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    groups: Mapped[list["Group"]] = relationship(
        secondary=person_group, back_populates="members"
    )
    attendance: Mapped[list["AttendanceRecord"]] = relationship(
        back_populates="person", cascade="all, delete-orphan"
    )
    donations: Mapped[list["Donation"]] = relationship(
        back_populates="person", cascade="all, delete-orphan"
    )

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

class Donation(Base):
    __tablename__ = "donations"
    
    id: Mapped[str] = mapped_column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    person_id: Mapped[str] = mapped_column(String, ForeignKey("people.id", ondelete="CASCADE"), nullable=False)
    amount: Mapped[float] = mapped_column(nullable=False)
    fund: Mapped[str] = mapped_column(String(100), default="General")
    date: Mapped[date] = mapped_column(Date, nullable=False)
    transaction_id: Mapped[str | None] = mapped_column(String(100))
    
    person: Mapped["Person"] = relationship(back_populates="donations")

# Add the relationship to the Person model using sed
