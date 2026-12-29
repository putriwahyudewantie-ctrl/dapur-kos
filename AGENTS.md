# AGENTS.md — Dapur Kos

> Baca dulu sebelum mengubah kode. Routing cepat: Frontend (`mobile/`) | Backend (`server/`) | Shared (`docs/`, `design/`).

Proyek ini satu git untuk seluruh aplikasi. Jangan menganggap folder mana pun sebagai repo terpisah. Setiap app punya toolchain dan lockfile sendiri; tidak ada Turborepo.

## Skills & References

Skill keamanan terpasang di `.agents/skills/` dan tercatat di `skills-lock.json`:

- `jwt-security-vulnerabilities` — validasi token, algoritma eksplisit, issuer/audience.
- `oauth2-pkce-security` — PKCE S256, state sekali pakai, verifikasi id_token.
- `password-hashing-argon2` — Argon2id, tuning parameter, rehash, timing seragam.
- `rate-limiting-ddos-app` — limit per IP + identifier, cooldown, `429` + `Retry-After`.
- `session-management-cookies` — entropi token, hash di server, expiry, revoke.

Sebelum memakai skill, jalankan script diagnostiknya (`node .agents/skills/<nama>/scripts/*.mjs --json`). Referensi wajib:

- `docs/prd/2026-12-19-dapur-kos-prd.md` — sumber kebenaran fitur.
- `docs/specs/2026-12-19-fondasi-data-spec.md` — fondasi data, relasi, seam test.
- `design/design.md` dan `design/flow.md` — design system dan alur UI.
- `server/NOTICE` — atribusi Better Auth (MIT). Auth kita custom; Better Auth hanya referensi desain.

## Overview, Roles & Domain Invariants

Dapur Kos adalah aplikasi mobile untuk anak kos/mahasiswa yang memasak sendiri. Pusatnya adalah stok bahan per akun, bukan daftar resep.

Invariant domain yang tidak boleh dilanggar:

- Stok, rencana, dan bahan pribadi selalu dimiliki satu akun. Semua query domain wajib difilter `user_id` (atau `owner_id` untuk bahan pribadi).
- Bahan pribadi (`ingredients.owner_id` terisi) tidak pernah menaikkan skor resep akun lain dan tidak terlihat akun lain.
- Rekomendasi resep deterministik: rasio bahan tersedia / total bahan, dengan tie-break judul yang stabil. Tidak ada ML/embedding di MVP.
- Planner bersifat simulasi: pratinjau dan perubahan rencana tidak mengubah stok.
- Pengurangan stok hanya lewat `cooked_log`, satu kali per `meal_plan_entry_id` (kolom unique).
- Satuan dinormalisasi ke satuan dasar saat disimpan; nilai asli tetap disimpan dan ditampilkan berdampingan.

Role saat ini hanya pemilik akun. Belum ada RBAC admin/organisasi; jangan menambahkannya tanpa keputusan user.

## Repository Structure & Vertical Slice

```
dapur-kos/
├── docs/prd/            PRD produk
├── docs/specs/          spec teknis fondasi data
├── design/              design system, flow, referensi visual
├── server/              FastAPI + SQLAlchemy async + Alembic
│   ├── app/
│   │   ├── api/routes/   HTTP endpoint per domain
│   │   ├── core/        config, db, security, deps, email, rate limit, exceptions
│   │   ├── models/      tabel SQLAlchemy
│   │   ├── schemas/     kontrak request/response Pydantic
│   │   ├── services/    logika bisnis
│   │   ├── repositories/ query data
│   │   └── seed_data/   katalog awal
│   ├── migrations/      Alembic (env.py, versions/)
│   ├── scripts/         utilitas mandiri
│   └── tests/           test HTTP end-to-end
└── mobile/              Flutter MVVM (terhubung penuh ke API auth & domain; widget-per-screen)
```

Vertical slice backend domain: `api/routes` → `services` → `repositories` → `models`, dengan `schemas` sebagai kontrak. Auth dapat memakai service dan repository sesuai kebutuhan. Jangan menaruh logika bisnis di route atau query mentah di route.

## Architecture & UI Rules

Backend:

- `app/main.py` hanya wiring: router, exception handler, app factory.
- `app/api/router.py` merangkai router domain. Prefix auth: `/auth`.
- Error aplikasi memakai `AppError` (`app/core/exceptions.py`) dan diubah ke envelope JSON `{"error": {"code", "message", "details"}}`.
- Dependency sesi: `get_session`. Auth: `get_auth_context` (`app/core/deps.py`).
- Kode Python tanpa docstring/komentar penjelas. Pengecualian: boilerplate komentar bawaan Alembic di file migrasi dipertahankan.

UI (mobile):

- Ikuti `design/design.md`: kanvas `#FAF1E8`, aksi kuning madu `#F2C96B`, terracotta `#A8442F` hanya untuk peringatan, kartu radius 24px, satu aksi kuning per layar.
- Tab bar 4 item: `Beranda · Resep · Rencana · Profil`. `Beranda` adalah layar pertama setelah login (sambutan + 3 rekomendasi resep terdekat beserta bahan kurang + ringkasan `Sisa stokmu` maksimal 6 baris); `Dapur` (`Stok`) bukan tab, dibuka dari `Beranda` untuk daftar stok lengkap tanpa limit. Pemisahan ini UI-only — backend tetap menyajikan stok dan rekomendasi deterministik yang sama.
- Cari di `Stok` diketik langsung (inline) dan hanya memfilter stok milik akun ini; pencarian katalog global hanya di drawer `Tambah bahan`. Kontrol urutan sisa stok ASC/DESC ada di dalam search field (perbandingan memakai satuan dasar).
- Form cepat seperti `Tambah bahan` dibuka sebagai drawer (`BottomDrawer` di `ui/design/drawer.dart`), bukan route baru; pilihan panjang memakai `SelectBox` (`ui/design/select.dart`), bukan button group. Komponen dinamai per peran tanpa prefix `App` (kecuali `AppHeader` yang sudah ada).
- Mobile memakai **MVVM tanpa package state**: `data/` (`api_client.dart`, `auth_repository.dart`, `domain_repository.dart`, `models.dart` + `models/`), `viewmodels/` (`AppViewModel`, `scope.dart`), `utils/format.dart`, dan `ui/` (`routes.dart`, `screen_shell.dart`, `design/`, `overlays/`, `screens/`). View tidak mengubah repository langsung.
- Error domain ditampilkan sebagai floating overlay toast global (`DomainErrorToast` di `MaterialApp.builder`) yang auto-dismiss 3,5 detik dan tetap terlihat di atas modal bottom sheet (`BottomDrawer`). Umpan balik sukses memakai `SuccessToast` global (auto-dismiss 2,5 detik) dari `vm.toast`.
- Semua tombol aksi (`Simpan`, `Tambah`, `Ubah`, `Hapus`, `Batal`, `Tandai & potong`, `Keluar`) **wajib pop-up in-page** (`showBottomDrawer` / `showAppPopup` dengan `SheetScaffold` atau `ConfirmDialog`), bukan `pushNamed` ke route halaman/overlay baru; setelah aksi berhasil, tetap di halaman yang sama dengan toast + data ter-update. `showAppPopup` wajib membungkus konten dalam `Material(type: MaterialType.transparency)` dengan scrim semi-transparan agar halaman induk tetap terlihat dan tidak memicu error `No Material widget found`. Hanya perubahan sesi/auth (logout, reset password, verifikasi email atas permintaan) yang boleh reset route.
- Drawer `Tambah bahan` menyediakan pencarian katalog inline berbasis kunci kanonik dan menampilkan satuan konversi yang didukung server (`available_units`).
- `MealPlan` membedakan `status = active` dan `status = draft`: `Simpan rencana` menyimpan/mempromosikan ke `active` (`Rencana tersimpan`), `Simpan draf` menyimpan ke `draft` (`Draf tersimpan`), dan tab `Rencana` memakai segmen `Aktif · Draf · Selesai` di halaman yang sama. Tombol mutasi wajib memakai guard anti klik ganda (`_runExclusive` + `NeuButton.busy`).
- `Profil` hanya berisi kartu akun (→ sheet `Ubah profil`), `Riwayat masak`, `Akun & keamanan`, `Tentang normalisasi`, dan `Keluar`; tidak mengulang `Resep favorit` (tab `Resep`) maupun `Stok` (dari `Beranda`).
- Nama bahan dikenali lewat kunci kanonik (huruf kecil tanpa spasi) + alias katalog: `Madu`, `madu`, `M adu` adalah satu bahan. Satuan tanpa konversi (mis. `botol`) tetap ditampilkan apa adanya dan tidak diubah ke liter; stok multi-satuan dikelompokkan per bahan (`PantryGroup`) dengan nilai asli + satuan dasar berdampingan.
- Status bar (jam/sinyal/baterai) dan home indicator **tidak digambar** — disediakan perangkat saat di-run.
- Tidak ada chip kategori makan, chip filter/status stok, ikon filter di search, maupun tombol Simpan/bookmark. Favorit (hati) tetap aktif dengan daftar di `Resep favorit`. Estimasi kedaluwarsa sudah dihapus: jangan tampilkan tanggal beli, tanggal pasti, `shelf_life_days`, atau pengingat kedaluwarsa.
- Field email/kata sandi auth terhubung ke server; teks contoh hanya placeholder. Normalisasi alias nama (`baput` → `Bawang putih`) berlaku saat input stok; `Rencana` menampilkan pengingat jadwal masak harian.
- Jangan memakai warna/typography di luar token design tanpa alasan yang dicatat.

