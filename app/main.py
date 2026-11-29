from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.routers import attendance, groups, people, giving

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
app.include_router(giving.router)

@app.get("/health", tags=["meta"])
def health():
    return {"status": "ok", "version": settings.api_version}
