# Dapur Kos

Aplikasi resep rumahan/anak kos yang berangkat dari stok bahan milik tiap akun.

## Isi repo

```
dapur-kos/
├── docs/
│   ├── prd/      PRD produk
│   └── specs/    spesifikasi teknis
├── design/       design system, prototype FigCraft (49 frame), referensi visual
├── server/       FastAPI — saat ini masih scaffold health-check
│                 target: SQLAlchemy 2.0 async + Alembic + PostgreSQL
├── mobile/       Flutter — 49 layar MVVM memakai widget bawaan (tanpa paket tambahan)
│                 Model + ViewModel (ChangeNotifier) + View (InheritedNotifier)
└── web/          SvelteKit, landing page (rencana, belum dibuat)

Catatan: `mobile/web/` adalah hasil `flutter create --platforms web .` untuk menjalankan
aplikasi Flutter di browser; beda dengan folder `web/` di root yang masih rencana SvelteKit.
```

Satu git untuk seluruh proyek. Tidak memakai Turborepo; setiap aplikasi memakai toolchain dan lockfile sendiri.

## Menjalankan

Prasyarat: Python 3.12+, uv, Flutter SDK, Node.js (untuk `web/`).

```bash
make server-install    # uv sync di server/ (tersedia)
make server-dev        # fastapi dev (tersedia: GET /)
# server-migrate, server-seed, server-test: target ada, modul Alembic/app.seed/pytest belum dibuat
make mobile-get
make mobile-test       # 5 test lolos
make mobile-analyze    # No issues found
# web-dev / web-build menunggu folder web/ dibuat
```

## Konfigurasi server

Saat backend diimplementasikan, salin `server/.env.example` (belum ada di repo saat ini) ke `server/.env` dan isi:

- `DATABASE_URL` — connection string Neon (PostgreSQL).
- `JWT_SECRET` — rahasia untuk menandatangani token.

File `.env` tidak boleh masuk git. Migration dijalankan sebagai langkah terpisah saat deploy, bukan pada setiap request.

## Dokumen

- `docs/prd/2026-12-19-dapur-kos-prd.md` — requirements dan kriteria sukses.
- `docs/specs/2026-12-19-fondasi-data-spec.md` — keputusan fondasi data dan relasi.
