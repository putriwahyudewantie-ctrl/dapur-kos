# FullPlan — Dapur Kos: Arah Produksi & Arsitektur

> **Status: Keputusan final (29 Des 2026); progres: Fase 1–4 selesai (implementasi; uji manual & merge menyusul).** File ini adalah sumber kebenaran tunggal untuk arah produk & arsitektur, ditulis agar agentic baru (context window baru) langsung bisa bekerja tanpa interpretasi tambahan. Baca bersama `AGENTS.md`, `docs/prd/2026-12-19-dapur-kos-prd.md`, `docs/specs/2026-12-19-fondasi-data-spec.md`, dan `docs/specs/2026-12-27offline.md`. Bila ada kontradiksi, `FullPlan.md` mengikat dan dokumen lama diselaraskan mengikuti file ini.

---

## 0. Ringkasan Eksekutif

Dapur Kos adalah **aplikasi server-authoritative**: FastAPI + Neon Postgres menjadi *source of truth* untuk katalog global, akun, dan data stok/rencana per pengguna. Dua hal yang ditingkatkan dari kondisi awal: **friksi login di awal** dan **delay saat memutasi stok**.

- **Splash + browse-first / delayed login:** Splash menampilkan `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`; opsi terakhir membuka `Beranda` tanpa akun. User menjelajah katalog bahan dasar, resep, dan rekomendasi. **Login diwajibkan hanya saat aksi tulis pertama** (stok, rencana, catat masak, favorit global) lewat route `Masuk`.
- **SQLite di HP = snapshot baca + outbox tulis.** Tulis ke SQLite **instan (0ms)** dalam satu transaksi atomik bersama operasi outbox → UI langsung berubah tanpa spinner; **flush background ke server segera saat online**, tanpa memblokir user. Saat offline, snapshot tetap bisa dibaca dan tulisan aman di antrean, lalu di-replay saat online.
- **Katalog global tumbuh terus** (bahan dasar lengkap, 100+ resep, alias, konversi, foto), dikelola admin `web/`, dibaca mobile lewat **endpoint yang sudah ada** (`GET /ingredients`, `GET /recipes`). **Tidak ada tabel katalog baru.** Stok tetap milik user per `user_id`.
- **Satu user dengan multi-perangkat yang jarang overlap** → konflik diselesaikan dengan **`server-wins`**, tanpa CRDT / auto-merge. Kalibrasi yang disengaja untuk ukuran proyek ini.
- **Branch kerja = `SerenaaaaRN/fix-offline`** (worktree `fix-offline`, bercabang dari `main`). Uji server memakai **branch Neon terpisah dari `production`** (sudah disiapkan user); `production` baru kena migrasi setelah merge.

---

## 1. Keputusan Final

