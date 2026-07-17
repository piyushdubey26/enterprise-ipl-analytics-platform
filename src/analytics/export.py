from pathlib import Path
from typing import Any, Dict, Union
import pandas as pd

from src.utils.exceptions import FileOperationException
from src.utils.file_helper import FileHelper
from src.utils.logging import logger


class DataExporter:
    """
    Exports analytical datasets and metrics into multiple production formats
    (CSV, Excel, JSON, Parquet).
    """

    @staticmethod
    def export_to_csv(df: pd.DataFrame, file_path: Union[str, Path], index: bool = False, **kwargs: Any) -> None:
        """
        Exports DataFrame to CSV format.
        """
        try:
            FileHelper.write_csv(df, file_path, index=index, **kwargs)
            logger.info(f"Successfully exported data to CSV: {file_path}")
        except Exception as e:
            raise FileOperationException(f"Failed to export CSV to {file_path}", str(e))

    @staticmethod
    def export_to_excel(df: pd.DataFrame, file_path: Union[str, Path], sheet_name: str = "Sheet1", index: bool = False, **kwargs: Any) -> None:
        """
        Exports DataFrame to Excel (.xlsx) format using openpyxl engine.
        """
        p = Path(file_path)
        FileHelper.ensure_dir(p.parent)
        try:
            df.to_excel(p, sheet_name=sheet_name, index=index, engine="openpyxl", **kwargs)
            logger.info(f"Successfully exported data to Excel: {file_path}")
        except Exception as e:
            raise FileOperationException(f"Failed to export Excel to {file_path}", str(e))

    @staticmethod
    def export_to_json(df: pd.DataFrame, file_path: Union[str, Path], orient: str = "records", indent: int = 4, **kwargs: Any) -> None:
        """
        Exports DataFrame to JSON format.
        """
        p = Path(file_path)
        FileHelper.ensure_dir(p.parent)
        try:
            df.to_json(p, orient=orient, indent=indent, force_ascii=False, **kwargs)
            logger.info(f"Successfully exported data to JSON: {file_path}")
        except Exception as e:
            raise FileOperationException(f"Failed to export JSON to {file_path}", str(e))

    @staticmethod
    def export_to_parquet(df: pd.DataFrame, file_path: Union[str, Path], index: bool = False, **kwargs: Any) -> None:
        """
        Exports DataFrame to Parquet format using pyarrow.
        """
        p = Path(file_path)
        FileHelper.ensure_dir(p.parent)
        try:
            df.to_parquet(p, index=index, engine="pyarrow", **kwargs)
            logger.info(f"Successfully exported data to Parquet: {file_path}")
        except Exception as e:
            raise FileOperationException(f"Failed to export Parquet to {file_path}", str(e))
