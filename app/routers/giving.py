from fastapi import APIRouter, Depends, status
from sqlalchemy import select, func
from sqlalchemy.orm import Session
from app.db import get_db
from app.models import Donation
from app.schemas import DonationCreate, DonationOut, GivingSummary

router = APIRouter(prefix="/giving", tags=["giving"])

@router.get("", response_model=list[DonationOut])
def list_donations(db: Session = Depends(get_db)):
    return list(db.scalars(select(Donation).order_by(Donation.date.desc())))

@router.post("", response_model=DonationOut, status_code=status.HTTP_201_CREATED)
def record_donation(payload: DonationCreate, db: Session = Depends(get_db)):
    donation = Donation(**payload.dict())
    db.add(donation)
    db.commit()
    db.refresh(donation)
    return donation

@router.get("/summary", response_model=GivingSummary)
def get_summary(db: Session = Depends(get_db)):
    stmt = select(func.sum(Donation.amount), func.count(Donation.id))
    total, count = db.execute(stmt).one()
    return GivingSummary(total=total or 0.0, count=count or 0)