| # | Keputusan | Alasan / Rincian |
|---|---|---|
| D1 | **Server = source of truth** (FastAPI + Postgres) | Katalog bersama tumbuh ke 100+ resep & banyak bahan dasar, ada akun, dan roadmap ada resep buatan/publish user. Server adalah arbiter tunggal yang paling sederhana & aman. |
| D2 | **Splash/intro + browse-first; login wajib hanya saat aksi tulis pertama** | Splash menampilkan tiga opsi: `Masuk`, `Daftar`, atau `Jelajahi dulu tanpa akun`. Baca katalog, resep, rekomendasi, detail tanpa akun. Saat aksi tulis pertama (stok, rencana, favorit, catat masak) → **route `Masuk`** (bukan sheet/drawer); setelah sesi valid, kembali ke halaman asal dan mutasi berjalan. |
| D3 | **SQLite = snapshot baca + outbox tulis**, bukan source of truth dan bukan cache biasa | Tulis lokal instan & persisten, lalu sinkron ke server di belakang. Lebih kuat dari optimistic UI yang di-rollback saat gagal, dan benar-benar bisa dipakai saat offline. |
| D4 | **Tulis lokal dulu, flush background segera saat online — bukan backup terjadwal** | Transaksi SQLite (update snapshot + insert outbox) commit dulu → UI 0ms → flush fire-and-forget segera saat online. Pemicu lain: koneksi kembali, app dibuka/resumed, login berhasil, retry backoff. |
| D5 | **Outbox menyimpan operasi (delta), bukan angka akhir, + `client_request_id`** | Operasi seperti `+2 butir`, `potong 1 porsi`, `hapus item X` dengan ID idempoten unik. Mencegah stok terpotong dua kali saat retry dan timpa diam-diam. Ini **satu-satunya perubahan skema server** yang ditambahkan. |
| D6 | **`server-wins` untuk konflik; tanpa CRDT / auto-merge** | Satu user, multi-perangkat jarang mengubah stok yang sama bersamaan (kasusnya biasanya ganti HP / restore). Tampilkan penanda halus saat snapshot lokal diselaraskan dari server. |
| D7 | **"Resep unggulan" (favorit global) dipertahankan, minimal** | Satu tabel `recipe_favorites` dari akun yang login. **Tidak** memengaruhi urutan rekomendasi deterministik berbasis stok. |
| D8 | **Katalog dibaca dari endpoint existing; snapshot di-refresh saat online** | `GET /ingredients` (nama, `base_unit`, `available_units`) + `GET /recipes` (judul, takaran, langkah, foto) sudah lengkap. Mobile menyimpannya ke `SnapshotStore` untuk baca instan & offline, refresh saat online. Tidak ada endpoint katalog baru, tidak ada tabel versi katalog. |
| D9 | **UI instant, sinkronisasi best-effort, status jujur** | Yang dijanjikan ke user: *"N perubahan menunggu sinkron"* / *"Belum tersinkron"* **hanya saat ada antrean atau sesi belum terverifikasi**; tidak ada baris status permanen saat kondisi normal, bukan "data selalu langsung aman di server". |
| D10 | **Branch kerja `SerenaaaaRN/fix-offline` dari `main`; uji di branch Neon terpisah** | `production` tetap aman; migrasi ke `production` dilakukan setelah terverifikasi dan di-merge ke `main`. |
| D11 | **Kalibrasi proporsional, bukan skala industri** | Pola server-authoritative + snapshot/outbox (setara **Room + WorkManager** di Android). Tidak membangun CRDT, event sourcing, E2EE, atau observability berat yang belum dibutuhkan. |

---

## 2. Klasifikasi Data

Istilah penting: **"bahan dasar global" adalah master katalog, BUKAN stok milik user.** Stok selalu milik user.

### 2.1 Data Global (server, dikelola admin, dibaca semua perangkat)
- Master bahan (`ingredients`: nama, `base_unit`) — terus ditambah agar lengkap
- Alias bahan (`ingredient_aliases`, mis. `baput` → `Bawang putih`)
- Konversi satuan (`ingredient_conversions`: global & per-bahan, mis. `1 iket kangkung = 100 gram`)
- Resep + takaran + porsi + sumber referensi (`recipes`, `recipe_ingredients`) — tumbuh ke **100+ resep**
- Langkah memasak (`recipe_steps`)
- Foto katalog (`ingredient_images`, `recipe_images` — URL, diunduh on-demand)

### 2.2 Data User (server, scoped `user_id`; disnapshot di HP)
- Stok: nilai asli + satuan input + nilai ternormalisasi + satuan dasar (`pantry_items`)
- Bahan pribadi (`ingredients.owner_id` terisi)
- Rencana `active`/`draft` + entri per tanggal & porsi (`meal_plans`, `meal_plan_entries`)
- Riwayat masak (`cooked_log`, termasuk undo)
- Favorit hati (`recipe_favorites`)
- Profil (`auth.users`, `GET/PATCH /users/me`)

**Di HP:** `SnapshotStore` menyimpan salinan baca katalog + data user terakhir; `OutboxStore` menyimpan operasi tulis yang belum ter-flush. Keduanya di SQLite, **bukan sumber kebenaran**.

---

## 3. Arsitektur Target

### 3.1 Alur Data & Sinkronisasi

