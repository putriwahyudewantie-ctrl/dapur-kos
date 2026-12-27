# Draf Rencana: Web Landing Page & Dashboard Admin (`web/`)

> Status: **Usulan / Draf** (27 Des 2026). Belum diimplementasikan. Jangan menambah kode `web/` atau RBAC admin sebelum keputusan terbuka di bawah disetujui dan `AGENTS.md` diperbarui.

## 1. Latar Belakang & Tujuan

Saat ini Dapur Kos hanya punya `server/` (FastAPI) dan `mobile/` (Flutter). Katalog bersama (16 bahan, 5 konversi, 4 resep) hanya bisa ditambah lewat file seed `server/app/seed_data/catalog.py` (`uv run python -m app.seed`), yang sifatnya *insert-only* (belum mendukung edit/upsert maupun `recipe_images`).

Kebutuhan ke depan:
- Satu web app di folder **`web/`** (bukan `admin/`) yang merangkap **landing page showcase** dan **dashboard admin CRUD katalog**.
- Perubahan data katalog (resep, bahan, alias, konversi, foto) cukup lewat dashboard → otomatis muncul di aplikasi mobile tanpa build ulang APK.

## 2. Struktur Folder & Stack (Usulan)

Tetap satu git dengan toolchain & lockfile terpisah (tanpa Turborepo):

```text
dapur-kos/
├── docs/
├── design/
├── server/   # FastAPI + SQLAlchemy async + Alembic (+ endpoint /admin/*)
├── mobile/   # Flutter (aplikasi user)
└── web/      # SvelteKit (landing page + dashboard admin, lockfile sendiri)
```

Alasan memilih **SvelteKit** dibanding Vite+Svelte polos atau native JS:
- Mendukung routing & layout terpisah (`/` publik vs `/admin/*` terproteksi).
- Halaman landing page bisa di-prerender agar ringan dan SEO-friendly.
- Form CRUD resep (baris dinamis bahan + takaran + satuan, langkah berurutan, preview foto) jauh lebih rapi daripada manipulasi DOM manual.

Alternatif sementara jika belum ingin menambah toolchain Node: perbarui `server/app/seed.py` agar mendukung upsert + `recipe_images`, atau pakai OpenAPI `/docs` setelah endpoint `/admin/*` tersedia.

## 3. Pembagian Route di `web/`

- **`/`** — Landing page & showcase aplikasi Dapur Kos (fitur utama, preview layar, link unduh APK).
- **`/login`** — Login admin memakai endpoint `/auth/login` yang sudah ada.
- **`/admin`** — Ringkasan agregat (total bahan, total resep, resep tanpa foto, total akun terdaftar).
- **`/admin/ingredients`** — CRUD bahan master (`name`, `base_unit`) dan alias (`baput` → `Bawang putih`).
- **`/admin/conversions`** — CRUD konversi satuan global (`kg → g`) dan per bahan (`1 iket kangkung = 100 gram`).
- **`/admin/recipes`** — CRUD resep (judul, porsi, `source_reference`, baris bahan + takaran + satuan, langkah berurutan, `recipe_images`).

## 4. Perubahan Backend yang Diperlukan (`server/`)

1. **RBAC minimal:** tambah kolom `role` (mis. `user` / `admin`, default `user`) pada `auth.users` lewat migrasi Alembic baru, plus dependency `require_admin` di `app/core/deps.py`.
2. **Promosi admin pertama:** script CLI mandiri di `server/scripts/` (jangan menaruh akun/password admin di seed).
3. **Endpoint CRUD `/admin/*`** (mengikuti vertical slice `api/routes` → `services` → `repositories` → `models`, semua error lewat `AppError`):
   - `GET/POST/PATCH/DELETE /admin/ingredients` (+ kelola alias).
   - `GET/POST/PATCH/DELETE /admin/conversions`.
   - `GET/POST/PATCH/DELETE /admin/recipes` (+ langkah, bahan resep, dan `recipe_images`).
   - `GET /admin/summary` (statistik agregat saja).
4. **CORS produksi:** pindahkan konfigurasi CORS origin `web/` ke `app/main.py` berbasis env var (saat ini CORS baru dipasang di `server/dev_server.py`).
5. **Auth web:** pakai bearer opaque session dari `/auth/login`; jangan menyimpan token di URL/log.

## 5. Invarian Privasi & Domain

- Admin **hanya** mengelola **katalog bersama** (`ingredients` dengan `owner_id IS NULL`, `ingredient_aliases`, `ingredient_conversions`, `recipes`, `recipe_ingredients`, `recipe_steps`, `recipe_images`).
- Admin **tidak** mengakses atau mengubah `pantry_items`, bahan pribadi (`ingredients.owner_id IS NOT NULL`), meal plan, atau riwayat masak milik user.
- Stok bahan tetap dikelola penuh oleh pemilik akun masing-masing di aplikasi mobile.
- Menghapus bahan master yang masih direferensikan resep/stok harus ditolak atau ditangani eksplisit (bukan cascade senyap yang merusak data user).

## 6. Keputusan Terbuka (Sebelum Implementasi)

- [ ] **Strategi penyimpanan foto resep:** input URL eksternal saja di MVP, atau upload file ke object storage (mis. S3/R2/Supabase Storage)?
- [ ] **Mode deploy `web/`:** static prerender/SPA atau Node/adapter SSR SvelteKit?
- [ ] **Manajemen token di web:** `httpOnly` cookie khusus admin atau bearer token di memory/storage?
- [ ] **Pembaruan `AGENTS.md`:** revisi bagian *Role* dan *Ditolak / ditunda* saat pengerjaan `web/` resmi dimulai.
- [ ] **Urutan pengerjaan:** disarankan setelah MVP 1 mobile di-commit dan uji end-to-end beres.
