import logging
import os
import sys
from logging.handlers import RotatingFileHandler
from pathlib import Path

from src.config.config import settings


def setup_logger(name: str = "ipl_analytics") -> logging.Logger:
    """
    Sets up an enterprise-grade logger with console output and rotating file handlers
    for debug, main application info, and errors.
    
    Args:
        name: Name of the logger, defaults to 'ipl_analytics'.
        
    Returns:
        logging.Logger: Configured logger instance.
    """
    logger = logging.getLogger(name)
    
    # Avoid duplicate handlers if logger is already configured
    if logger.handlers:
        return logger

    # Set base level to debug so we capture all levels, then filter per handler
    logger.setLevel(logging.DEBUG)

    # Ensure logs directory exists
    log_dir = Path(settings.LOGS_DIR)
    log_dir.mkdir(parents=True, exist_ok=True)

    # Formatters
    console_format = logging.Formatter(
        "%(asctime)s - %(name)s - %(levelname)s - %(message)s"
    )
    file_format = logging.Formatter(
        "%(asctime)s - %(name)s - [%(filename)s:%(lineno)d] - %(levelname)s - %(message)s"
    )

    # Max bytes and backup count for rotation
    max_bytes = settings.LOG_ROTATION_SIZE_MB * 1024 * 1024
    backup_count = settings.LOG_BACKUP_COUNT

    # 1. Console Handler (Default level set by configuration, e.g. INFO or DEBUG)
    console_handler = logging.StreamHandler(sys.stdout)
    console_level = getattr(logging, settings.LOG_LEVEL.upper(), logging.INFO)
    console_handler.setLevel(console_level)
    console_handler.setFormatter(console_format)
    logger.addHandler(console_handler)

    # 2. Debug File Handler (Captures everything, DEBUG level)
    debug_handler = RotatingFileHandler(
        log_dir / "debug.log",
        maxBytes=max_bytes,
        backupCount=backup_count,
        encoding="utf-8"
    )
    debug_handler.setLevel(logging.DEBUG)
    debug_handler.setFormatter(file_format)
    logger.addHandler(debug_handler)

    # 3. Main App File Handler (INFO level, general runtime logs)
    app_handler = RotatingFileHandler(
        log_dir / "app.log",
        maxBytes=max_bytes,
        backupCount=backup_count,
        encoding="utf-8"
    )
    app_handler.setLevel(logging.INFO)
    app_handler.setFormatter(file_format)
    logger.addHandler(app_handler)

    # 4. Error File Handler (ERROR and CRITICAL levels)
    error_handler = RotatingFileHandler(
        log_dir / "error.log",
        maxBytes=max_bytes,
        backupCount=backup_count,
        encoding="utf-8"
    )
    error_handler.setLevel(logging.ERROR)
    error_handler.setFormatter(file_format)
    logger.addHandler(error_handler)

    return logger


# Instantiate global project logger
logger = setup_logger()
