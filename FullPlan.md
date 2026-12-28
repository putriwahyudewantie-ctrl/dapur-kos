# FullPlan — Dapur Kos: Arah Produksi & Arsitektur Local-First

> **Status: Keputusan final hasil diskusi (29 Des 2026).** File ini adalah sumber kebenaran arah rombak, ditulis agar agentic baru (context window baru) tidak kehilangan tujuan, alasan, maupun batas keputusan. Baca `AGENTS.md`, `docs/prd/2026-12-19-dapur-kos-prd.md`, `docs/specs/2026-12-19-fondasi-data-spec.md`, dan `docs/specs/2026-12-27offline.md` alongside file ini. **Bila ada kontradiksi, `FullPlan.md` mengikat untuk arah rombak ini, dan dokumen lama wajib direvisi mengikuti file ini.**

---

## 0. Ringkasan Eksekutif

Dapur Kos berubah dari **aplikasi server-centric (akun wajib, semua data di Neon Postgres)** menjadi **aplikasi local-first (privasi di perangkat, offline by default)** dengan **server yang tetap ada tetapi perannya menyempit**.

- **Source of truth sehari-hari = perangkat (SQLite).** Stok, bahan pribadi, rencana, riwayat masak, dan favorit lokal hidup di HP pengguna.
- **Server (FastAPI + Neon Postgres) tetap ada untuk 4 hal:** (1) auth opsional, (2) katalog global yang dikelola admin, (3) agregat favorit global untuk "Resep unggulan", (4) brankas backup JSON per akun ("Drive versi Postgres").
- **Login bukan lagi gerbang masuk.** Aplikasi dibuka langsung ke `Beranda` dengan katalog bawaan; login hanya opsional dari `Profil` untuk sinkron backup / ganti HP / ikut menyumbang favorit global.
- **Rombak dilakukan sekali jalan di branch `local-first` (worktree Orca baru), lalu di-merge ke `main`**, dengan **Neon Database Branch** `local-first-dev` sebagai pasangan DB agar `production` aman.
- **Satu-satunya tabel server baru: `public.user_backups`.** Tidak ada perubahan destruktif pada schema lama saat cutover.

Motivasi: observasi terhadap aplikasi Play Store sejenis (habit tracker, pencatat keuangan, catatan resep) yang kebanyakan local-only + export/import, privasi terjaga, offline, dan instan. Arsitektur awal yang web-centric **bukan salah secara teknis**, tetapi *mismatch* dengan preferensi produk yang baru disadari: pengguna tidak ingin wajib punya akun dan tidak ingin tiap ubah stok menunggu round-trip ke database server.

---

## 1. Daftar Keputusan (Final, Jangan Dinegosiasi Ulang Tanpa User)

