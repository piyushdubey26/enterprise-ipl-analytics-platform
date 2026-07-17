import urllib.request
from pathlib import Path
from typing import Dict, Tuple
import pandas as pd

from src.config.config import settings
from src.utils.exceptions import ETLException
from src.utils.file_helper import FileHelper
from src.utils.logging import logger

# Public URLs mirroring historical IPL ball-by-ball and matches dataset (e.g., Kaggle IPL dataset mirrors)
DEFAULT_DATASETS = {
    "matches": "https://raw.githubusercontent.com/gauravp2g/IPL-Data-Analysis/master/matches.csv",
    "deliveries": "https://raw.githubusercontent.com/gauravp2g/IPL-Data-Analysis/master/deliveries.csv"
}


class Extractor:
    """
    Extracts raw datasets from the local filesystem or downloads them
    from public repositories if missing.
    """

    def __init__(self, raw_dir: Path = None):
        self.raw_dir = raw_dir or Path(settings.DATA_DIR) / "raw"
        FileHelper.ensure_dir(self.raw_dir)

    def detect_datasets(self) -> Dict[str, Path]:
        """
        Scans raw data directory to detect matches and deliveries CSVs.
        
        Returns:
            Dict[str, Path]: Dict mapping dataset identifier ('matches', 'deliveries') to Path.
        """
        paths = {}
        matches_file = self.raw_dir / "matches.csv"
        deliveries_file = self.raw_dir / "deliveries.csv"

        if matches_file.is_file():
            paths["matches"] = matches_file
        if deliveries_file.is_file():
            paths["deliveries"] = deliveries_file

        return paths

    def download_dataset(self, name: str, url: str) -> Path:
        """
        Downloads a dataset from a remote URL to the local raw directory.
        
        Args:
            name: Name of the dataset (e.g. matches, deliveries).
            url: Remote HTTP URL to download from.
            
        Returns:
            Path: The local path of the downloaded file.
            
        Raises:
            ETLException: If downloading fails.
        """
        target_path = self.raw_dir / f"{name}.csv"
        logger.info(f"Downloading dataset '{name}' from {url} to {target_path}...")
        try:
            # Configure a user-agent to avoid HTTP 403 Forbidden errors
            req = urllib.request.Request(
                url, 
                headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}
            )
            with urllib.request.urlopen(req) as response, open(target_path, "wb") as out_file:
                out_file.write(response.read())
            logger.info(f"Successfully downloaded {name}.csv ({target_path.stat().st_size} bytes)")
            return target_path
        except Exception as e:
            raise ETLException(f"Failed to download dataset '{name}' from {url}", str(e))

    def extract(self, force_download: bool = False) -> Tuple[pd.DataFrame, pd.DataFrame]:
        """
        Extracts datasets, downloading them if missing.
        
        Args:
            force_download: If True, forces redownloading even if files exist.
            
        Returns:
            Tuple[pd.DataFrame, pd.DataFrame]: (matches_df, deliveries_df)
            
        Raises:
            ETLException: If extraction or download fails.
        """
        detected = self.detect_datasets()
        
        # Download missing datasets
        for name, url in DEFAULT_DATASETS.items():
            if name not in detected or force_download:
                try:
                    downloaded_path = self.download_dataset(name, url)
                    detected[name] = downloaded_path
                except ETLException as e:
                    logger.error(f"Extraction download failure: {e.message}")
                    # If we cannot download, check if we have the local file as fallback
                    if name not in detected:
                        raise ETLException(
                            f"Missing required dataset '{name}' and download failed.", e.details
                        )

        # Load CSVs into DataFrames
        try:
            logger.info("Loading extracted raw files into memory...")
            matches_df = FileHelper.read_csv(detected["matches"])
            deliveries_df = FileHelper.read_csv(detected["deliveries"])
            return matches_df, deliveries_df
        except Exception as e:
            raise ETLException("Failed loading raw csv datasets to pandas", str(e))
