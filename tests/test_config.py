from pathlib import Path
from src.config.config import settings
from src.config.constants import IPL_TEAMS, VALID_SEASONS


def test_settings_load():
    """
    Test that settings load and directory paths are resolved correctly.
    """
    assert settings.ENV in ["development", "testing", "production"]
    assert isinstance(settings.BASE_DIR, Path)
    assert settings.DATA_DIR == settings.BASE_DIR / "data"
    assert settings.LOGS_DIR == settings.BASE_DIR / "logs"
    assert settings.MODELS_DIR == settings.BASE_DIR / "models"


def test_database_url_formatting():
    """
    Test that the generated database URL format is correct.
    """
    db_url = settings.database_url
    assert db_url.startswith("postgresql://")
    assert settings.DB_USER in db_url
    assert str(settings.DB_PORT) in db_url
    assert settings.DB_NAME in db_url


def test_constants_validity():
    """
    Test that the constants module contains valid IPL seasons and team names.
    """
    assert "2008" in VALID_SEASONS
    assert "2024" in VALID_SEASONS
    assert "CSK" in IPL_TEAMS
    assert IPL_TEAMS["CSK"] == "Chennai Super Kings"
    assert IPL_TEAMS["MI"] == "Mumbai Indians"
