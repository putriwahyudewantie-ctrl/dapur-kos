# AGENTS.md — Dapur Kos

> Primary context file for coding agents working on this project.
> Read this first before making any changes.

**Split architecture — read the section matching your task:**

> - Mobile work (`mobile/`) → About the Project, Project Structure, Mobile Architecture & UI Rules, Mobile Conventions, Offline Mode.
> - Server work (`server/`) → Project Structure, Server Architecture, API/Auth/RBAC & Scoping, Database & Migrations, Environment Variables.
> - Cross-cutting (domain rules, sync, safety) → Domain Invariants, Offline Mode, Performance/Loading/Error States, Common Mistakes to Avoid.
>
> **Current status:** `mobile/` (Flutter, MVVM) is fully connected to `server/` (FastAPI) for auth and domain features (ingredients, pantry, recipes/recommendations/favorites, meal plans, cooked logs, profile). Offline snapshot+outbox is implemented. `web/` admin/landing is only a draft spec and is not implemented.

## Available Skills

These skills are installed in `.agents/skills/` and tracked in `skills-lock.json`. Load a skill when the task matches.

| Skill                                                  | When to use                                                                                                  |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| `auditing-python-security`                             | Python security audit (Bandit/pip-audit/Semgrep patterns, secrets, injection, unsafe crypto/deserialization) |
| `fastapi`                                              | FastAPI routes, dependencies, Pydantic models, streaming/serving patterns                                    |
| `fastapi-patterns`                                     | FastAPI project structure, Pydantic v2 schemas, DI, async handlers, auth, transactional services, testing    |
| `flutter-add-widget-test`                              | Flutter widget tests (only if explicitly requested)                                                          |
| `flutter-apply-architecture-best-practices`            | Flutter architecture/refactor guidance                                                                       |
| `flutter-implement-json-serialization`                 | Flutter/Dart JSON model serialization (`fromJson`/`toJson`)                                                  |
| `sqlalchemy-alembic-expert-best-practices-code-review` | SQLAlchemy ORM + Alembic migration/schema/query review                                                       |

## References

- `docs/prd.md` — PRD + domain/data foundation (user stories, domain decisions, testing).
- `docs/design.md` — UI reference (tokens/components/visual rules still in use).
- `docs/specs/web-landing-admin.md` — future draft (not implemented; do not build without an explicit decision).
- `docs/log.md` — short change log (3–5 bullets per meaningful task).
- Actual DB table shape: `server/app/models/` and `server/migrations/versions/` (do not create a manual schema doc).

## About the Project

**Dapur Kos** is a mobile app for boarding-house students who cook for themselves. The center of the product is the user's own pantry stock per account, not a recipe catalog.

It helps users record what ingredients they have, see recipe recommendations based on available stock, plan meals for 3/5/7 days with cumulative stock simulation, and mark meals as cooked so stock is deducted only when cooking actually happened.

### Product Principles

- **Server is the source of truth** (FastAPI + Neon Postgres) for shared catalog, accounts, and per-user domain data.
- **Browse-first / delayed login:** users can browse catalog/recipes/recommendations/details without an account. Login is required only on the first write action (pantry, plan, favorite, mark cooked) via the `Masuk` route; after a valid session, return to the original page and continue the action.
- **UI instant, sync best-effort:** local writes feel instant; server sync happens in the background; sync status is honest.
- **Deterministic domain logic:** recommendations and stock-impacting calculations are deterministic and server-owned.

### What Is Built

- Auth (email/password register+login, email OTP verification, Google OAuth, forgot/reset/change password, sessions).
- Domain API + mobile integration: ingredients, pantry, recipes/recommendations/featured/favorites, meal plans (active/draft), cooked logs/undo, profile.
- Offline mode: SQLite snapshot (read) + outbox (write) with FIFO single-flight sync and idempotent replay.
- Flutter UI following the Dapur Kos design rules (browse-first, in-page popups, global toasts, no expiry UI).

### Not Implemented / Deferred

- `web/` landing page + admin dashboard (draft spec only).
- User-published/shared recipes, social features, ML/embedding ranking.
- iOS, 2FA/passkey, external image upload pipeline, heavy observability/CRDT/auto-merge.