```text
Admin web/ ──CRUD──► Neon: katalog global + data user (source of truth)
                          │ GET /ingredients, GET /recipes (endpoint existing)
                          │ + GET /pantry, /meal-plans, /cooked-logs saat login
                          ▼
                     HP: SnapshotStore (SQLite, baca instan & offline)
                              ▲                 │
       baca UI ◄──────────────┘                 │ tap Tambah/Ubah/Hapus
                                                ▼
                              TRANSAKSI ATOMIK (SQLite):
                              update snapshot lokal + insert outbox operasi
                              (dengan client_request_id)
                                                │
                                       UI berubah 0ms (tanpa spinner)
                                                │
                              SyncService: flush background segera (online)
                                                ▼
                              FastAPI → Postgres (source of truth)
                              replay idempoten → tarik snapshot terbaru
                              (server-wins, penanda jika diselaraskan)

OFFLINE: baca snapshot; tulis aman di outbox → "N perubahan menunggu sinkron"
ONLINE LAGI: replay outbox → pull snapshot → status "Tersinkron"
```

### 3.2 Mobile (`mobile/`)

Pola **MVVM tanpa package state** dipertahankan: `data/` → `viewmodels/` (`AppViewModel` `ChangeNotifier`) → `ui/` (`AppScope` `InheritedNotifier`); view tidak mengubah repository langsung.

| Komponen | Peran |
|---|---|
| `ApiClient` + `AuthRepository` + `HttpDomainRepository` | **Dipertahankan** sebagai jalur utama ke server. `sessionInfo()` mengecek token di secure storage lebih dulu → tanpa token = anonim **tanpa request**; ada token tapi offline → tangkap error, lanjut dengan status "belum tersinkron". |
| `SnapshotStore` (SQLite, `sqflite`) | Salinan baca persisten: katalog (`ingredients`, `recipes` lengkap + langkah + foto URL) + pantry/rencana/riwayat/favorit terakhir per akun, plus `last_synced_at`, `user_id`. Diisi dari endpoint existing; dipakai saat offline & baca instan. |
| `OutboxStore` (SQLite) | Antrean operasi tulis: `client_request_id` (UUID), `method`, `path`, `payload` (operasi delta), `created_at`, `attempts`, `status`. **Atomic** dengan update snapshot lokal dalam satu transaksi. |
| `CatalogSnapshotService` | Saat online, tarik `GET /ingredients` + `GET /recipes` (pagination) lalu tulis ke `SnapshotStore`; gagal/invalid → pertahankan salinan lama. Foto = URL + cache on-demand + fallback warna/ikon. |
| `SyncService` | Flush outbox background: segera setelah mutasi saat online, saat koneksi kembali / `resumed` / login berhasil, retry backoff. Terapkan `client_request_id` (idempoten), `server-wins`, penanda status, dan 401 → minta login lagi **tanpa menghapus outbox**. |
| `AppViewModel` | Baca dari snapshot + refresh online; mutasi → transaksi lokal (snapshot + outbox) dulu lalu `SyncService.flush()` fire-and-forget. Konstruktor tetap menerima `domainRepository` opsional agar `widget_test.dart` lama tidak rusak. |

Lapisan `ui/`:

- **`app.dart`:** `initialRoute: 'Splash'`; `_initialize()` **tidak await** `restoreSession()` sebelum UI tampil, `_ready.complete()` langsung, **tidak `_goTo(authDestination)`** saat start; restore sesi non-blocking di belakang hanya bila ada token. `SplashScreen` dipertahankan dengan tiga opsi: `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`.
- **Browse-first:** `Jelajahi dulu tanpa akun` membuka `Beranda`; `Resep`, `Rekomendasi`, `Detail resep`, `Tentang normalisasi` terbuka tanpa akun. Saat aksi tulis pertama (`Tambah bahan`, ubah/hapus stok, simpan rencana, tandai masak, favorit) → diarahkan ke **route `Masuk`** (dengan pintu `Daftar`), bukan sheet/drawer; setelah login/register berhasil, kembali ke halaman asal dan aksi dilanjutkan.
- **Status sinkron:** penanda halus **hanya saat dibutuhkan** — *"N perubahan menunggu sinkron"* bila antrean pending, *"Belum tersinkron"* bila restore sesi tertunda; tanpa baris permanen saat kondisi normal. Catatan kecil bahwa "Resep unggulan" berasal dari akun yang login.
- Aturan UI `AGENTS.md` tetap: kanvas `#FAF1E8`, aksi `#F2C96B`, terracotta `#A8442F` hanya peringatan, kartu radius 24px, satu aksi kuning per layar, tab `Beranda · Resep · Rencana · Profil`, `Dapur`/`Stok` bukan tab, aksi wajib pop-up in-page (`BottomDrawer` / `showAppPopup` + `Material(type: MaterialType.transparency)` + scrim), toast error/sukses global, guard anti klik ganda (`_runExclusive` + `NeuButton.busy`), tanpa status bar/home indicator digambar, tanpa chip filter/expiry, cari stok inline + urutan ASC/DESC berbasis satuan dasar, nama kanonik + alias, satuan tanpa konversi dipertahankan apa adanya.

