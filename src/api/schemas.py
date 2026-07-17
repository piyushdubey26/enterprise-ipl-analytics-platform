from datetime import date
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, EmailStr, Field


# ==========================================
# Authentication Schemas
# ==========================================
class UserRegisterSchema(BaseModel):
    username: str = Field(..., min_length=3, max_length=50)
    email: EmailStr
    password: str = Field(..., min_length=6)
    role: str = Field("Read Only User", description="Admin, Analyst, Team Manager, or Read Only User")


class UserLoginSchema(BaseModel):
    username: str
    password: str


class TokenResponseSchema(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    role: str


class UserProfileSchema(BaseModel):
    user_id: int
    username: str
    email: str
    role: str


# ==========================================
# Domain Data Schemas
# ==========================================
class PlayerSchema(BaseModel):
    player_id: int
    player_name: str
    country_name: str
    batting_style: Optional[str] = None
    bowling_style: Optional[str] = None


class TeamSchema(BaseModel):
    team_id: int
    team_name: str
    team_abbr: str
    home_venue_id: Optional[int] = None


class MatchSchema(BaseModel):
    match_id: int
    season_id: int
    match_date: date
    team_1_id: int
    team_2_id: int
    venue_id: int
    winner_id: Optional[int] = None
    result_type: Optional[str] = None
    win_margin: Optional[int] = None
    player_of_match_id: Optional[int] = None


class VenueSchema(BaseModel):
    venue_id: int
    venue_name: str
    city_id: int


class SeasonSchema(BaseModel):
    season_id: int
    season_year: int
    winner_team_id: Optional[int] = None


# ==========================================
# Request & Operation Schemas
# ==========================================
class ExportRequestSchema(BaseModel):
    table_name: str
    export_format: str = Field("csv", description="csv, json, parquet, or excel")


class ImportResponseSchema(BaseModel):
    imported_count: int
    table: str
    status: str = "success"


class NotificationRequestSchema(BaseModel):
    title: str
    message: str
    recipient_role: Optional[str] = None


class NotificationResponseSchema(BaseModel):
    notification_id: int
    title: str
    message: str
    recipient_role: Optional[str]
    created_at: str


class SystemSettingsSchema(BaseModel):
    maintenance_mode: bool = False
    enable_cache: bool = True
    session_timeout_minutes: int = 30
