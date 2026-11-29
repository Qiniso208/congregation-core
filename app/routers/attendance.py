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