| # | Keputusan | Alasan / Rincian |
|---|---|---|
| D1 | **Pindah ke Opsi B: local-first murni untuk data user** | Data pribadi tidak keluar dari HP kecuali user memilih login + sinkron. Bukan "tanpa server", tapi server bukan lagi source of truth data user. |
| D2 | **Opsi A (optimistic UI + cache di atas server-centric) DITOLAK** | Menambah lapisan kompleksitas di kode yang sudah jalan tanpa mengubah masalah mendasarnya (data tetap di server). |
| D3 | **Opsi C (auto-merge event log multi-HP) TIDAK dibangun sekarang** | Terlalu berat; untuk pengguna 1 HP tidak ada konflik sama sekali. Konflik HP kedua diselesaikan dengan **konfirmasi eksplisit**, bukan auto-merge. |
| D4 | **Auth dipertahankan, tapi opsional** | Kode `/auth/*`, Argon2id, sesi, OTP, OAuth, email, rate limit tetap ada di server. Mobile tidak lagi mewajibkannya saat pertama buka. |
| D5 | **"Resep unggulan" (favorit global lintas akun) DIPERTAHANKAN, minimal** | Tetap memakai satu tabel `recipe_favorites` yang diisi dari akun yang login. **Tidak** memengaruhi urutan rekomendasi deterministik berbasis stok. Konsekuensi jujur: yang menyumbang suara global hanya pengguna yang login; perlu catatan kecil di UI agar tidak menyesatkan. |
| D6 | **Backup ke server = JSON polos, TIDAK dienkripsi** | Keputusan eksplisit user untuk menyederhanakan cutover. Server menyimpan & mengembalikan blob tanpa membaca isinya. Enkripsi + kunci pemulihan ditunda. |
| D7 | **Format kanonik = JSON; CSV opsional** | `user_backups.payload` dan export/import manual memakai **format JSON yang sama** (satu mekanisme pemulihan). CSV hanya opsional untuk ekspor daftar stok yang enak dibaca di spreadsheet, **bukan** jalur backup penuh karena tidak menampung relasi & tipe data. |
| D8 | **Katalog lokal = bundle JSON terisi + update berbasis versi** | Bundle awal **sudah berisi** snapshot katalog seed (16 bahan, 5 konversi, 4 resep), **bukan JSON kosong**. Saat online, cek `GET /catalog/version` (ringan); unduh `GET /catalog` hanya bila versi naik → admin update tanpa rebuild APK. Bundle dan hasil fetch menulis ke **satu store katalog lokal** yang sama. Bukan fetch tiap kali buka. |
| D9 | **Stok TIDAK dibundle** | First launch = stok kosong, empty state `Dapur masih kosong` tetap sesuai PRD. User mengisi sendiri. |
| D10 | **Rombak sekali jalan di branch `local-first` (worktree Orca), lalu merge ke `main`; server TIDAK dicabut** | Semua perubahan koheren dalam satu pass di satu branch kerja, bukan migrasi bertahap, bukan hapus `server/`. `FullPlan.md` dan `orca.yaml` di-commit ke `main` lebih dulu agar worktree baru mewarisi keduanya. |
| D11 | **Branching DB memakai Neon Database Branch** | Neon mendukung copy-on-write branch (dialog *Create new branch* → **Branch data and schema**, parent `production`, auto-delete mis. 7 hari). Selama pengembangan & uji di worktree `local-first`, `DATABASE_URL` di `server/.env` diarahkan ke **branch Neon terisolasi** `local-first-dev`; setelah terverifikasi & merge, migrasi yang sama dijalankan ke `production`. |
| D12 | **Tidak ada auto-merge dua HP** | Saat login di perangkat kedua, tampilkan keputusan sadar: *"Pulihkan data dari server ke HP ini"* atau *"Jadikan HP ini sumber baru (timpa server)"*. Event-log/idempotency key untuk multi-HP aktif ditunda. |

---

## 2. Klasifikasi Data (Pemisahan Global vs User)

Istilah penting: **"stok global" yang sempat disebut bukan stok, melainkan master bahan/katalog.** Stok selalu milik user.

### 2.1 Data Global Aplikasi (milik bersama, dikelola admin, dibaca semua perangkat)

- Master bahan (`ingredients`: nama, `base_unit`)
- Alias bahan (`ingredient_aliases`, mis. `baput` → `Bawang putih`)
- Konversi satuan (`ingredient_conversions`: global & per-bahan, mis. `1 iket kangkung = 100 gram`)
- Resep + takaran + porsi + sumber referensi (`recipes`, `recipe_ingredients`)
- Langkah memasak (`recipe_steps`)
- Foto katalog (`ingredient_images`, `recipe_images` — URL/fallback)
- Versi katalog (`catalog_version` / `catalog_meta`)

**Lokasi:** tabel `public.*` di Neon (ditulis admin `web/`) → **salinan lokal read-only di HP** (bundle + update versi).

### 2.2 Data User (privat, source of truth = perangkat)

- Jumlah stok: nilai asli + satuan input + nilai ternormalisasi + satuan dasar
- Bahan pribadi (di luar katalog)
- Rencana (`active` / `draft`) + entri per tanggal + porsi
- Riwayat masak (`cooked_log`, termasuk undo)
- Favorit hati lokal (daftar `Resep favorit`)
- Profil lokal (nama; email mengikuti akun bila login)

**Lokasi:** SQLite di perangkat. Saat login + sinkron, **satu blob JSON** dikirim ke `public.user_backups` milik `user_id` itu. Tidak ada baris stok/rencana yang bisa di-query di server lagi.

---

## 3. Arsitektur Target

### 3.1 Diagram Alur Data

```text
Admin web/ ──CRUD──► Neon: katalog global (+ naikkan catalog_version)
                          │  GET /catalog/version  (tanpa auth, ringan)
                          │  GET /catalog          (hanya bila versi naik)
                          ▼
                     Mobile: Katalog DB lokal  ──┐
                       (bundle terisi + salinan)  ├── scoring & simulasi di Dart ──► UI
Mobile: User DB (SQLite) ────────────────────────┘
        ▲    │
        │    ├─ export / import JSON penuh (manual, tanpa akun)
        │    ├─ export CSV stok (opsional)
        │    └─ login + sinkron ──PUT /backups (JSON polos)──► Neon: user_backups
        │                                                       (opaque, tidak dibaca server)
        └─ pull-on-login (akun lama) ──► endpoint domain lama ──► SQLite + user_backups

Mobile: toggle hati (saat login) ──► Neon: recipe_favorites ──► GET /recipes/featured
                                                                 ("Resep unggulan")
```

