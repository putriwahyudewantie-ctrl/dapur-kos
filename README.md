# Dapur Kos

Aplikasi resep rumahan/anak kos yang berangkat dari stok bahan milik tiap akun.

## Isi repo

```
dapur-kos/
├── docs/
│   ├── prd/      PRD produk
│   └── specs/    spesifikasi teknis
├── design/       design system, prototype FigCraft (49 frame), referensi visual
├── server/       FastAPI + SQLAlchemy 2.0 async + Alembic + PostgreSQL
│                 auth custom dan endpoint domain tersedia; seed katalog bersama
├── mobile/       Flutter — MVVM terhubung penuh ke API auth & domain
│                 (stok, rekomendasi, favorit, planner aktif/draf, cooked log, profil)
└── web/          SvelteKit, landing page (rencana, belum dibuat)

Catatan: `mobile/web/` adalah hasil `flutter create --platforms web .` untuk menjalankan
aplikasi Flutter di browser; beda dengan folder `web/` di root yang masih rencana SvelteKit.
```

Satu git untuk seluruh proyek. Tidak memakai Turborepo; setiap aplikasi memakai toolchain dan lockfile sendiri.

## Menjalankan

Prasyarat: Python 3.12+, uv, Flutter SDK, Node.js (untuk `web/`).

Di Windows, klik 2x file di root tanpa perlu install GNU Make atau `cd` manual:

- `server-run.bat` — menyalakan server API di `http://localhost:8000`
- `mobile-run.bat` — pilih Flutter di Web (Edge), Emulator Android, atau HP lewat kabel

Atau jalankan langsung di terminal:

```bash
cd server
uv sync
uv run alembic upgrade head
uv run python -m app.seed
uv run fastapi dev app/main.py

cd ../mobile
flutter pub get
flutter run -d edge
```

Perintah lain yang tadinya ada di Makefile:

```bash
cd server && uv run pytest
cd mobile && flutter test
cd mobile && flutter analyze
```

## Konfigurasi server

Salin `server/.env.example` ke `server/.env` dan isi:

- `DATABASE_URL` — connection string Neon (PostgreSQL).
- Variabel sesi, email, dan OAuth Google sesuai `server/.env.example` (lihat `AGENTS.md`). Autentikasi memakai opaque session token, bukan JWT.

File `.env` tidak boleh masuk git. Migration dijalankan sebagai langkah terpisah saat deploy, bukan pada setiap request.

Seed tidak membuat akun maupun data milik pengguna. Mobile memakai API server untuk auth maupun seluruh domain (stok, resep, rekomendasi, favorit, planner aktif/draf, riwayat masak, dan profil). Ringkasan endpoint server tersedia di [server/README.md](server/README.md), panduan mobile di [mobile/README.md](mobile/README.md).

## Dokumen

- `docs/prd/2026-12-19-dapur-kos-prd.md` — requirements dan kriteria sukses.
- `docs/specs/2026-12-19-fondasi-data-spec.md` — keputusan fondasi data dan relasi.
