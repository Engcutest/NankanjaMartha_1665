# POS Retail Pro

Flutter point-of-sale app for Android and iOS, backed by a PostgreSQL REST API.

## Run the backend

Follow [backend/README.md](./backend/README.md) to start the FastAPI/PostgreSQL stack and configure the API URL for an Android emulator, iOS Simulator, or physical device.

## Run the app

```powershell
flutter pub get
flutter run
```

New users create an account with their name, email, password, and confirmation. Returning users sign in with name, email, and password. Three invalid sign-in attempts lock the account for 15 minutes.