### 3.2 Mobile (`mobile/`)

Pola **MVVM tanpa package state** dipertahankan: `data/` → `viewmodels/` (`AppViewModel` `ChangeNotifier`) → `ui/` (`AppScope` `InheritedNotifier`), view tidak mengubah repository langsung.

Lapisan `data/` target:

| Komponen | Peran |
|---|---|
| `CatalogStore` (SQLite / aset JSON) | Salinan read-only katalog global; diisi dari bundle saat first launch, diperbarui dari `GET /catalog`. Satu sumber baca katalog. |
| `UserStore` (SQLite, mis. `drift`/`sqflite`) | **Source of truth** data user. Tabel: `pantry_items`, `personal_ingredients`, `meal_plans`, `meal_plan_entries`, `cooked_log`, `local_favorites`, `sync_meta`. Constraint `UNIQUE(meal_plan_entry_id)` pada `cooked_log`, transaksi untuk pemotongan stok & undo. |
| `LocalDomainRepository` | Implementasi baru dari `abstract class DomainRepository` yang **sudah ada** di `data/domain_repository.dart`. Semua kalkulasi domain pindah ke sini/Dart: normalisasi alias & satuan, scoring deterministik, simulasi planner kumulatif, pemotongan stok sekali per entry, undo sekali. |
| `CatalogService` | Cek `GET /catalog/version` saat online, tarik `GET /catalog` bila lebih baru, tulis ke `CatalogStore`; menangani offline tanpa error. |
| `ExportImportService` | Export/import satu file JSON (struktur identik dengan `user_backups.payload`); opsional ekspor CSV stok. Validasi `schema_version` saat import sebelum menimpa data. |
| `BackupService` | Saat login + sinkron aktif: `PUT /backups` (upload JSON lokal) dan `GET /backups` (download). Konfirmasi eksplisit pada perangkat kedua. |
| `ApiClient` + `AuthRepository` | Dipertahankan, dipakai untuk auth, katalog, favorit global, backup, dan cutover akun lama. |

Lapisan `viewmodels/` & `ui/`:

- `AppViewModel` membaca/menulis ke `LocalDomainRepository`, tidak lagi menunggu HTTP untuk mutasi stok/rencana.
- `ui/routes.dart`: **`Beranda` jadi layar pertama** setelah install (tidak ada gerbang login). `auth_screens.dart` dipindah menjadi opsi dari `Profil` → sheet/pop-up in-page, sesuai aturan `AGENTS.md`.
- Menu `Profil` (disesuaikan): kartu akun (→ sheet `Ubah profil` / `Masuk & sinkron` bila belum login), `Sinkronkan data` (opsional, dengan status terakhir sinkron), `Riwayat masak`, `Ekspor / Impor data`, `Akun & keamanan`, `Tentang normalisasi`, `Keluar`. Tidak mengulang `Resep favorit` (tab `Resep`) maupun `Stok` (dari `Beranda`).
- Seluruh aturan UI `AGENTS.md` tetap berlaku: kanvas `#FAF1E8`, aksi `#F2C96B`, terracotta `#A8442F` hanya peringatan, kartu radius 24px, satu aksi kuning per layar, tab `Beranda · Resep · Rencana · Profil`, `Dapur`/`Stok` bukan tab, aksi wajib pop-up in-page (`BottomDrawer` / `showAppPopup` + `Material(type: MaterialType.transparency)` + scrim), toast error/sukses global, guard anti klik ganda (`_runExclusive` + `NeuButton.busy`), tanpa status bar/home indicator yang digambar, tanpa chip filter/expiry/tanggal beli, cari stok inline + urutan ASC/DESC berbasis satuan dasar, saturasi nama kanonik + alias, satuan tanpa konversi dipertahankan apa adanya.

### 3.3 Server (`server/`)

Lapisan `api/routes` → `services` → `repositories` → `models`, `schemas` sebagai kontrak, `AppError` → envelope `{"error":{"code","message","details"}}`, `get_session`, `get_auth_context`. Python tanpa docstring/komentar penjelas (kecuali boilerplate Alembic).