## Tech Stack & Rejected Alternatives

Dipakai:

- Backend: Python 3.12+, FastAPI, SQLAlchemy 2.0 async, Alembic, asyncpg, Pydantic v2/pydantic-settings, uv.
- Auth: custom di `server/` (opaque session token, Argon2id, tabel di schema `auth`).
- Database: Neon PostgreSQL 18.7.
- Mobile: Flutter/Dart (MVVM: Model + `ChangeNotifier` ViewModel + View `InheritedNotifier` + `MaterialApp.routes` di `ui/routes.dart`; terhubung ke API auth & domain server).
- Test: pytest + pytest-asyncio + httpx.

Ditolak / ditunda (jangan dihidupkan lagi tanpa keputusan user):

- Backend TypeScript/ElysiaJS/Hono untuk saat ini.
- Better Auth sebagai dependensi (hanya referensi desain MIT).
- Pindah database ke Supabase/IdP managed sebagai default.
- JWT access/refresh untuk sesi kita sendiri (dipilih opaque token).
- 2FA/passkey, web app, iOS, fitur sosial, ML/embedding di MVP.

## API, Auth, RBAC & Scoping

- Auth memakai bearer token: `Authorization: Bearer <token>`. Token opaque, hanya hash SHA-256 yang disimpan di `auth.sessions.token_hash`.
- Tabel auth ada di schema `auth`: `users`, `accounts`, `sessions`, `verifications`. Nama tabel tanpa prefix `auth_`.
- Password ada di `auth.accounts` (`provider = 'credential'`, `provider_account_id = user.id`), bukan di `auth.users`.
- Endpoint auth: `/auth/register`, `/auth/login`, `/auth/logout`, `/auth/logout-all`, `/auth/session`, `/auth/sessions`, `/auth/sessions/revoke`, `/auth/email-verification/request`, `/auth/email-verification/verify`, `/auth/magic-link/request`, `/auth/magic-link/verify`, `/auth/otp/request`, `/auth/otp/verify`, `/auth/google/authorize`, `/auth/google/callback`, `/auth/google/exchange`, `/auth/password/forgot`, `/auth/password/reset`, `/auth/password/change`.
- Sesi: sliding expiry (`SESSION_EXPIRE_DAYS`), absolute cap (`SESSION_ABSOLUTE_DAYS`), refresh tiap `SESSION_UPDATE_AGE_HOURS`, revoke saat reset/ganti password.
- Token verifikasi berada di `auth.verifications` dengan `purpose` (`email_verification`, `magic_link`, `password_reset`, `otp_sign_in`, `otp_email_verification`, `oauth_state`, `oauth_code`), `attempts`, dan `consumed_at`. Selalu konsumsi atomik (`SELECT ... FOR UPDATE`) dan anggap `null` = gagal.
- OAuth Google: PKCE S256, state sekali pakai, `id_token` diverifikasi RS256 + issuer + audience. App menerima one-time code lalu menukarnya jadi bearer session.
- Alur auth mobile: email/password untuk registrasi dan login; registrasi mengirim OTP untuk verifikasi email. OTP hanya dipakai untuk verifikasi email, bukan login. Google OAuth membuat sesi langsung tanpa password credential lokal.
- Lupa password mengirim tautan reset sekali pakai ke deep link `dapurkos://auth/reset-password`; password baru disimpan lewat `/auth/password/reset` dan semua sesi dicabut. Saat sudah login, ganti password memakai password saat ini lewat `/auth/password/change`.
- Mobile sengaja tidak menyediakan magic link sign-in atau OTP sign-in. Endpoint tersebut tetap ada di server, tetapi bukan bagian dari flow auth mobile.
- Rate limit di endpoint auth: per IP + email. Dev in-memory; produksi multi-instance butuh Redis/DB (belum diputuskan).
- Scoping: setiap endpoint domain wajib memakai `AuthContext.user` dan tidak boleh menerima `user_id` dari client.

