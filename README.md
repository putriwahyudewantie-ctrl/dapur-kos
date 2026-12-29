# Dapur Kos 🍳

Aplikasi resep rumahan untuk anak kos dan mahasiswa yang masak sendiri — berangkat dari **stok bahan yang kamu punya**

Project ini dibangun sebagai aplikasi mobile (Flutter) dengan backend API (FastAPI + PostgreSQL) yang menyimpan katalog, akun, dan data dapur tiap pengguna.

---

## 🎯 About the Project

**Dapur Kos** adalah aplikasi untuk membantu anak kos dan mahasiswa mengelola bahan makanan yang mereka punya. Pengguna mencatat stok bahan, lalu aplikasi menampilkan rekomendasi resep berdasarkan bahan yang tersedia.

Aplikasi ini juga mendukung perencanaan menu 3/5/7 hari dengan simulasi pemakaian stok. Stok baru berkurang ketika menu ditandai sudah dimasak, bukan saat masih direncanakan.

### Key Highlights

- 🧺 **Stok Dapur Pribadi**: catat bahan dengan jumlah dan satuan sehari-hari (butir, iket, buah, sendok, gram, dll.).
- ⚖️ **Normalisasi Satuan yang Jujur**: nilai asli tetap ditampilkan berdampingan dengan hasil normalisasi untuk perhitungan.
- 🏷️ **Nama Bahan Tetap Dikenali**: alias/ejaan/spasi berbeda tetap dianggap bahan yang sama (mis. `madu` / `M adu`, `baput` / bawang putih).
- 🍲 **Rekomendasi Resep dari Stok**: resep diurutkan deterministik dari kecocokan bahan yang tersedia, lengkap dengan alasan seperti "4 dari 5 bahan ada di stok".
- 🗓️ **Planner 3/5/7 Hari**: simulasi konsumsi stok hari per hari, termasuk penanda "butuh restock" saat stok tidak cukup.
- ✅ **Masak = Stok Berkurang**: stok baru dipotong lewat pencatatan "sudah dimasak" (bukan saat cuma merencanakan).
- ❤️ **Favorit & Resep Unggulan**: simpan resep favorit dan lihat resep yang paling banyak disukai.
- 👀 **Browse-first**: jelajahi katalog/resep tanpa login; login baru diminta saat aksi tulis pertama.
- 📶 **Tetap Nyaman Saat Sinyal Jelek**: perubahan terasa langsung di aplikasi, lalu disinkronkan ke server saat koneksi tersedia.

### Architecture

Monorepo dengan dua aplikasi utama + folder dokumentasi:

| Package   | Role                                                                                                        |
| --------- | ----------------------------------------------------------------------------------------------------------- |
| `mobile/` | Aplikasi Flutter (MVVM) untuk pengalaman pengguna: stok, resep, rekomendasi, planner, riwayat masak, profil |
| `server/` | API FastAPI (Python) + SQLAlchemy async + Alembic + PostgreSQL sebagai source of truth                      |
| `docs/`   | PRD/fondasi data, acuan UI, log perubahan, dan draft spec                                                   |

Prinsip utama: **server adalah source of truth**, mobile menyimpan snapshot baca + antrean tulis lokal (SQLite) agar UI terasa cepat dan tetap bisa dipakai saat offline.

---

## 🚀 Tech Stack

### Mobile (`mobile/`)

- **Flutter / Dart** - aplikasi mobile
- **MVVM** - `data/` (API + repository + local store), `viewmodels/` (`ChangeNotifier`), `ui/` (screens/components)
- **Dio** - HTTP client ke API server
- **flutter_secure_storage** - penyimpanan token sesi
- **SQLite (`sqflite`)** - snapshot lokal + outbox sinkronisasi offline

### Backend (`server/`)

- **FastAPI** - REST API
- **SQLAlchemy 2.0 async + asyncpg** - akses database
- **Alembic** - migrasi schema
- **PostgreSQL (Neon)** - database utama
- **Pydantic v2** - validasi request/response
- **Argon2id** - hashing password
- **Pytest + HTTPX** - pengujian API

### Supporting Services

- **Google OAuth** - login Google (opsional, sesuai konfigurasi)
- **Resend / SMTP-compatible email flow** - pengiriman email verifikasi/reset (sesuai konfigurasi)

---

## ⚙️ Prerequisites

Sebelum mulai, pastikan sudah terpasang:

- **Python 3.12+**
- **uv** (Python package manager)
- **Flutter SDK**
- **Git**

Layanan yang dibutuhkan:

- **PostgreSQL database** (mis. Neon) untuk `DATABASE_URL`
- **Google OAuth credentials** (opsional, jika ingin login Google)
- **Email provider config** (opsional, sesuai kebutuhan verifikasi/reset password)

---

## 🛠️ Installation & Setup

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd dapur-kos
```

### 2. Backend Setup (`server/`)

```bash
cd server
uv sync
```

Salin environment file lalu isi nilainya:

```bash
cp .env.example .env
```

Jalankan migrasi dan seed katalog:

```bash
uv run alembic upgrade head
uv run python -m app.seed
```

Jalankan server API:

```bash
uv run fastapi dev app/main.py
```

Server default: `http://localhost:8000`

> Catatan: seed hanya mengisi katalog bersama (bahan/resep). Akun pengguna dibuat lewat registrasi di aplikasi.

### 3. Mobile Setup (`mobile/`)

```bash
cd ../mobile
flutter pub get
flutter run
```

Jika perlu mengarah ke API tertentu:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Default API URL:

- Android emulator: `http://10.0.2.2:8000`
- Web/local: `http://localhost:8000`

### 4. Quick Run (Windows)

Di root repo juga tersedia:

- `server-run.bat` — jalankan server API
- `mobile-run.bat` — jalankan Flutter (web/emulator/device)

---

## 📱 Features & User Guide

### 👀 Browse-first (Tanpa Login)

- Buka aplikasi dan jelajahi katalog bahan, resep, dan rekomendasi.
- Lihat detail resep tanpa harus membuat akun dulu.
- Saat pertama kali melakukan aksi simpan/tulis (tambah stok, simpan rencana, favorit, tandai masak), aplikasi akan meminta login.

### 🔐 Auth & Akun

- **Daftar / Masuk** dengan email dan password.
- **Verifikasi email** via OTP saat registrasi.
- **Google Login** (jika konfigurasi OAuth aktif).
- **Lupa password** lewat tautan reset deep link.
- **Kelola profil** (nama/email) dan keamanan akun.

### 🧺 Pantry / Stok Dapur

- Tambah bahan dari katalog atau bahan pribadi.
- Input jumlah dengan satuan dapur yang natural.
- Lihat nilai asli dan hasil normalisasi berdampingan.
- Edit/hapus stok dengan popup in-page (tanpa pindah halaman).
- Cari stok secara inline dan urutkan sisa stok ASC/DESC.

### 🍲 Resep & Rekomendasi

- Lihat daftar resep dan detail langkah memasak.
- Rekomendasi diurutkan dari kecocokan bahan yang kamu punya.
- Resep yang bahannya kurang tetap bisa dilihat beserta bahan yang belum ada.
- Tandai favorit (❤️) dan lihat resep unggulan.

### 🗓️ Planner (Rencana Masak)

- Buat rencana 3/5/7 hari.
- Simulasikan konsumsi stok secara kumulatif sebelum benar-benar masak.
- Simpan sebagai **draft** atau **rencana aktif**.
- Lihat status rencana (Aktif / Draf / Selesai) dalam satu halaman.

### ✅ Sudah Dimasak & Riwayat

- Tandai menu sebagai "sudah dimasak" untuk memotong stok.
- Pembatalan pencatatan (undo) mengembalikan stok dengan aman (idempoten).
- Lihat riwayat masak untuk jejak aktivitas dapur.

### 📶 Offline-friendly Sync

- Perubahan penting terasa instan di UI.
- Saat offline, perubahan disimpan lokal dan disinkronkan saat online kembali.
- Status sinkron ditampilkan jujur (mis. ada perubahan menunggu sinkron / belum tersinkron).

---

## 🔒 Security Notes

- Password di-hash Argon2id
- Sesi memakai bearer token opaque; server menyimpan hash token, bukan token asli.
- Data stok/rencana/riwayat selalu di-scope per akun (`user_id`).
- Endpoint auth memakai pembatasan laju (rate limiting).
- Error auth dibuat seragam untuk menghindari kebocoran informasi akun.
- Jangan commit `.env` atau kredensial.

---

Catatan: pengujian mobile untuk alur offline/sync saat ini banyak dilakukan secara manual end-to-end di perangkat.

---

## 📚 Docs

- `AGENTS.md` — aturan operasional pengembangan (source of truth untuk agent)
- `docs/prd.md` — PRD + fondasi domain/data
- `docs/design.md` — acuan UI
- `docs/log.md` — log perubahan singkat
- `docs/specs/web-landing-admin.md` — draft web landing/admin (belum diimplementasi)

---
