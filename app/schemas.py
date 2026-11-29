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
