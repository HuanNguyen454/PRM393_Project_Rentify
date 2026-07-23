# Rentify Mobile

Flutter mobile app for the Rentify motel management MVP.

This app consumes the existing backend API from local BE or a real API URL provided later. It does not create, host, or mock a backend.

## Architecture

The project uses **Riverpod + MVVM**.

General layers:

- `View`: Flutter UI screens. Views display state and call ViewModel actions.
- `ViewModel`: screen state and user actions, such as loading, error, data, and form submit.
- `Repository`: API access layer for the backend.
- `Model`: DTOs, response models, or field names mapped from API responses.
- `Core`: shared app infrastructure such as config, API client, routing, theme, and token storage.

Standard flow:

```text
View
  -> ViewModel
  -> Repository
  -> ApiClient
  -> Backend API
```

Example:

```text
LoginScreen
  -> AuthViewModel
  -> AuthRepository
  -> ApiClient
  -> Backend API
```

## Project Structure

```text
lib/
  core/
    config/          # Read appsettings JSON
    network/         # Dio API client + JWT interceptor
    routing/         # go_router routes
    storage/         # Access token storage
    theme/           # App theme

  shared/
    layout/          # App shell/navigation
    widgets/         # Reusable widgets

  features/
    auth/
    dashboard/
    properties/
    rooms/
    tenants/
    contracts/
    invoices/
    payments/
    notifications/
    profile/
```

Feature folder convention:

```text
features/<feature>/
  models/            # DTOs/models/field names
  repositories/      # Interface + API implementation
  view_models/       # Riverpod providers and screen state
  views/             # Flutter screens/widgets
```

Current feature status:

- `auth`: login/logout and auth API.
- `dashboard`: dashboard API.
- `properties`: property API.
- `rooms`: room API.
- `contracts`: contract API.
- `invoices`: invoice and payment status API.
- `payments`, `tenants`, `notifications`, `profile`: scaffolded modules waiting for API endpoints where needed.

## API Config

Flutter reads app settings from:

- `assets/config/appsettings.json`
- `assets/config/appsettings.development.json`

Priority for API URL:

1. `--dart-define=API_BASE_URL=...`
2. `ApiSettings.BaseUrl` in appsettings JSON
3. platform fallback:
   - Web/Windows: `https://localhost:7051`
   - Android emulator: `http://10.0.2.2:5143`

Example config:

```json
{
  "ApiSettings": {
    "BaseUrl": "",
    "TimeoutSeconds": 30
  },
  "AppSettings": {
    "AppName": "Rentify",
    "Environment": "Development"
  }
}
```

Do not put secrets in Flutter appsettings because mobile assets are bundled into the app.

## Run

Install packages:

```bash
flutter pub get
```

Run with the default development config:

```bash
flutter run
```

Run Flutter Web locally on a fixed HTTP origin:

```bash
flutter run -d chrome --web-hostname localhost --web-port 3000 --dart-define=API_BASE_URL=https://localhost:7051
```

Run with an explicit API URL:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5143
```

Useful API base URLs:

- Android emulator to local BE: `http://10.0.2.2:5143`
- Windows/web to local BE: `https://localhost:7051`
- Physical phone to local BE: `http://<your-lan-ip>:5143`

## Development Rules

- Do not call API directly from UI screens.
- Views should read state with Riverpod and call ViewModel actions.
- Backend calls must go through repositories.
- Shared config/network/storage/routing logic belongs in `lib/core`.
- Feature-specific UI and state belong inside that feature folder.
- `src/` is only local backend/reference material and is ignored by Git.

## Checks

```bash
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=<api-url>
```
