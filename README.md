# Dapur Kos

Aplikasi resep rumahan/anak kos yang berangkat dari stok bahan milik tiap akun.

## Isi repo

```
dapur-kos/
├── docs/
│   ├── prd/      PRD produk
│   └── specs/    spesifikasi teknis
├── server/       FastAPI + SQLAlchemy 2.0 async + Alembic + PostgreSQL
├── mobile/       Flutter (Riverpod, Dio, go_router, flutter_secure_storage)
└── web/          SvelteKit, landing page (rencana, belum dibuat)
```

Satu git untuk seluruh proyek. Tidak memakai Turborepo; setiap aplikasi memakai toolchain dan lockfile sendiri.

## Menjalankan

Prasyarat: Python 3.12+, uv, Flutter SDK, Node.js (untuk `web/`).

```bash
make server-install    # uv sync di server/
make server-migrate    # alembic upgrade head
make server-seed       # isi katalog awal
make server-test       # pytest
make server-dev        # fastapi dev

make mobile-get
make mobile-test
make mobile-analyze

make web-dev           # setelah folder web/ dibuat
make web-build
```

## Konfigurasi server

Salin `server/.env.example` ke `server/.env` dan isi:

- `DATABASE_URL` — connection string Neon (PostgreSQL).
- `JWT_SECRET` — rahasia untuk menandatangani token.

File `.env` tidak boleh masuk git. Migration dijalankan sebagai langkah terpisah saat deploy, bukan pada setiap request.

## Dokumen

- `docs/prd/2026-12-19-dapur-kos-prd.md` — requirements dan kriteria sukses.
- `docs/specs/2026-12-19-fondasi-data-spec.md` — keputusan fondasi data dan relasi.
