import os
from pathlib import Path
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    supabase_url: str = ''
    supabase_publishable_key: str = ''
    supabase_secret_key: str = ''
    supabase_service_role_key: str = ''
    supabase_jwt_audience: str = 'authenticated'
    supabase_jwt_issuer: str = ''
    backend_database_url: str = ''
    allowed_origins: str = 'https://cloud7-menu.pages.dev,https://cloud7-admin.pages.dev'
    customer_menu_url: str = 'https://cloud7-menu.pages.dev'
    model_config = SettingsConfigDict(env_file=Path(__file__).resolve().parents[1] / '.env', extra='ignore')
    @property
    def cors_origins(self) -> list[str]: return [item.strip() for item in self.allowed_origins.split(',') if item.strip()]
    @property
    def backend_supabase_key(self) -> str: return self.supabase_secret_key or self.supabase_service_role_key

settings = Settings()
