import os


DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg://posapp:posapp@localhost:5432/posapp",
)
JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY", "")
JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_MINUTES = 60
LOCKOUT_MINUTES = 15
MAX_FAILED_ATTEMPTS = 3


def allowed_origins() -> list[str]:
    return [
        origin.strip()
        for origin in os.getenv("ALLOWED_ORIGINS", "").split(",")
        if origin.strip()
    ]
