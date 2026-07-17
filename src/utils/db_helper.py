from contextlib import contextmanager
from typing import Any, Dict, Generator, List, Optional, Union
import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Connection, Engine
from sqlalchemy.exc import SQLAlchemyError

from src.config.config import settings
from src.utils.exceptions import DatabaseException
from src.utils.logging import logger


class DatabaseHelper:
    """
    Helper utility for managing database connections, executing queries,
    and handling database operations for pandas DataFrames.
    """

    _engine: Optional[Engine] = None

    @classmethod
    def get_engine(cls) -> Engine:
        """
        Retrieves or initializes the global thread-safe SQLAlchemy engine.
        
        Returns:
            Engine: SQLAlchemy Engine object.
        """
        if cls._engine is None:
            try:
                db_url = settings.database_url
                # Clean db_url for logging credentials protection
                safe_url = db_url.replace(settings.DB_PASSWORD, "*****")
                logger.info(f"Initializing database engine: {safe_url}")
                
                # pool_pre_ping checks the connection before executing a command
                cls._engine = create_engine(
                    db_url,
                    pool_pre_ping=True,
                    pool_size=10,
                    max_overflow=20,
                    pool_recycle=3600
                )
            except Exception as e:
                raise DatabaseException("Failed to create SQLAlchemy engine", str(e))
        return cls._engine

    @classmethod
    @contextmanager
    def connection_scope(cls) -> Generator[Connection, None, None]:
        """
        Context manager for database connection scoping.
        Handles commits, rollbacks, and connection closing.
        
        Yields:
            Connection: Active database connection.
            
        Raises:
            DatabaseException: If a database transaction error occurs.
        """
        engine = cls.get_engine()
        connection = engine.connect()
        transaction = connection.begin()
        try:
            yield connection
            transaction.commit()
        except Exception as e:
            transaction.rollback()
            logger.error(f"Database transaction error: {str(e)}")
            raise DatabaseException("Transaction failed and was rolled back", str(e))
        finally:
            connection.close()

    @classmethod
    def execute_query(cls, query: str, params: Optional[Dict[str, Any]] = None) -> None:
        """
        Executes a non-returning SQL query (INSERT, UPDATE, DELETE, DDL).
        
        Args:
            query: SQL query string.
            params: Parameters dictionary.
            
        Raises:
            DatabaseException: If execution fails.
        """
        try:
            with cls.connection_scope() as conn:
                conn.execute(text(query), params or {})
                logger.debug(f"Executed query successfully: {query[:50]}...")
        except DatabaseException:
            raise
        except SQLAlchemyError as e:
            raise DatabaseException(f"SQL execution failed: {query[:50]}...", str(e))

    @classmethod
    def read_query_to_df(cls, query: str, params: Optional[Dict[str, Any]] = None) -> pd.DataFrame:
        """
        Executes a SELECT query and returns results in a pandas DataFrame.
        
        Args:
            query: SQL select query string.
            params: Parameters dictionary.
            
        Returns:
            pd.DataFrame: DataFrame containing result set.
            
        Raises:
            DatabaseException: If execution fails.
        """
        try:
            engine = cls.get_engine()
            # pandas read_sql handles the connection itself using the engine
            df = pd.read_sql(text(query), con=engine, params=params or {})
            logger.debug(f"Loaded SQL query to DataFrame with shape {df.shape}")
            return df
        except SQLAlchemyError as e:
            raise DatabaseException(f"Failed to read query to DataFrame", str(e))
        except Exception as e:
            raise DatabaseException(f"Unknown error reading query to DataFrame", str(e))

    @classmethod
    def write_df_to_table(
        cls,
        df: pd.DataFrame,
        table_name: str,
        if_exists: str = "append",
        schema: Optional[str] = None,
        index: bool = False
    ) -> None:
        """
        Saves a pandas DataFrame directly into a database table.
        
        Args:
            df: DataFrame to save.
            table_name: Destination database table.
            if_exists: How to behave if table already exists ('fail', 'replace', 'append').
            schema: Optional database schema.
            index: Whether to write index as a column.
            
        Raises:
            DatabaseException: If dataframe saving fails.
        """
        if not isinstance(df, pd.DataFrame):
            raise DatabaseException("Input must be a valid pandas DataFrame")
            
        try:
            engine = cls.get_engine()
            df.to_sql(
                name=table_name,
                con=engine,
                schema=schema,
                if_exists=if_exists,
                index=index,
                method="multi", # batch inserts for performance
                chunksize=10000
            )
            logger.debug(f"Successfully wrote DataFrame to table {schema or 'public'}.{table_name}")
        except SQLAlchemyError as e:
            raise DatabaseException(f"Failed to write DataFrame to database table {table_name}", str(e))
        except Exception as e:
            raise DatabaseException(f"Unknown error writing DataFrame to database table {table_name}", str(e))
