import os
from pathlib import Path
from typing import Optional
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """
    Project settings loaded from environment variables and .env file.
    """
    # Environment
    ENV: str = "development"

    # Project Directories
    BASE_DIR: Path = Path(__file__).resolve().parent.parent.parent
    DATA_DIR: Path = BASE_DIR / "data"
    LOGS_DIR: Path = BASE_DIR / "logs"
    MODELS_DIR: Path = BASE_DIR / "models"

    # Database Configuration
    DB_HOST: str = "localhost"
    DB_PORT: int = 5432
    DB_NAME: str = "ipl_analytics"
    DB_USER: str = "postgres"
    DB_PASSWORD: str = "postgres"

    # Logging Configuration
    LOG_LEVEL: str = "INFO"
    LOG_ROTATION_SIZE_MB: int = 10
    LOG_BACKUP_COUNT: int = 5

    # API Configuration
    API_HOST: str = "0.0.0.0"
    API_PORT: int = 8000
    API_DEBUG: bool = False

    # Streamlit Configuration
    STREAMLIT_PORT: int = 8501

    # Database URL helper
    @property
    def database_url(self) -> str:
        """
        Generates connection string for SQLAlchemy / Psycopg2.
        """
        return f"postgresql://{self.DB_USER}:{self.DB_PASSWORD}@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}"

    model_config = SettingsConfigDict(
        env_file=str(Path(__file__).resolve().parent.parent.parent / ".env"),
        env_file_encoding="utf-8",
        extra="ignore",
    )


# Instantiate a global settings object
settings = Settings()
