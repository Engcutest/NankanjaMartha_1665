import os
from datetime import datetime, timedelta, timezone

os.environ["JWT_SECRET_KEY"] = "test-only-signing-key-that-is-at-least-32-bytes"

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.database import Base, get_db
from app.main import app
from app.models import User


def _client():
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(engine)
    test_session = sessionmaker(bind=engine, autoflush=False, expire_on_commit=False)

    def override_get_db():
        session = test_session()
        try:
            yield session
        finally:
            session.close()

    app.dependency_overrides[get_db] = override_get_db
    return TestClient(app), engine, test_session


def _registration_payload(email: str = "martha@example.com") -> dict[str, str]:
    return {
        "name": "Martha Nankanja",
        "email": email,
        "password": "Passw0rd!",
        "password_confirmation": "Passw0rd!",
    }


def test_registration_and_login_return_a_bearer_token():
    client, engine, _ = _client()
    try:
        response = client.post("/auth/register", json=_registration_payload())
        assert response.status_code == 201
        assert response.json()["user"]["email"] == "martha@example.com"

        login = client.post(
            "/auth/login",
            json={
                "name": "Martha Nankanja",
                "email": "MARTHA@example.com",
                "password": "Passw0rd!",
            },
        )
        assert login.status_code == 200
        token = login.json()["access_token"]

        profile = client.get(
            "/auth/me",
            headers={"Authorization": f"Bearer {token}"},
        )
        assert profile.status_code == 200
        assert profile.json()["name"] == "Martha Nankanja"
    finally:
        app.dependency_overrides.clear()
        engine.dispose()


def test_registration_rejects_weak_password_and_mismatch():
    client, engine, _ = _client()
    try:
        weak = _registration_payload()
        weak["password"] = "simple"
        weak["password_confirmation"] = "simple"
        assert client.post("/auth/register", json=weak).status_code == 422

        mismatch = _registration_payload()
        mismatch["password_confirmation"] = "Other1!"
        assert client.post("/auth/register", json=mismatch).status_code == 422
    finally:
        app.dependency_overrides.clear()
        engine.dispose()


def test_account_locks_on_third_bad_password_attempt():
    client, engine, _ = _client()
    try:
        assert client.post("/auth/register", json=_registration_payload()).status_code == 201
        bad_login = {
            "name": "Martha Nankanja",
            "email": "martha@example.com",
            "password": "Wrong1!",
        }

        assert client.post("/auth/login", json=bad_login).status_code == 401
        assert client.post("/auth/login", json=bad_login).status_code == 401
        locked = client.post("/auth/login", json=bad_login)
        assert locked.status_code == 423
        assert "locked" in locked.json()["detail"]["message"].lower()
        assert client.post(
            "/auth/login",
            json={
                **bad_login,
                "password": "Passw0rd!",
            },
        ).status_code == 423
    finally:
        app.dependency_overrides.clear()
        engine.dispose()


def test_lockout_expires_and_success_resets_failed_attempts():
    client, engine, test_session = _client()
    try:
        client.post("/auth/register", json=_registration_payload())
        session = test_session()
        user = session.query(User).filter_by(email="martha@example.com").one()
        user.failed_login_attempts = 3
        user.locked_until = datetime.now(timezone.utc) - timedelta(seconds=1)
        session.commit()
        session.close()

        response = client.post(
            "/auth/login",
            json={
                "name": "Martha Nankanja",
                "email": "martha@example.com",
                "password": "Passw0rd!",
            },
        )
        assert response.status_code == 200

        session = test_session()
        user = session.query(User).filter_by(email="martha@example.com").one()
        assert user.failed_login_attempts == 0
        assert user.locked_until is None
        session.close()
    finally:
        app.dependency_overrides.clear()
        engine.dispose()
