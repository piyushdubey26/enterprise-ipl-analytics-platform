from typing import Any, Dict
from src.utils.db_helper import DatabaseHelper
from src.utils.exceptions import IPLException
from src.utils.logging import logger

from src.etl.extract import Extractor
from src.etl.transform import Transformer
from src.etl.validate import Validator
from src.etl.quality import DataQualityAssurer
from src.etl.load import Loader


class ETLPipeline:
    """
    Orchestrates the complete end-to-end ETL workflow:
    Extraction -> Quality Pre-checks -> Transformation -> Schema Validation -> Loading -> Stats Refresh.
    """

    def __init__(self):
        self.extractor = Extractor()
        self.transformer = Transformer()
        self.validator = Validator()
        self.quality_assurer = DataQualityAssurer()
        self.loader = Loader()

    def run(self, force_download: bool = False) -> Dict[str, Any]:
        """
        Executes the ETL pipeline sequence.
        
        Args:
            force_download: If True, redownloads raw files even if present.
            
        Returns:
            Dict[str, Any]: Execution status, row counts, and quality report summary.
        """
        logger.info("Starting IPL Analytics Platform ETL Pipeline execution...")
        status = {"status": "SUCCESS", "error": None}

        try:
            # 1. Extraction
            matches_raw, deliveries_raw = self.extractor.extract(force_download=force_download)
            logger.info(f"Extraction complete: matches={len(matches_raw)}, deliveries={len(deliveries_raw)}")

            # 2. Raw Data Quality Assurer (reports metrics, duplicates, outliers)
            quality_report = self.quality_assurer.verify_quality(matches_raw, deliveries_raw)
            status["quality_report"] = quality_report
            if quality_report["status"] == "WARNING":
                logger.warning("Pipeline proceeding with data quality warning.")

            # 3. Transformation
            matches_clean, deliveries_clean = self.transformer.transform(matches_raw, deliveries_raw)
            logger.info("Transformation and name normalization completed.")

            # 4. Ingestion Validation
            self.validator.validate(matches_clean, deliveries_clean)
            logger.info("Pre-load schema and referential integrity validations passed.")

            # 5. Database Load
            # Get existing loaded match IDs to support incremental loading
            existing_match_ids = self.loader.fetch_existing_match_ids()
            logger.info(f"Found {len(existing_match_ids)} matches already loaded in database.")

            # Seed lookups (countries, cities, venues, teams, players)
            self.loader.load_lookup_tables(matches_clean, deliveries_clean)

            # Load Matches (returns only new match IDs loaded in this run)
            new_match_ids = self.loader.load_matches(matches_clean, existing_match_ids)
            status["loaded_new_matches"] = len(new_match_ids)

            # Load Deliveries (uses COPY command to load only matching deliveries for new matches)
            if new_match_ids:
                self.loader.load_deliveries_bulk(deliveries_clean, new_match_ids)
                status["loaded_new_deliveries"] = len(deliveries_clean[deliveries_clean["match_id"].isin(new_match_ids)])
                
                # 6. Post-load database statistics refresh (stored procedures and triggers)
                logger.info("Refreshing database statistics via stored procedures...")
                # Refresh standing and player statistics for all newly loaded seasons
                seasons_to_refresh = matches_clean[matches_clean["match_id"].isin(new_match_ids)]["season"].unique()
                for season in seasons_to_refresh:
                    logger.info(f"Invoking refresh statistics for season {season}")
                    # CALL stored procedure
                    DatabaseHelper.execute_query(
                        "CALL ipl.sp_refresh_statistics(:season)",
                        {"season": str(season)}
                    )
            else:
                status["loaded_new_deliveries"] = 0
                logger.info("Incremental Load: No new matches found to insert. Skipping deliveries load and statistics refresh.")

            logger.info("ETL Pipeline completed successfully.")
            return status

        except IPLException as ie:
            status["status"] = "FAILED"
            status["error"] = f"{ie.__class__.__name__}: {ie.message}"
            logger.error(f"ETL Pipeline execution failed: {status['error']}")
            return status
        except Exception as e:
            status["status"] = "FAILED"
            status["error"] = f"UnexpectedError: {str(e)}"
            logger.error(f"ETL Pipeline execution encountered an unexpected error: {str(e)}")
            return status


if __name__ == "__main__":
    # Small test wrapper
    pipeline = ETLPipeline()
    result = pipeline.run()
    print("ETL Result:", result)