**Scheme `auth` — TIDAK berubah:** `users`, `accounts`, `sessions`, `verifications`. Semua endpoint `/auth/*` dipertahankan.

**Scheme `public` — katalog + favorit global TIDAK berubah:**
`ingredients`, `ingredient_aliases`, `ingredient_conversions`, `ingredient_images`, `recipes`, `recipe_ingredients`, `recipe_steps`, `recipe_images`, `recipe_favorites`.
Tambah mekanisme versi katalog (mis. tabel `catalog_meta` dengan `version`, dinaikkan setiap admin CRUD katalog; implementasi detail dipilih saat coding, yang penting `GET /catalog/version` murah & deterministik).

**Tabel BARU (satu-satunya):**

```sql
public.user_backups (
  user_id     uuid PRIMARY KEY REFERENCES auth.users(id),
  payload     jsonb NOT NULL,   -- JSON polos seluruh data user, tidak diparse server
  updated_at  timestamptz NOT NULL
);
```

Isi `payload` (kontrak versi 1):

```json
{
  "schema_version": 1,
  "pantry": [],
  "personal_ingredients": [],
  "meal_plans": [],
  "cooked_log": [],
  "favorites": [],
  "exported_at": "2026-12-29T00:00:00Z"
}
```

**Tabel lama yang berhenti dipakai mobile (tahan dulu, DROP di migrasi terakhir):**
`pantry_items`, `meal_plans`, `meal_plan_entries`, `cooked_log`, serta kolom `ingredients.owner_id`. Endpoint domain lama tetap hidup sementara untuk **pull-on-login cutover** akun lama.

### 3.4 Kontrak Endpoint Target

| Method | Path | Auth | Peran |
|---|---|---|---|
| `GET` | `/catalog/version` | tidak | Versi katalog global (ringan) |
| `GET` | `/catalog` | tidak | Snapshot lengkap katalog global (bahan, alias, konversi, resep, langkah, foto) |
| `GET` | `/backups` | bearer | Ambil blob backup akun ini (`user_id` dari token) |
| `PUT` | `/backups` | bearer | Simpan/timpa blob backup akun ini |
| `PUT` / `DELETE` | `/recipes/{id}/favorite` | bearer | Toggle hati → sumber "Resep unggulan" |
| `GET` | `/recipes/featured` | tidak | Resep unggulan dari agregat `recipe_favorites` |
| `/auth/*`, `GET/PATCH /users/me` |existing| bearer/opsional | Login opsional & profil akun |
| `/pantry`, `/meal-plans`, `/cooked-logs`, `/ingredients` |existing| bearer | **Hanya untuk cutover**; dimatikan setelah masa tunggu |

Semua endpoint per akun wajib memakai `AuthContext.user` dan tidak menerima `user_id` dari client. Server **tidak pernah** membaca, memvalidasi isi semantik, atau meng-query per-bahan `user_backups.payload` — hanya menyimpan dan mengembalikan JSON milik `user_id` tersebut.

---

## 4. Invariant Domain (Versi Revisi)

Invariant lama tetap dipertahankan **di mana pun data user diproses**, yaitu di perangkat:

1. **Data user berada di perangkat Pemilik.** Di server hanya ada satu blob `user_backups` yang di-scoped `user_id`; tidak ada query lintas akun terhadap isinya.
2. **Bahan pribadi tidak pernah menaikkan skor resep akun lain** dan tidak terlihat akun lain (secara alami benar karena tidak keluar dari HP; saat sinkron pun tetap terenkapsulasi dalam blob akun sendiri).
3. **Rekomendasi deterministik:** rasio bahan tersedia / total bahan dengan tie-break judul stabil, dihitung di Dart dari `CatalogStore` + `UserStore`. Tanpa ML/embedding. `recipe_favorites` global **tidak** memengaruhi urutan ini.
4. **Planner bersifat simulasi:** pratinjau dan perubahan rencana tidak mengubah stok.
5. **Pengurangan stok hanya lewat `cooked_log` lokal, satu kali per `meal_plan_entry_id`** (`UNIQUE` di SQLite), transaksional; undo mengembalikan stok sekali dan undo ulang ditolak.
6. **Satuan dinormalisasi ke satuan dasar saat disimpan;** nilai asli tetap disimpan dan ditampilkan berdampingan. Satuan tanpa konversi (mis. `botol`) dipertahankan apa adanya, dikelompokkan per bahan (`PantryGroup`).
7. **Nama bahan dikenali lewat kunci kanonik** (huruf kecil tanpa spasi) + alias katalog (`Madu` = `madu` = `M adu`; `baput` → `Bawang putih`).
8. **Favorit global** hanya dari akun yang login, terpisah dari favorit lokal, tidak mengubah rekomendasi.
9. **Admin `web/` hanya mengelola katalog bersama** (`ingredients` dengan `owner_id IS NULL`, alias, konversi, resep, langkah, foto). Admin **dilarang** mengakses `user_backups`, `auth` data user, atau data lokal perangkat.

