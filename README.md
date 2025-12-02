# Infinity Access

Minimal Flutter app to view VPN servers and request WireGuard configs.

How it works
- Login via `/auth` endpoint (backend should return `token`, `is_active`, `expires_at`).
- Fetch server list from `http://kamogadaniel.pythonanywhere.com/servers.json`.
- Request WireGuard config from `/config/:serverId` (server name is used as ID in this app).

Notes for backend
- `/auth` must accept `POST` with `email` and `password` and return JSON: `{ "token": "...", "is_active": true, "expires_at": "2025-12-02T...Z" }`.
- `/servers.json` should match the structure in the prompt.
- `/config/:serverId` should return the WireGuard config text when the token is valid and user is active.

Run
- This is a Flutter project. Run with `flutter run` from project root.
