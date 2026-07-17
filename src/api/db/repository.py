from typing import Any, Dict, List, Optional, Type
from sqlalchemy import text
from sqlalchemy.orm import Session
from sqlalchemy.exc import SQLAlchemyError
from src.utils.exceptions import DatabaseException
from src.utils.logging import logger


class BaseRepository:
    """
    Standard Base Repository implementing the repository pattern for
    database operations, transactions, and rollback handling.
    """

    def __init__(self, db: Session):
        self.db = db

    def execute_raw(self, sql_query: str, params: Optional[Dict[str, Any]] = None) -> List[Dict[str, Any]]:
        """
        Executes a raw SQL SELECT query and returns a list of dictionaries.
        """
        try:
            result = self.db.execute(text(sql_query), params or {})
            # Convert to dict list
            return [dict(row._mapping) for row in result.all()]
        except SQLAlchemyError as e:
            logger.error(f"SQL execution error in repository: {str(e)}")
            raise DatabaseException("Database read query execution failed", str(e))

    def execute_write(self, sql_query: str, params: Optional[Dict[str, Any]] = None) -> int:
        """
        Executes a write query (INSERT, UPDATE, DELETE) and returns rowcount.
        """
        try:
            result = self.db.execute(text(sql_query), params or {})
            self.db.commit()
            return result.rowcount
        except SQLAlchemyError as e:
            self.db.rollback()
            logger.error(f"SQL write transaction failed, rolled back: {str(e)}")
            raise DatabaseException("Database write operation failed and was rolled back", str(e))

    def bulk_insert(self, table_name: str, records: List[Dict[str, Any]], schema: str = "ipl") -> None:
        """
        Performs high-performance bulk insert with rollback protection on failure.
        """
        if not records:
            return

        keys = records[0].keys()
        columns = ", ".join(keys)
        placeholders = ", ".join([f":{k}" for k in keys])
        query = f"INSERT INTO {schema}.{table_name} ({columns}) VALUES ({placeholders})"

        try:
            self.db.execute(text(query), records)
            self.db.commit()
            logger.info(f"Successfully bulk inserted {len(records)} records into {schema}.{table_name}")
        except SQLAlchemyError as e:
            self.db.rollback()
            logger.error(f"Bulk insert failed for {schema}.{table_name}, rolling back: {str(e)}")
            raise DatabaseException(f"Bulk insert into {table_name} failed and was rolled back", str(e))
