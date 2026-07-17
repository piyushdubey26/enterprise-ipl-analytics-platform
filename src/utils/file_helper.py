import csv
import json
from pathlib import Path
from typing import Any, Dict, List, Union
import pandas as pd

from src.utils.exceptions import FileOperationException
from src.utils.logging import logger


class FileHelper:
    """
    Helper utility for performing safe, standardized file operations
    within the IPL Analytics Platform.
    """

    @staticmethod
    def ensure_dir(path: Union[str, Path]) -> Path:
        """
        Ensures a directory exists, creating it and its parents if necessary.
        
        Args:
            path: Directory path.
            
        Returns:
            Path: The validated Path object.
            
        Raises:
            FileOperationException: If the path is not writeable or directory creation fails.
        """
        try:
            p = Path(path)
            p.mkdir(parents=True, exist_ok=True)
            return p
        except Exception as e:
            raise FileOperationException(f"Failed to create directory structure at {path}", str(e))

    @staticmethod
    def read_json(file_path: Union[str, Path]) -> Union[Dict[str, Any], List[Any]]:
        """
        Reads and parses a JSON file.
        
        Args:
            file_path: Path to the JSON file.
            
        Returns:
            parsed JSON content.
            
        Raises:
            FileOperationException: If file not found or invalid JSON format.
        """
        p = Path(file_path)
        if not p.is_file():
            raise FileOperationException(f"JSON file not found: {file_path}")
            
        try:
            with open(p, "r", encoding="utf-8") as f:
                return json.load(f)
        except json.JSONDecodeError as e:
            raise FileOperationException(f"Failed to parse JSON file {file_path}", str(e))
        except Exception as e:
            raise FileOperationException(f"Error reading JSON file {file_path}", str(e))

    @staticmethod
    def write_json(file_path: Union[str, Path], data: Any, indent: int = 4) -> None:
        """
        Writes data to a JSON file.
        
        Args:
            file_path: Path to write the JSON file.
            data: Data to write.
            indent: Indentation level.
            
        Raises:
            FileOperationException: If serialization or writing fails.
        """
        p = Path(file_path)
        FileHelper.ensure_dir(p.parent)
        
        try:
            with open(p, "w", encoding="utf-8") as f:
                json.dump(data, f, indent=indent, ensure_ascii=False)
            logger.debug(f"Successfully wrote JSON to {p}")
        except Exception as e:
            raise FileOperationException(f"Failed to write JSON file {file_path}", str(e))

    @staticmethod
    def read_csv(file_path: Union[str, Path], **kwargs: Any) -> pd.DataFrame:
        """
        Reads a CSV file into a pandas DataFrame.
        
        Args:
            file_path: Path to the CSV file.
            **kwargs: Extra arguments for pandas read_csv.
            
        Returns:
            pd.DataFrame: Loaded dataframe.
            
        Raises:
            FileOperationException: If file not found or load fails.
        """
        p = Path(file_path)
        if not p.is_file():
            raise FileOperationException(f"CSV file not found: {file_path}")
            
        try:
            df = pd.read_csv(p, **kwargs)
            logger.debug(f"Successfully read CSV from {p} with shape {df.shape}")
            return df
        except Exception as e:
            raise FileOperationException(f"Failed to read CSV file {file_path}", str(e))

    @staticmethod
    def write_csv(df: pd.DataFrame, file_path: Union[str, Path], index: bool = False, **kwargs: Any) -> None:
        """
        Writes a pandas DataFrame to a CSV file.
        
        Args:
            df: The pandas DataFrame to write.
            file_path: Path to write the CSV file.
            index: Whether to include the dataframe index.
            **kwargs: Extra arguments for pandas to_csv.
            
        Raises:
            FileOperationException: If writing fails.
        """
        p = Path(file_path)
        FileHelper.ensure_dir(p.parent)
        
        try:
            df.to_csv(p, index=index, **kwargs)
            logger.debug(f"Successfully wrote CSV to {p} with shape {df.shape}")
        except Exception as e:
            raise FileOperationException(f"Failed to write CSV file {file_path}", str(e))

    @staticmethod
    def delete_file(file_path: Union[str, Path]) -> bool:
        """
        Deletes a file if it exists.
        
        Args:
            file_path: Path to the file.
            
        Returns:
            bool: True if file was deleted, False if file did not exist.
            
        Raises:
            FileOperationException: If file deletion fails.
        """
        p = Path(file_path)
        if not p.exists():
            return False
            
        try:
            p.unlink()
            logger.debug(f"Successfully deleted file {p}")
            return True
        except Exception as e:
            raise FileOperationException(f"Failed to delete file {file_path}", str(e))
