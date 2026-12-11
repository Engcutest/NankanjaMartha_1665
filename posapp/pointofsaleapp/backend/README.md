# POS Retail Pro REST API

FastAPI REST API backed by PostgreSQL. Account passwords are hashed with Argon2; the API issues short-lived bearer tokens and locks accounts for 15 minutes after three failed sign-in attempts.

## Run locally with Docker

1. Copy `.env.example` to `.env` and replace both passwords with long random values. `JWT_SECRET_KEY` must have at least 32 bytes. Keep `.env` private.
2. From this directory, run:

   ```powershell
   docker compose up --build
   ```

3. Check `http://localhost:8000/health` and open `http://localhost:8000/docs` for the interactive API.

PostgreSQL data is stored in the `postgres_data` Docker volume. Alembic migrations run when the API container starts.

## Flutter connection

The app defaults to `http://10.0.2.2:8000` on the Android emulator and `http://127.0.0.1:8000` on iOS Simulator. To use a physical device or a deployed HTTPS API, pass its reachable base URL when running/building Flutter:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

For an Android physical device on the same local network, use the development computer's LAN IP and ensure the firewall allows the API port. iOS devices should use an HTTPS API endpoint; do not disable App Transport Security globally to connect to a local HTTP server. Do not expose the development API over an untrusted network.

## Authentication endpoints

- `POST /auth/register` — `{ "name", "email", "password", "password_confirmation" }`; validates email and password complexity and returns an access token.
- `POST /auth/login` — `{ "name", "email", "password" }`; returns a bearer token. Third consecutive invalid attempt locks the account for 15 minutes.
- `GET /auth/me` — requires `Authorization: Bearer <access_token>`.
- `GET /health` and `GET /ready` — liveness and PostgreSQL readiness checks.

Passwords must be at least six characters and contain an uppercase letter, a digit, and a special character. Account names are checked during login along with email and password. Failed-login responses do not reveal which credential was incorrect.

## Tests

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
pytest
```