---

## 5. Rencana Eksekusi Sekali Jalan (branch `local-first` → `main`)

### Fase 0 — Pengamanan, Commit Config & Branch Neon
1. **Dump / snapshot Neon `production`** sebelum perubahan apa pun.
2. Commit `FullPlan.md` dan `orca.yaml` ke `main`, lalu buat worktree: `orca worktree create --name local-first --parent-worktree active --json`. Worktree baru mewarisi kedua file itu dan me-link `mobile/build` + `server/.venv` sesuai `orca.yaml`.
3. Buat **Neon Database Branch** dari `production` dengan opsi **"Branch data and schema"** (auto-delete mis. 7 hari), bernama `local-first-dev`. Pasang connection string branch ke `server/.env` di worktree `local-first` (**jangan pernah commit/print `.env`**).
4. Pastikan `uv run pytest` dan `uv run alembic check` hijau di branch sebelum mulai.

### Fase 1 — Server (additif, tanpa destruktif)
1. Model baru `UserBackup` di `server/app/models/`, daftarkan di `app/models/__init__.py`.
2. Mekanisme `catalog_version` + `GET /catalog/version`, `GET /catalog` (tanpa auth, query dibatasi, respons deterministik).
3. `GET /backups`, `PUT /backups` (bearer, `AuthContext.user`, payload discriminator/validasi ukuran wajar, tanpa interpretasi isi).
4. Pertahankan `/auth/*`, `/recipes/featured`, `PUT/DELETE /recipes/{id}/favorite`, dan endpoint domain lama untuk cutover.
5. `uv run alembic revision --autogenerate -m "add user_backups and catalog version"` → **review file migrasi** → `uv run alembic upgrade head` → `uv run alembic check` → `uv run pytest` (tambah test HTTP untuk katalog & backup, termasuk isolasi `user_id`).

### Fase 2 — Mobile (Inti Rombak)
1. Tambah dependency SQLite (`drift`/`sqflite`) di `mobile/pubspec.yaml`; jalankan `flutter pub get`.
2. Bundle `assets/catalog/seed_catalog.json` (dari `server/app/seed_data/catalog.py`: 16 bahan, 5 konversi, 4 resep + langkah + URL foto bila ada).
3. Bangun `CatalogStore` + `UserStore` (skema SQLite + migrasi skema lokal berbasis `schema_version`).
4. Pindahkan logika domain dari server ke `LocalDomainRepository` (implementasi `DomainRepository` yang sudah ada): normalisasi alias/satuan, scoring, simulasi planner, cooked log + undo. Pertahankan 50 skenario deterministik sebagai test Dart.
5. `CatalogService` (cek versi + update lokal, offline-safe), `ExportImportService` (JSON kanonik; CSV opsional), `BackupService` (login + sinkron dengan konfirmasi eksplisit di HP kedua).
6. `AppViewModel`: baca/tulis lokal; `restoreSession()` tidak lagi memblokir `Beranda`; sinkron backup di belakang layar hanya bila sesi aktif.
7. `ui/routes.dart`: `Beranda` first launch; auth jadi opsi di `Profil`; sesuaikan copy UI (penanda status sinkron, katalog diperbarui, favorit global dari akun tersinkron).
8. `flutter analyze` 0 error/warning, `flutter test` hijau (inject fake `LocalDomainRepository`/`UserStore`, tanpa server).

### Fase 3 — Cutover & Dokumentasi
1. **Pull-on-login:** saat akun lama login pertama kali pasca-update, tarik `/pantry`, `/meal-plans`, `/cooked-logs`, `/recipes/favorites` → tulis ke SQLite + upload `user_backups`. Jika sudah ada data lokal, minta konfirmasi eksplisit (jangan timpa diam-diam).
2. **Uji end-to-end manual:**
   - Install baru offline → `Beranda` langsung jadi + katalog terisi + stok kosong → tambah/ubah/hapus stok instan → rekomendasi → rencana aktif/draf → tandai masak → stok berkurang sekali → undo → export/import JSON.
   - Login → backup terkirim → logout → login/HP kedua → konfirmasi pulihkan/timpa → data kembali utuh.
   - Admin ubah resep di `web/` → `catalog_version` naik → buka aplikasi online → katalog ter-update **tanpa rebuild APK**.
   - Toggle hati → "Resep unggulan" berubah, urutan rekomendasi tetap murni stok.
