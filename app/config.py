from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    database_url: str = "sqlite:///./congregation.db"
    api_title: str = "Congregation Core"
    api_version: str = "0.1.0"

    class Config:
        env_prefix = "CONG_"

settings = Settings()