## Data Fetching, Tables & Cache Policy

- Auth & domain mobile memakai API server melalui Dio bersama (`mobile/lib/data/api_client.dart`, `auth_repository.dart`, `domain_repository.dart`); bearer token disimpan di `flutter_secure_storage`, dan deep link reset/OAuth memakai `dapurkos://auth`. URL API dapat diatur lewat `--dart-define=API_BASE_URL=...` dengan default emulator Android `http://10.0.2.2:8000` (`http://localhost:8000` di web).
- Profil auth memakai `GET/PATCH /users/me`; perubahan email meminta OTP verifikasi ke alamat baru. Seluruh domain (ingredients, pantry, recipes/recommendations/featured/favorites, meal-plans, cooked-logs) sudah terhubung ke FastAPI.
- Server tidak memakai cookie/cookie cache. Setiap request bearer divalidasi ke database.
- Tidak ada cache layer di MVP. Jangan menambah Redis untuk cache tanpa kebutuhan yang jelas.
- Response list domain harus scoped per user; jangan pernah mengembalikan data akun lain.
- Rate limiter menyimpan hitungan di memori proses dan dibatasi jumlah entri; jangan dijadikan satu-satunya kontrol produksi.

## Offline Mode (SQLite Snapshot + Outbox)

- Server tetap *source of truth*. SQLite di HP (`mobile/lib/data/local/` → `dapur_kos.db`, sandbox privat aplikasi) hanya **snapshot baca + antrean tulis sementara**, bukan arbiter data.
- `SnapshotStore` menyimpan katalog (`catalog`) dan data user terakhir per `user_id` (`user_snapshot`) sebagai JSON mentah server; `CatalogSnapshotService` refresh `/ingredients` (global) + `/recipes` paginated saat online, gagal → salinan lama utuh. `meta` menyimpan `last_synced_at`, `user_id`, `schema_version`.
- `OutboxStore.commitWithSnapshot()` menulis update snapshot + operasi delta (`client_request_id` UUID) dalam **satu transaksi SQLite** → UI berubah 0 ms. `SyncService` flush **FIFO single-flight**, kirim header `X-Client-Request-Id`, re-konsiliasi `tempId → serverId` via `replaceTempIds`, lalu **satu pull `server-wins`** di akhir.
- 401 saat flush: token dibersihkan, outbox **tidak dihapus**, gate route `Masuk` dipakai ulang; setelah login antrean lanjut otomatis. Logout / reset password / ganti akun membersihkan snapshot user, bukan outbox.
- Field turunan (`score`, `quantity_base`, `status`, `missing_ingredients`, `simulation`) dihitung server; **jangan porting logika normalisasi/pemotongan stok ke Dart**. `markCooked` offline langsung mencatat log, angka stok menyusul setelah flush/pull.
- Status sinkron satu baris halus di `ScreenShell` **hanya saat ada yang perlu diketahui user**: *"N perubahan menunggu sinkron"* bila antrean pending, *"Belum tersinkron"* bila restore sesi tertunda; **tidak ada baris permanen saat kondisi normal**, tanpa chip/warna baru.
- Splash menampilkan `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`; aksi tulis pertama mengarah ke **route `Masuk`** (bukan sheet). Tombol primary 48 / secondary 44, satu aksen kuning per layar.

## Database, ERD & Migrations