## Project Structure

```text
dapur-kos/
├── AGENTS.md
├── docs/
│   ├── prd.md                 # PRD + domain/data foundation
│   ├── design.md              # UI reference
│   ├── log.md                 # short change log
│   ├── references/            # design reference assets
│   └── specs/
│       └── web-landing-admin.md  # future draft (not implemented)
├── server/                    # FastAPI + SQLAlchemy async + Alembic
│   ├── app/
│   │   ├── api/routes/        # HTTP endpoints per domain
│   │   ├── core/              # config, db, security, deps, email, rate limit, exceptions
│   │   ├── models/            # SQLAlchemy tables (schema source of truth)
│   │   ├── schemas/           # Pydantic request/response contracts
│   │   ├── services/          # business logic
│   │   ├── repositories/      # data access
│   │   └── seed_data/         # initial shared catalog
│   ├── migrations/            # Alembic (env.py, versions/)
│   ├── scripts/               # standalone utilities
│   └── tests/                 # end-to-end HTTP tests
└── mobile/                    # Flutter MVVM (connected to auth + domain API)
    └── lib/
        ├── data/              # api_client, auth_repository, domain_repository, models, local stores
        ├── viewmodels/        # AppViewModel + scope
        ├── ui/                # routes, screen_shell, design, overlays, screens
        └── utils/             # format/helpers
```

This is one git repo for the whole app. Do not treat any folder as a separate repo. Each app has its own toolchain and lockfile; there is no Turborepo.

## Domain Invariants (CRITICAL)

- Pantry, plans, and private ingredients are always owned by one account. Every domain query must be filtered by `user_id` (or `owner_id` for private ingredients).
- Private ingredients (`ingredients.owner_id` is set) must never increase another account's recipe score and must never be visible to another account.
- Recipe recommendations are deterministic: `available ingredients / total ingredients`, with stable title tie-break. No ML/embedding in MVP.
- The planner is a simulation: preview and plan changes do not mutate stock.
- Stock deduction happens only through `cooked_log`, once per `meal_plan_entry_id` (unique column).
- Units are normalized to a base unit when stored; the original value is still stored and displayed alongside the normalized value.
- Ingredient names are recognized via canonical key (lowercase, spaces removed) + catalog aliases: `Madu`, `madu`, `M adu` are the same ingredient.
- Units without conversion (e.g. `botol`) remain as-is and are never force-converted (e.g. to liters); multi-unit stock is grouped per ingredient (`PantryGroup`) with original + base values shown side by side.
- Global favorites come from logged-in accounts and do not affect deterministic stock-based recommendation ordering.
- Current role is account owner only. No admin/org RBAC unless explicitly decided by the user.

## Mobile Architecture & UI Rules

### Architecture

- Pattern: **MVVM without a state-management package**.
- `data/` contains API client, repositories, models, and local stores.
- `viewmodels/` contains `AppViewModel` (`ChangeNotifier`) and scope wiring.
- `ui/` contains routes, screens, design components, and overlays.
- Views do not mutate repositories directly.

### Navigation & Auth Gate

- Splash is the entry screen and shows: `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`.
- Browse-first: catalog/recipes/recommendations/detail/about can be opened without an account.
- First write action (add/edit/delete pantry, save plan, mark cooked, favorite) must route to `Masuk` (not a sheet/drawer). After login/register, return to the original page and continue the pending action.
- Auth/session changes (logout, reset password, email verification flows as required) may reset routes.

### UI Rules