### 3.3 Server (`server/`)

Vertical slice `api/routes` → `services` → `repositories` → `models`, `schemas` sebagai kontrak; `AppError` → envelope `{"error":{"code","message","details"}}`; `get_session`, `get_auth_context`; Python tanpa docstring/komentar penjelas (kecuali boilerplate Alembic).

**Skema & tabel yang dipakai penuh (source of truth, tidak ada yang dihapus):**
- `auth.users`, `auth.accounts`, `auth.sessions`, `auth.verifications`
- `public.ingredients` (+ `owner_id`), `ingredient_aliases`, `ingredient_conversions`, `ingredient_images`
- `public.recipes`, `recipe_ingredients`, `recipe_steps`, `recipe_images`, `recipe_favorites`
- `public.pantry_items`, `meal_plans`, `meal_plan_entries`, `cooked_log`

**Satu-satunya perubahan skema server:** `client_request_id` unik per `(user_id, client_request_id)` untuk idempotensi mutasi domain (`pantry`, `meal-plans`, `cooked-logs`), agar replay outbox tidak memotong stok dua kali. **Tidak ada tabel baru.**

**Penyesuaian endpoint baca (selesai di Fase 1):** `get_optional_auth_context() -> AuthContext | None` dipakai oleh `/recipes/featured` **dan** katalog baca `/ingredients`, `/recipes`, `/recipes/recommendations`, `/recipes/{id}` — tanpa kredensial → `None`, `is_favorite=False`, katalog global saja dan skor 0; bearer ada tapi invalid/kedaluwarsa → tetap 401; agregat `favorite_count` dan urutan favorit tidak diubah. Ini bagian server dari browse-first (Fase 2).

**Detail implementasi idempotensi (Fase 1):** `X-Client-Request-Id` (UUID opsional, header HTTP; format salah → `400 invalid_client_request_id`) dipakai pada mutasi `pantry`, `meal-plans`, `cooked-logs`; `user_id` selalu dari `AuthContext.user`. Kolom nullable `client_request_id` + partial unique index `(user_id, client_request_id) WHERE client_request_id IS NOT NULL` ditambahkan ke `pantry_items`, `meal_plans`, `cooked_log` (migrasi `0afba4cf20dc`, tanpa tabel baru); replay dicek lebih dulu dan race ditangkap via `begin_nested()` + `IntegrityError`. DELETE dengan id yang sudah terhapus mengembalikan `204`. Karena `pantry_items`/`meal_plans` mutable dan hanya menyimpan id mutasi terakhir pada baris, `SyncService` (Fase 4) wajib FIFO single-flight per akun agar request lama tidak di-replay setelah mutasi baru mengubah baris yang sama.

### 3.4 Kontrak Endpoint Utama

| Method | Path | Auth | Peran |
|---|---|---|---|
| `GET` | `/ingredients`, `/recipes`, `/recipes/{id}` | tidak / opsional | Katalog global untuk browse-first & snapshot offline |
| `GET` | `/recipes/featured` | opsional | "Resep unggulan" (publik bila diaktifkan) |
| `/auth/*`, `GET/PATCH /users/me` |existing| bearer/opsional | Login saat tulis pertama, profil |
| `/pantry`, `/meal-plans`, `/cooked-logs`, `/ingredients` |existing| bearer | Source of truth data user, scoped `user_id`, + idempotensi `client_request_id` |
| `PUT/DELETE /recipes/{id}/favorite` |existing| bearer | Favorit global |