- Database: Neon Postgres 18.7. `DATABASE_URL` di `server/.env` (jangan commit, jangan print).
- Schema: `auth` untuk identitas/sesi; `public` untuk katalog dan tabel domain. `alembic_version` tetap di `public`.
- PK UUIDv7 (`app/core/ids.py`). Waktu pakai `timestamptz`. Jumlah bahan `Numeric(10,3)`.
- Foreign key memakai objek tabel (`ForeignKey(User.id)`), bukan string `auth.users.id`.
- Naming convention Alembic ada di `app/core/db.py` (`ix_<table>_<column>`, `fk_<table>_<column>_<referred>`, dst).
- Model wajib diimpor di `app/models/__init__.py` agar Alembic melihatnya.
- Alur migrasi: ubah model → `uv run alembic revision --autogenerate -m "..."` → review file → `uv run alembic upgrade head` → `uv run alembic check`.
- Jangan mengedit migrasi yang sudah diterapkan di DB. Buat migrasi baru.
- Seed katalog dijalankan terpisah dari migrasi dengan `uv run python -m app.seed`. Seed hanya mengisi data bersama; akun wajib dibuat melalui `/auth/register` dan tidak pernah dibuat oleh seed.

## Environment Variables

Ada di `server/.env.example`; salin ke `server/.env`.

- `DATABASE_URL` — connection string Neon/PostgreSQL (wajib).
- `DB_ECHO` — log SQL (default false).
- `SESSION_EXPIRE_DAYS`, `SESSION_ABSOLUTE_DAYS`, `SESSION_UPDATE_AGE_HOURS` — kebijakan sesi.
- `EMAIL_VERIFICATION_EXPIRE_MINUTES`, `MAGIC_LINK_EXPIRE_MINUTES`, `OTP_EXPIRE_MINUTES`, `OTP_MAX_ATTEMPTS`, `PASSWORD_RESET_EXPIRE_MINUTES`.
- `EMAIL_BACKEND` (`console`/`resend`), `RESEND_API_KEY`, `EMAIL_FROM`.
- `MOBILE_DEEP_LINK_BASE` — default `dapurkos://auth`.
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URI`.

Jangan pernah menampilkan isi `.env` di chat/log.

## Performance, Loading & Error States

- Semua I/O database async; jangan memblokir event loop. Argon2 dijalankan via threadpool.
- Query wajib dibatasi (pagination/limit) saat menyentuh data user.
- Timeout pada panggilan keluar (`httpx`, 10 detik).
- Error auth seragam: jangan membedakan "email tidak ada" dan "password salah".
- Status: `400` token/kode invalid, `401` kredensial/sesi invalid, `409` email sudah terdaftar, `429` rate limit (+ `Retry-After`), `503` OAuth belum dikonfigurasi.
- Endpoint domain server dan integrasi repository mobile sudah tersedia untuk pantry, resep/rekomendasi/favorit, meal plan, cooked log, dan profil.
- Mobile wajib punya state loading/error/empty untuk request auth dan domain (loading bar + toast error overlay + empty state); jangan menampilkan spinner tanpa batas.

## Anti-Patterns (Strict Do / Don't)

Do:

- Baca `docs/`, plan, dan `git status` dulu sebelum mengubah apa pun.
- Jaga perubahan tetap kecil dan sesuai struktur `api/routes` → `services` → `models`.
- Pakai `AppError` untuk error domain; validasi input di Pydantic.
- Hash semua token sebelum disimpan; bandingkan OTP dengan `hmac.compare_digest`.
- Jalankan `uv run pytest` dan `alembic check` sebelum commit.
- Hormati pekerjaan belum commit milik user; jangan hapus atau timpa.

Don't:

- Jangan memutuskan sendiri pertanyaan produk/desain yang masih terbuka; tanya user.
- Jangan menambah tabel/schema domain sebelum auth selesai (arahan user).
- Jangan menulis docstring/komentar penjelas di file Python baru; boilerplate Alembic tetap.
- Jangan menyimpan token/password plaintext di DB, log, atau URL log.
- Jangan memakai JWT untuk sesi kita sendiri atau beralih ke scrypt/bcrypt.
- Jangan memberi prefix `auth_` pada nama tabel di schema `auth`.
- Jangan memakai `D:\` atau path lama; disk sekarang hanya `C:`.
- Jangan meng-commit `.env`, `.venv`, atau artefak build.
