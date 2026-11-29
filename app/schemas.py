from datetime import date, datetime
from pydantic import BaseModel, Field

class PersonBase(BaseModel):
    first_name: str = Field(..., max_length=100)
    last_name: str = Field(..., max_length=100)
    email: str | None = None
    phone: str | None = None
    membership_status: str = "visitor"
    joined_on: date | None = None

class PersonCreate(PersonBase):
    pass

class PersonUpdate(BaseModel):
    first_name: str | None = None
    last_name: str | None = None
    email: str | None = None
    phone: str | None = None
    membership_status: str | None = None
    joined_on: date | None = None

class GroupOut(BaseModel):
    id: str
    name: str
    kind: str
    description: str | None = None

    class Config:
        orm_mode = True

class PersonOut(PersonBase):
    id: str
    created_at: datetime
    groups: list[GroupOut] = []

    class Config:
        orm_mode = True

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
    id: str
    person_id: str
    service_date: date
    event_name: str
    present: bool

    class Config:
        orm_mode = True

class DonationCreate(BaseModel):
    person_id: str
    amount: float = Field(..., gt=0)
    fund: str = "General"
    date: date
    transaction_id: str | None = None

class DonationOut(BaseModel):
    id: str
    person_id: str
    amount: float
    fund: str
    date: date
    transaction_id: str | None = None

    class Config:
        orm_mode = True

class GivingSummary(BaseModel):
    total: float
    count: int
