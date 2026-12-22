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
│                 auth custom selesai; model domain & migrasi ada; endpoint domain menyusul
├── mobile/       Flutter — 50 layar MVVM memakai widget bawaan (tanpa paket tambahan)
│                 Model + ViewModel (ChangeNotifier) + View (InheritedNotifier); repository mock
└── web/          SvelteKit, landing page (rencana, belum dibuat)

Catatan: `mobile/web/` adalah hasil `flutter create --platforms web .` untuk menjalankan
aplikasi Flutter di browser; beda dengan folder `web/` di root yang masih rencana SvelteKit.
```

Satu git untuk seluruh proyek. Tidak memakai Turborepo; setiap aplikasi memakai toolchain dan lockfile sendiri.

## Menjalankan

Prasyarat: Python 3.12+, uv, Flutter SDK, Node.js (untuk `web/`).

```bash
make server-install    # uv sync di server/
make server-dev        # fastapi dev (GET / + /auth/*)
make server-migrate    # alembic upgrade head (2 migrasi: auth + domain)
make server-test       # pytest auth + email
# server-seed menunggu app/seed.py diisi
make mobile-get
make mobile-test       # flutter test
make mobile-analyze    # flutter analyze
# web-dev / web-build menunggu folder web/ dibuat
```

## Konfigurasi server

Salin `server/.env.example` ke `server/.env` dan isi:

- `DATABASE_URL` — connection string Neon (PostgreSQL).
- Variabel sesi, email, dan OAuth Google sesuai `server/.env.example` (lihat `AGENTS.md`). Autentikasi memakai opaque session token, bukan JWT.

File `.env` tidak boleh masuk git. Migration dijalankan sebagai langkah terpisah saat deploy, bukan pada setiap request.

## Dokumen

- `docs/prd/2026-12-19-dapur-kos-prd.md` — requirements dan kriteria sukses.
- `docs/specs/2026-12-19-fondasi-data-spec.md` — keputusan fondasi data dan relasi.
