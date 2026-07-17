import io
import json
from typing import Any, Dict, List, Union
import pandas as pd
from sqlalchemy.orm import Session
from sqlalchemy import text
from src.utils.exceptions import ValidationException, DatabaseException
from src.utils.logging import logger


class DataImportService:
    """
    Service for importing CSV, Excel, and JSON datasets into PostgreSQL tables
    transactionally, validating schema, verifying duplicates, and rolling back on failure.
    """

    @staticmethod
    def parse_file(file_content: bytes, file_format: str) -> List[Dict[str, Any]]:
        """
        Parses raw bytes from CSV, JSON, or Excel files into a list of dictionaries.
        """
        try:
            if file_format == "csv":
                df = pd.read_csv(io.BytesIO(file_content))
            elif file_format == "json":
                # Check if it's a list or dictionary
                decoded = file_content.decode("utf-8")
                data = json.loads(decoded)
                df = pd.DataFrame(data if isinstance(data, list) else [data])
            elif file_format in ["xlsx", "xls", "excel"]:
                df = pd.read_excel(io.BytesIO(file_content))
            else:
                raise ValidationException(f"Unsupported file format: {file_format}")
            
            # Replace NaNs with None for SQL conversion
            df = df.where(pd.notnull(df), None)
            return df.to_dict(orient="records")
        except Exception as e:
            raise ValidationException(f"Failed to parse import file: {str(e)}")

    @classmethod
    def import_records(
        cls, 
        db: Session, 
        table_name: str, 
        records: List[Dict[str, Any]], 
        unique_keys: List[str],
        schema: str = "ipl"
    ) -> int:
        """
        Imports parsed records into target table. Validates unique constraints
        and rolls back on duplicate detections or SQL errors.
        """
        if not records:
            return 0

        # Duplicate check across input rows
        seen = set()
        for r in records:
            key_val = tuple(r.get(k) for k in unique_keys)
            if key_val in seen:
                raise ValidationException(f"Duplicate records in upload payload for keys {unique_keys}: {key_val}")
            seen.add(key_val)

        try:
            # Query existing records in database to check duplicates
            placeholders = ", ".join([f":{k}" for k in unique_keys])
            select_cols = ", ".join(unique_keys)
            
            # Fetch existing keys from DB
            check_query = f"SELECT {select_cols} FROM {schema}.{table_name}"
            result = db.execute(text(check_query))
            existing_keys = {tuple(row._mapping[k] for k in unique_keys) for row in result.all()}

            # Filter duplicates and check database overlap
            for r in records:
                key_val = tuple(r.get(k) for k in unique_keys)
                if key_val in existing_keys:
                    raise ValidationException(
                        f"Database duplicate constraint violation for key {unique_keys}: {key_val}"
                    )

            # Insert records
            keys = records[0].keys()
            columns = ", ".join(keys)
            vals_placeholders = ", ".join([f":{k}" for k in keys])
            insert_query = f"INSERT INTO {schema}.{table_name} ({columns}) VALUES ({vals_placeholders})"

            db.execute(text(insert_query), records)
            db.commit()
            return len(records)
        except ValidationException:
            db.rollback()
            raise
        except Exception as e:
            db.rollback()
            logger.error(f"Database import failed, transaction rolled back: {str(e)}")
            raise DatabaseException(f"Bulk data import failed: {str(e)}")