- Follow `docs/design.md`: warm cream canvas, primary blue `#2961B1`, lime `#C7D42B` as a small accent, beige/brown neutrals, 24px card radius, one blue primary action per screen.
- Bottom nav has 4 items: `Beranda · Resep · Rencana · Profil`. `Beranda` is the first screen after login (greeting + 3 closest recipe recommendations + missing ingredients + `Sisa stokmu` summary, max 6 rows). `Dapur` (`Stok`) is not a tab; open it from `Beranda` for full stock list.
- Stock search is inline and filters only the current account's stock; global catalog search is only in the `Tambah bahan` drawer. Stock sort ASC/DESC is inside the search field (comparison uses base unit).
- Quick forms such as `Tambah bahan` open as a drawer (`BottomDrawer` in `ui/design/drawer.dart`), not a new route; long choices use `SelectBox` (`ui/design/select.dart`), not button groups.
- Component naming follows role (no `App` prefix), except `AppHeader` which already exists.
- Domain errors are shown as a global floating overlay toast (`DomainErrorToast` in `MaterialApp.builder`), auto-dismiss 3.5s, and must remain visible above modal bottom sheets (`BottomDrawer`). Success feedback uses global `SuccessToast` (auto-dismiss 2.5s) from `vm.toast`.
- All action buttons (`Simpan`, `Tambah`, `Ubah`, `Hapus`, `Batal`, `Tandai & potong`, `Keluar`) must use in-page popups (`showBottomDrawer` / `showAppPopup` with `SheetScaffold` or `ConfirmDialog`), not `pushNamed` to a new page/overlay route. After a successful action, stay on the same page with toast + refreshed data.
- `showAppPopup` must wrap content in `Material(type: MaterialType.transparency)` with a semi-transparent scrim so the parent page remains visible and to avoid `No Material widget found`.
- `MealPlan` distinguishes `status = active` and `status = draft`: `Simpan rencana` saves/promotes to `active` (`Rencana tersimpan`), `Simpan draf` saves to `draft` (`Draf tersimpan`), and the `Rencana` tab uses `Aktif · Draf · Selesai` segments on the same page.
- Mutation buttons must prevent double taps while a request is in flight (`_runExclusive` + `NeuButton.busy`).
- `Profil` contains only account card (→ `Ubah profil` sheet), `Riwayat masak`, `Akun & keamanan`, `Tentang normalisasi`, and `Keluar`; do not duplicate `Resep favorit` (Recipes tab) or `Stok` (from `Beranda`).
- Status bar (clock/signal/battery) and home indicator are not drawn by the app.
- No meal-category chips, stock filter/status chips, filter icon in search, or save/bookmark button. Favorite (heart) remains active with list in `Resep favorit`.
- Expiry estimation is removed: do not show purchase date, exact expiry date, `shelf_life_days`, or expiry reminders.
- Auth email/password fields are connected to the server; example text is placeholder only. Alias normalization (`baput` → `Bawang putih`) applies on pantry input; `Rencana` shows daily cooking reminders.

## Server Architecture

- `app/main.py` is wiring only: router, exception handler, app factory.
- `app/api/router.py` composes domain routers. Auth prefix: `/auth`.
- Backend domain vertical slice: `api/routes` → `services` → `repositories` → `models`, with `schemas` as contracts. Auth may use services/repositories as needed. Do not put business logic in routes or raw queries in routes.
- App errors use `AppError` (`app/core/exceptions.py`) and are converted to JSON envelope `{"error": {"code", "message", "details"}}`.
- Session dependency: `get_session`. Auth dependency: `get_auth_context` (`app/core/deps.py`).
- Python code has no docstrings/explanatory comments. Exception: keep Alembic-generated boilerplate comments in migration files.

## API, Auth, RBAC & Scoping

