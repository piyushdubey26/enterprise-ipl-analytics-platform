from typing import Generator
from sqlalchemy.orm import sessionmaker, Session
from src.utils.db_helper import DatabaseHelper

# Create SessionLocal class using sessionmaker
engine = DatabaseHelper.get_engine()
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def get_db() -> Generator[Session, None, None]:
    """
    FastAPI dependency that yields a database session and ensures it is closed.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