Semua endpoint per akun wajib memakai `AuthContext.user` dan tidak menerima `user_id` dari client.

---

## 4. Invariant Domain

1. **Semua query domain server difilter `user_id`** (`owner_id` untuk bahan pribadi); tidak ada `user_id` dari client.
2. **Bahan pribadi tidak pernah menaikkan skor resep akun lain** dan tidak terlihat akun lain.
3. **Rekomendasi deterministik:** rasio bahan tersedia / total bahan, tie-break judul stabil; tanpa ML/embedding; `recipe_favorites` global **tidak** mengubah urutan.
4. **Planner bersifat simulasi:** pratinjau & perubahan rencana tidak mengubah stok.
5. **Pengurangan stok hanya lewat `cooked_log`, satu kali per `meal_plan_entry_id`** (unique di server), transaksional; undo mengembalikan stok sekali, undo ulang ditolak. Outbox **idempoten** (`client_request_id`) menjamin retry tidak memotong dua kali; `server-wins` menjaga arbiter tunggal.
6. **Satuan dinormalisasi ke satuan dasar saat disimpan;** nilai asli tetap disimpan & ditampilkan berdampingan; satuan tanpa konversi (mis. `botol`) dipertahankan, stok multi-satuan dikelompokkan per bahan (`PantryGroup`).
7. **Nama bahan dikenali lewat kunci kanonik** (huruf kecil tanpa spasi) + alias katalog (`Madu` = `madu` = `M adu`; `baput` → `Bawang putih`).
8. **Favorit global** dari akun yang login, tidak mengubah rekomendasi.
9. **Admin `web/` hanya mengelola katalog bersama** (`ingredients.owner_id IS NULL`, alias, konversi, resep, langkah, foto); dilarang mengakses `pantry_items`, `meal_plans`, `cooked_log`, atau data user lainnya.

---

## 5. Rencana Eksekusi Bertahap (branch `SerenaaaaRN/fix-offline` → `main`)

### Fase 0 — Dilewati (instruksi user)
Branch Neon uji sudah dibuat user dan `server/.env` diarahkan ke sana (**jangan commit/print `.env`**). `production` belum disentuh sampai seluruh fase terverifikasi & di-merge.

### Fase 1 — Server: Idempotensi Outbox ✅ Selesai
1. ✅ `client_request_id` unik per `(user_id, client_request_id)` via `X-Client-Request-Id` + partial unique index di `pantry_items`, `meal_plans`, `cooked_log` (migrasi `0afba4cf20dc`); validasi `AppError` 400, tanpa menerima `user_id` dari client. Replay via `begin_nested()`/`IntegrityError`; DELETE replay → `204`.
2. ✅ `get_optional_auth_context()` untuk `/recipes/featured` dan katalog baca (`/ingredients`, `/recipes`, `/recipes/recommendations`, `/recipes/{id}`); bearer invalid tetap 401.
3. ✅ `alembic revision --autogenerate` → review → `upgrade head` → `alembic check` (*No new upgrade operations detected*) → `pytest` **41/41**; test baru `server/tests/test_idempotency.py` (replay pantry/patch/delete/cooked/undo/meal-plan, isolasi `user_id`, header invalid, katalog & featured anonim). Fixture `client` membersihkan `recipe_favorites` di dalam transaksi yang di-rollback agar baseline deterministik saat menguji branch Neon yang mewarisi data `production`.

