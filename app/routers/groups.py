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