- Auth uses bearer tokens: `Authorization: Bearer <token>`. Tokens are opaque; only SHA-256 hash is stored in `auth.sessions.token_hash`.
- Auth tables are in schema `auth`: `users`, `accounts`, `sessions`, `verifications`. Table names have no `auth_` prefix.
- Passwords are stored in `auth.accounts` (`provider = 'credential'`, `provider_account_id = user.id`), not in `auth.users`.
- Auth endpoints: `/auth/register`, `/auth/login`, `/auth/logout`, `/auth/logout-all`, `/auth/session`, `/auth/sessions`, `/auth/sessions/revoke`, `/auth/email-verification/request`, `/auth/email-verification/verify`, `/auth/magic-link/request`, `/auth/magic-link/verify`, `/auth/otp/request`, `/auth/otp/verify`, `/auth/google/authorize`, `/auth/google/callback`, `/auth/google/exchange`, `/auth/password/forgot`, `/auth/password/reset`, `/auth/password/change`.
- Sessions: sliding expiry (`SESSION_EXPIRE_DAYS`), absolute cap (`SESSION_ABSOLUTE_DAYS`), refresh every `SESSION_UPDATE_AGE_HOURS`, revoke on reset/change password.
- Verification tokens live in `auth.verifications` with `purpose` (`email_verification`, `magic_link`, `password_reset`, `otp_sign_in`, `otp_email_verification`, `oauth_state`, `oauth_code`), `attempts`, and `consumed_at`. Always consume atomically (`SELECT ... FOR UPDATE`) and treat `null` as failure.
- Google OAuth: PKCE S256, one-time state, `id_token` verified with RS256 + issuer + audience. The app receives a one-time code and exchanges it for a bearer session.
- Mobile auth flow: email/password for register and login; register sends OTP for email verification. OTP is only for email verification, not sign-in. Google OAuth creates a session directly without a local password credential.
- Forgot password sends a one-time reset link to deep link `dapurkos://auth/reset-password`; the new password is stored via `/auth/password/reset` and all sessions are revoked. When logged in, password change uses current password via `/auth/password/change`.
- Mobile intentionally does not provide magic-link sign-in or OTP sign-in. Those endpoints remain on the server but are not part of the mobile auth flow.
- Auth rate limiting: per IP + email. Dev is in-memory; multi-instance production needs Redis/DB (not decided).
- Scoping: every domain endpoint must use `AuthContext.user` and must never accept `user_id` from the client.

## Data, Sync & Cache Policy

- Mobile auth/domain uses the server API through shared Dio setup (`mobile/lib/data/api_client.dart`, `auth_repository.dart`, `domain_repository.dart`); bearer token is stored in `flutter_secure_storage`, and reset/OAuth deep links use `dapurkos://auth`.
- API base URL can be set with `--dart-define=API_BASE_URL=...`; default Android emulator is `http://10.0.2.2:8000` (`http://localhost:8000` on web).
- Auth profile uses `GET/PATCH /users/me`; email change requires OTP verification to the new address.
- All domain features (ingredients, pantry, recipes/recommendations/featured/favorites, meal-plans, cooked-logs) are connected to FastAPI.
- Server does not use cookie/cookie cache. Each bearer request is validated against the database.
- No cache layer in MVP. Do not add Redis for caching without a clear need.
- Domain list responses must be user-scoped; never return another account's data.
- The rate limiter stores counters in process memory and caps entry count; do not treat it as the only production control.

## Offline Mode (SQLite Snapshot + Outbox)

- Server remains the _source of truth_. SQLite on device (`mobile/lib/data/local/` → `dapur_kos.db`, private app sandbox) is only a **read snapshot + temporary write outbox**, not a data arbiter.
- `SnapshotStore` stores catalog (`catalog`) and latest per-user data (`user_snapshot`) as raw server JSON; `CatalogSnapshotService` refreshes `/ingredients` (global) + paginated `/recipes` when online; on failure, the old snapshot remains intact. `meta` stores `last_synced_at`, `user_id`, `schema_version`.
- `OutboxStore.commitWithSnapshot()` writes snapshot update + delta operation (`client_request_id` UUID) in **one SQLite transaction** → UI updates in 0 ms. `SyncService` flushes **FIFO single-flight**, sends `X-Client-Request-Id`, reconciles `tempId → serverId` via `replaceTempIds`, then performs **one server-wins pull** at the end.
- On 401 during flush: clear token, **do not delete outbox**, reuse the `Masuk` route gate; after login, queue continues automatically. Logout/reset password/account switch clears user snapshot, not the outbox.
- Derived fields (`score`, `quantity_base`, `status`, `missing_ingredients`, `simulation`) are computed by the server; **do not port normalization/stock-deduction logic to Dart**. Offline `markCooked` records the log immediately; stock numbers catch up after flush/pull.
- Sync status is a subtle single line in `ScreenShell` **only when the user needs to know**: _"N perubahan menunggu sinkron"_ when there are pending outbox items, _"Belum tersinkron"_ when session restore is pending; **no permanent status line in normal condition**, no new chips/colors.
- Splash shows `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`; the first write action goes to the `Masuk` route (not a sheet). Primary button 48 / secondary 44, one blue accent per screen.