### Fase 2 — Splash/Intro, Browse-first & Login Gate ✅ Selesai
- ✅ `app.dart`: `initialRoute: 'Splash'`; `_initialize()` langsung `_ready.complete()`, tidak await `restoreSession()` & tidak `_goTo(authDestination)`; restore non-blocking hanya bila `hasToken()`. `SplashScreen` memuat tiga opsi: `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`.
- ✅ `ApiClient.hasToken()` + `AuthRepository.sessionInfo()`: cek token secure storage dulu → kosong = anonim tanpa request jaringan; ada token tapi offline/timeout → tangkap `AuthFailure` tanpa menghapus token, set `sessionRestorePending` → penanda halus *"Belum tersinkron"* di `ScreenShell`.
- ✅ `AppViewModel`: `loadCatalog()` memakai 4 endpoint optional-auth; `_gateWrite` + `_pendingWriteAction` + `authRoutePending` menahan seluruh mutasi domain (stok, favorit, rencana/preview, tandai masak, undo) dan mengarahkan ke **route `Masuk`/`Daftar`** lewat `AuthRouteWatcher` di `ScreenShell` (bukan sheet/drawer). Setelah `login`/`register` dari gate → `pop()` ke halaman asal lalu `resumePendingWrite()`. `authGateEnabled` di konstruktor dipakai test lama agar tetap bisa menguji domain dengan fake auth.
- ✅ `Beranda` dengan stok kosong tetap menampilkan 3 rekomendasi (skor 0) + empty state `Sisa stokmu` + `Tambah bahan pertama`.
- ✅ Gate: `flutter analyze` 0 error/warning (29 info depresiasi `material.dart` bawaan Flutter 3.47). Pengujian fungsi dilakukan manual oleh user.