3. **Revisi dokumen:** `AGENTS.md` (overview, invariant, UI auth entry, data fetching, testing seam), `docs/prd/2026-12-19-dapur-kos-prd.md` (story 1, 16, 26; arsitektur; keamanan & privasi; non-goals sinkronisasi offline), `docs/specs/2026-12-19-fondasi-data-spec.md` (status & kontrak), `docs/specs/2026-12-27offline.md` (dari "server source of truth" → "perangkat source of truth + server backup"), `docs/specs/2026-12-27-web-landing-admin-spec.md` (pastikan admin dilarang mengakses `user_backups`), dan `design/flow.md` bila alur login berubah.
4. **Merge ke `production`:** jalankan migrasi Alembic yang sama di `production` setelah verifikasi branch, cek `alembic check`.

### Fase 4 — Setelah Stabil (migrasi terakhir, terpisah)
- `DROP` tabel `pantry_items`, `meal_plans`, `meal_plan_entries`, `cooked_log` dan kolom `ingredients.owner_id`; matikan endpoint domain lama. **Jangan lakukan ini sebelum semua akun lama terverifikasi ter-cutover.**

---

## 6. Perubahan Strategi Testing

- **Dulu:** satu seam utama = HTTP FastAPI untuk seluruh perilaku domain (`pytest` + httpx).
- **Sekarang:**
  - **Seam utama domain = `LocalDomainRepository` / SQLite di Dart** (unit test normalisasi, scoring deterministik 50 skenario, simulasi planner, idempotensi cooked_log/undo, export/import round-trip; widget test dengan fake store).
  - **Seam server = auth, `GET /catalog/version`, `GET /catalog`, `GET/PUT /backups`, `PUT/DELETE /recipes/{id}/favorite`, `GET /recipes/featured`**, termasuk uji isolasi `user_id` dan tidak ada kebocoran `user_backups` lintas akun.
  - Test server lama untuk domain **tidak dihapus membabi buta** — dipertahankan selama masa cutover, lalu dipensiunkan bersama endpoint lamanya di Fase 4.

---

## 7. Keputusan Terbuka / Ditunda (Jangan Dikerjakan Tanpa Instruksi User)

1. **Enkripsi backup + kunci pemulihan** — ditunda; sepakati JSON polos.
2. **Auto-merge event log multi-HP aktif + `client_request_id` idempotency** — ditunda; MVP memakai konfirmasi eksplisit saat HP kedua.
3. **Ekspor CSV stok** — opsional; bukan pengganti JSON, boleh menyusul setelah JSON stabil.
4. **Mekanisme pasti `catalog_version`** (counter di `catalog_meta` vs turunan `max(updated_at)`) — bebas dipilih saat implementasi asalkan admin CRUD menaikkan versi dan `GET /catalog/version` murah.
5. **Strategi foto katalog** — bundle metadata + URL foto, unduh saat online dengan fallback blok warna + ikon; upload Cloudinary tetap ditunda sesuai PRD.
6. **Web admin (`docs/specs/2026-12-27-web-landing-admin-spec.md`)** — tetap arah yang sah; penyesuaian: admin hanya katalog, dilarang mengakses `user_backups`; "total akun terdaftar" masih relevan karena auth tetap ada.

---

## 8. Catatan Penting untuk Agent Berikutnya

- **Jangan menganggap ini "kembali ke mock".** `AppRepository` mock lama sudah dipensiunkan; yang baru adalah SQLite sungguhan dengan transaksi & constraint, bukan data tiruan.
- **Jangan menghapus `server/` atau kode auth.** Server tetap dibutuhkan untuk katalog, favorit global, auth opsional, dan backup.
- **Jangan mengubah tabel domain lama secara destruktif di awal.** Cutover akun lama bergantung pada endpoint lama; DROP dilakukan di Fase 4.
- **Jangan meminta user login di awal aplikasi.** `Beranda` harus langsung bisa dipakai sejak install, bahkan offline.
- **Jangan menambah RBAC admin baru** tanpa keputusan user; draf `web/` masih menunggu keputusan terbuka di dalamnya.
- **Jangan pernah print/commit `server/.env`** ataupun connection string branch Neon.