## Database & Migrations

- Database: Neon Postgres 18.7. `DATABASE_URL` is in `server/.env` (never commit, never print).
- Schemas: `auth` for identity/sessions; `public` for catalog and domain tables. `alembic_version` stays in `public`.
- Primary keys use UUIDv7 (`app/core/ids.py`). Time uses `timestamptz`. Ingredient quantities use `Numeric(10,3)`.
- Foreign keys use table objects (`ForeignKey(User.id)`), not string `auth.users.id`.
- Alembic naming convention is in `app/core/db.py` (`ix_<table>_<column>`, `fk_<table>_<column>_<referred>`, etc.).
- Models must be imported in `app/models/__init__.py` so Alembic can see them.
- Migration flow: change model → `uv run alembic revision --autogenerate -m "..."` → review file → `uv run alembic upgrade head` → `uv run alembic check`.
- Never edit a migration that has already been applied to a DB. Create a new migration.
- Catalog seed runs separately from migrations with `uv run python -m app.seed`. Seed only fills shared data; accounts must be created via `/auth/register` and are never created by seed.

## Environment Variables

Defined in `server/.env.example`; copy to `server/.env`.

- `DATABASE_URL` — Neon/PostgreSQL connection string (required).
- `DB_ECHO` — SQL logging (default false).
- `SESSION_EXPIRE_DAYS`, `SESSION_ABSOLUTE_DAYS`, `SESSION_UPDATE_AGE_HOURS` — session policy.
- `EMAIL_VERIFICATION_EXPIRE_MINUTES`, `MAGIC_LINK_EXPIRE_MINUTES`, `OTP_EXPIRE_MINUTES`, `OTP_MAX_ATTEMPTS`, `PASSWORD_RESET_EXPIRE_MINUTES`.
- `EMAIL_BACKEND` (`console`/`resend`), `RESEND_API_KEY`, `EMAIL_FROM`.
- `MOBILE_DEEP_LINK_BASE` — default `dapurkos://auth`.
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URI`.

Never show `.env` contents in chat/logs.

## Performance, Loading & Error States

- All DB I/O is async; do not block the event loop. Argon2 runs via threadpool.
- Queries must be bounded (pagination/limit) when touching user data.
- Outbound calls use timeouts (`httpx`, 10 seconds).
- Auth errors are uniform: do not distinguish "email not found" vs "wrong password".
- Status codes: `400` invalid token/code, `401` invalid credentials/session, `409` email already registered, `429` rate limit (+ `Retry-After`), `503` OAuth not configured.
- Server domain endpoints and mobile repository integration are available for pantry, recipes/recommendations/favorites, meal plans, cooked logs, and profile.
- Mobile must have loading/error/empty states for auth and domain requests (loading bar + error toast overlay + empty state); do not show an unbounded spinner.

## Common Mistakes to Avoid

**Do:**

- Read `AGENTS.md`, relevant docs, and `git status` before changing anything.
- Keep changes small and aligned with the `api/routes` → `services` → `models` structure.
- Use `AppError` for domain errors; validate input in Pydantic.
- Hash all tokens before storing; compare OTP with `hmac.compare_digest`.
- Run `uv run pytest` and `uv run alembic check` before committing server changes.
- Respect existing uncommitted user work; do not delete or overwrite it.

**Don't:**

- Do not decide open product/design questions on your own; ask the user.
- Do not add domain tables/schema before auth is finished (user direction).
- Do not write docstrings/explanatory comments in new Python files; keep Alembic boilerplate.
- Do not store plaintext tokens/passwords in DB, logs, or logged URLs.
- Do not use JWT for our own sessions or switch to scrypt/bcrypt.
- Do not add `auth_` prefix to table names in the `auth` schema.
- Do not use `D:\` or old paths; current disk is `C:` only.
- Do not commit `.env`, `.venv`, or build artifacts.
- Do not promise "sync is always instant to server". The promise is: **instant UI (0ms), best-effort background sync, honest status**.
- Do not add CRDT, event sourcing, E2EE, or heavy observability without a real need.
- Do not add admin RBAC without an explicit user decision.