### Fase 3 — SnapshotStore & OutboxStore (SQLite) ✅ Selesai
- ✅ Tambah `sqflite`, `path_provider`, `path`, `connectivity_plus`; **tidak menambah porting logika domain ke Dart**. `ApiClient` menerima `clientRequestId` opsional → header `X-Client-Request-Id` (seam Fase 4).
- ✅ `data/local/local_database.dart`: satu DB `dapur_kos.db` berbasis `schema_version` dengan tabel `meta`, `catalog`, `user_snapshot` (`user_id`, `kind`, `payload_json`), `outbox` (`seq` AUTOINCREMENT, `client_request_id` UNIQUE, `user_id`, `method`, `path`, `payload_json`, `created_at`, `attempts`, `status`, `last_error`, index `(user_id, seq)`). `SnapshotStore` membaca/menulis JSON mentah server via `dart:convert`, `clearUser(user_id)`, `last_synced_at`. Logout / ganti `user_id` → bersihkan snapshot user (dipanggil Fase 4).
- ✅ `CatalogSnapshotService`: tarik `GET /ingredients` (hanya global, `personal != true`) + `GET /recipes` paginated (`limit=100`), validasi lewat `Ingredient.fromJson`/`Recipe.fromJson`, tulis atomik ke `SnapshotStore`; gagal/invalid → salinan lama utuh. `app.dart` memuat snapshot katalog lebih dulu (non-blocking) lalu refresh online; `widget.viewModel` yang di-injeksikan test tidak memicu SQLite/jaringan.
- ✅ `OutboxStore`: `OutboxEntry` (UUID v4 untuk `client_request_id`), `pending()` urut `seq ASC`, `markDone`/`markFailed`/`countPending`/**`commitWithSnapshot`** — operasi delta + update snapshot lokal dalam **satu `Database.transaction`**. UI berubah setelah commit.
- ✅ Gate: `flutter analyze` 0 error/warning (29 info depresiasi `material.dart` bawaan Flutter 3.47). Uji manual oleh user; tidak menambah/menjalankan test otomatis.

### Fase 4 — SyncService, Verifikasi & Merge ✅ Implementasi Selesai
- ✅ `data/sync_service.dart`: flush **FIFO single-flight** per akun (tidak paralel karena `client_request_id` mutable hanya menyimpan id terakhir); header `X-Client-Request-Id`; re-konsiliasi `tempId → serverId` dari response create lewat satu SQL `replace()` di `OutboxStore.replaceTempIds`; **satu pull `server-wins` di akhir flush** (`/pantry` paginated, `/meal-plans`, `/cooked-logs`, `/recipes/favorites`, `/recipes/featured`); 401 → `clearToken()` + `authRoutePending` (gate `Masuk` Fase 2) **tanpa menghapus outbox**, setelah login antrean lanjut otomatis.
- ✅ 8 mutasi `AppViewModel` lewat `commitWithSnapshot` (transaksi SQLite atomik → UI 0 ms → `syncNow()` fire-and-forget): `addPantryItem`, `addPersonalPantryItem`, `updatePantryItem`, `deletePantryItem`, `toggleFavorite`, `savePlan`, `deletePlan`, `markCooked`, `undoCook`. `tempId = clientRequestId`. `markCooked` offline: catatan langsung tampil, angka stok & rekomendasi menyusul setelah flush/pull (tanpa porting logika domain ke Dart). Pratinjau tetap simulasi lokal; gagal offline tidak memunculkan error toast. `loadUserSnapshot()` + `meta.user_id` membuat data user terakhir tetap terbaca saat startup offline; logout/reset/ganti akun membersihkan snapshot user, outbox dipertahankan.
- ✅ Pemicu `app.dart`: `connectivity_plus` (koneksi kembali), `WidgetsBindingObserver.resumed`, login/`restoreSession`, setelah mutasi; tanpa backoff berjenjang. `ScreenShell` satu baris `metaText` **hanya saat pending > 0 atau restore tertunda** → *"N perubahan menunggu sinkron"* / *"Belum tersinkron"*; kondisi normal tidak menampilkan baris.
- ✅ Gate: `flutter analyze` 0 error/warning (29 info depresiasi `material.dart` bawaan Flutter 3.47). **Tidak menambah/menjalankan test otomatis**; uji end-to-end manual oleh user (offline→online, replay sekali, `server-wins`, 401 saat flush, refresh katalog tanpa rebuild APK).
- ✅ Revisi dokumen lama: `AGENTS.md`, `docs/prd/2026-12-19-dapur-kos-prd.md`, `docs/specs/2026-12-27offline.md`, `design/flow.md`; `docs/specs/2026-12-27-web-landing-admin-spec.md` tetap sah.
- **Menunggu perintah user:** merge `SerenaaaaRN/fix-offline` → `main`, jalankan migrasi `0afba4cf20dc` ke `production`, cek `uv run alembic check` + `uv run pytest` + `flutter analyze`. Tidak dijalankan otomatis.

### Fase 5 — Ditunda (non-MVP)
- **Resep buatan & publish/share user** — login diwajibkan hanya saat publish; tambah `author_id` & endpoint publish ke katalog; **tidak ada fitur sosial/komentar**.
- **Optimasi refresh katalog** (delta / ETag / pagination khusus katalog) bila 100+ resep membuat tarik ulang penuh terlalu berat.
- **CRDT / auto-merge multi-HP aktif, enkripsi, observability berat** — hanya bila kebutuhan nyata muncul.

---

## 6. Strategi Testing

- **Seam server tetap utama untuk invariant domain:** `uv run pytest` + httpx mempertahankan seluruh test `test_domain_api.py` & `test_recipe.py`; tambah test idempotensi `client_request_id` (dua request identik → stok berubah sekali), isolasi `user_id`, dan featured anonim bila diaktifkan.
- **Seam mobile = uji manual E2E di HP:** user menguji transaksi atomik, offline→online, replay sekali (stok tidak terpotong dua kali), `server-wins`, 401 saat flush, browse-first tanpa request sesi, rollback katalog. **Tidak menambah/menjalankan test otomatis mobile** atas instruksi user.

---

## 7. Catatan Penting untuk Agent Berikutnya

- **Jangan melewatkan Splash/intro atau langsung masuk ke `Beranda`.** Splash menampilkan `Masuk`, `Daftar`, dan `Jelajahi dulu tanpa akun`; login diwajibkan hanya saat aksi tulis pertama lewat route `Masuk`, bukan sheet/drawer.
- **Jangan menghapus tabel domain server** (`pantry_items`, `meal_plans`, `meal_plan_entries`, `cooked_log`, `ingredients.owner_id`) — itu source of truth.
- **Jangan menambah tabel katalog baru.** Katalog dibaca dari `GET /ingredients` dan `GET /recipes` yang sudah ada.
- **Jangan menjanjikan "sync selalu instan ke server".** Yang dijanjikan: **UI instant (0ms), sinkronisasi best-effort di belakang, status yang jujur**.
- **Jangan menambah CRDT, event sourcing, E2EE, atau observability berat** — `client_request_id` + operasi delta + `server-wins` sudah proporsional untuk satu user.
- **Jangan menambah RBAC admin baru** tanpa keputusan user; draf `web/` masih menunggu keputusan terbuka di dalamnya.
- **Jangan pernah print/commit `server/.env`** ataupun connection string branch Neon.
