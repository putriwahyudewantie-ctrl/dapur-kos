# PRD & Fondasi Data — Dapur Kos

> Dokumen produk + keputusan domain/data. Aturan operasional agen ada di `AGENTS.md` (source of truth). Bentuk tabel aktual lihat `server/app/models/` dan `server/migrations/versions/`.

## 1. Problem Statement

Anak kos dan mahasiswa yang memasak sendiri punya stok bahan yang terbatas dan sering terbuang karena tidak tahu harus memasak apa dari bahan yang sedang ada. Aplikasi resep yang ada berangkat dari nama masakan, bukan dari bahan yang dimiliki, sehingga tidak membantu memaksimalkan stok atau merencanakan menu beberapa hari ke depan.

## 2. Solution

Aplikasi mobile yang menjadikan **stok pribadi per akun** sebagai pusat. Rekomendasi resep dihitung dari seberapa banyak bahan di stok yang kepakai, dan planner 3/5/7 hari menyimulasikan konsumsi stok hari-per-hari serta memberi validasi kecukupan. MVP dibangun schema-first; server (FastAPI + Postgres) adalah source of truth, mobile menyimpan snapshot baca + outbox tulis SQLite untuk UX cepat/offline.

## 3. Success Criteria

1. Minimal 70% dari bahan yang tercatat di stok terpakai dalam 7 hari, diukur dari pencatatan "sudah dimasak" dibanding stok awal minggu tersebut.
2. Minimal 60% dari pengguna aktif mingguan membuat atau menyimpan rencana makan minimal sekali per minggu.
3. Rata-rata pengguna membuka aplikasi minimal 3 kali per minggu.
4. Nol kasus dari 50 skenario uji validasi menghasilkan rencana yang tidak bisa dipenuhi stok tanpa penanda "butuh restock".

## 4. User Stories

1. **Akun:** Sebagai pengguna baru, saya ingin membuat akun dan login, agar stok dan rencana saya tersimpan per akun.
   - Register dengan email dan kata sandi berhasil dan mengembalikan token; email terdaftar ditolak jelas.
   - Token tersimpan aman di perangkat dan dipakai untuk permintaan berikutnya.
2. **Stok:** Sebagai pengguna, saya ingin menambah/ubah/menghapus bahan dengan jumlah dan satuan, agar stok saya akurat.
   - Bahan dari katalog bisa dipilih; data tersimpan per akun dan tampil di daftar stok.
   - Satuan yang tidak dikenal ditolak atau ditandai sebelum disimpan.
3. **Normalisasi:** Sebagai pengguna, saya ingin melihat jumlah asli dan hasil normalisasi berdampingan, agar saya tidak mengira aplikasi salah mengubah input.
   - Hint normalisasi tampil di form/detail; konversi memakai tabel yang sama untuk stok, resep, dan planner.
4. **Bahan pribadi:** Sebagai pengguna, saya ingin menyimpan bahan di luar katalog sebagai bahan pribadi, agar stok saya tetap lengkap.
   - Hanya terlihat oleh pemilik akun; diberi label "belum ada resep yang pakai ini"; tidak menaikkan skor resep mana pun.
5. **Katalog resep:** Sebagai pengguna, saya ingin melihat katalog resep kurasi dengan bahan, takaran, porsi, dan langkah, agar saya punya inspirasi tanpa menginput resep sendiri.
6. **Rekomendasi:** Sebagai pengguna, saya ingin resep diurutkan dari seberapa banyak bahan saya yang kepakai, agar stok tidak mubazir.
   - Skor = rasio bahan tersedia / total bahan; tie-break judul stabil; alasan skor tampil (mis. "4 dari 5 bahan ada di stok").
7. **Bahan kurang:** Sebagai pengguna, saya ingin melihat bahan yang kurang dari sebuah resep, agar saya bisa menyiapkan belanja tambahan.
8. **Planner:** Sebagai pengguna, saya ingin memilih rencana 3/5/7 hari dan menyusun menu per hari dengan porsi.
   - Pratinjau simulasi kumulatif (hari N memakai sisa setelah hari 1..N-1); hari tidak cukup ditandai "butuh restock" dengan bahan kurang.
   - Pratinjau/ubah rencana tidak menulis perubahan ke stok.
9. **Rencana mustahil:** Sebagai pengguna, saya ingin rencana mustahil ditolak dengan saran (persingkat horizon / daftar belanja).
10. **Sudah dimasak:** Sebagai pengguna, saya ingin menandai menu sebagai "sudah dimasak", agar stok baru berkurang saat benar-benar dipakai.
    - Pemotongan sesuai porsi, hanya sekali per pencatatan; sisa stok sesuai hasil pemotongan.
11. **Alias nama:** Sebagai pengguna, saya ingin nama/ejaan/spasi berbeda tetap dikenali sebagai satu bahan (mis. `tomat merah`/`tomato`, `Madu`/`madu`/`M adu`).
12. **Privasi:** Sebagai pengguna, saya ingin data saya terpisah dari pengguna lain.
13. **Rencana tersimpan:** Sebagai pengguna, saya ingin menghapus/mengubah rencana tanpa mengubah stok/riwayat; rencana kosong jadi state setelah hapus.
14. **Undo masak:** Sebagai pengguna, saya ingin membatalkan catatan masak dan mengembalikan stok sekali (idempoten).
15. **Profil & reset sandi:** Sebagai pengguna, saya ingin mengubah nama/email dan meminta reset kata sandi (tautan sekali pakai, kedaluwarsa, tidak membocorkan keberadaan email).
16. **Foto:** Sebagai pengguna, saya ingin foto bahan/resep tampil dengan fallback aman bila tidak ada.
17. **Favorit:** Sebagai pengguna, saya ingin menandai favorit (toggle idempoten) dan melihat resep unggulan global; favorit tidak mengubah urutan rekomendasi berbasis stok.
18. **Browse-first / offline:** Sebagai pengguna, saya ingin menjelajah katalog tanpa login, login hanya saat aksi tulis pertama, dan perubahan terasa instan serta aman saat offline (sinkron best-effort).

Catatan status: ~~Story "bahan habis" (daftar khusus)~~ dibatalkan 26 Des 2026. Estimasi kedaluwarsa dihapus 23 Des 2026.

## 5. Keputusan Domain & Data (ringkas)

- **Source of truth:** FastAPI + Neon Postgres. SQLite mobile = snapshot baca + outbox tulis, bukan arbiter.
- **Scoping:** semua data domain difilter `user_id` / `owner_id`; client tidak mengirim `user_id`.
- **Entitas inti:** `auth.users/accounts/sessions/verifications`; `ingredients` (+ `owner_id`), `ingredient_aliases`, `ingredient_conversions`, `ingredient_images`; `recipes`, `recipe_ingredients`, `recipe_steps`, `recipe_images`, `recipe_favorites`; `pantry_items`, `meal_plans` (`active|draft`), `meal_plan_entries`, `cooked_log`.
- **Normalisasi:** konversi ke satuan dasar saat simpan; nilai asli tetap disimpan/ditampilkan. Konversi dua lapis: per-bahan dulu, lalu global. Nama kanonik = huruf kecil tanpa spasi + alias.
- **Scoring:** deterministik (rasio tersedia/total), tie-break judul/id stabil; tanpa ML/embedding; favorit global tidak memengaruhi ranking.
- **Planner:** simulasi saja, tidak menulis stok. `horizon_days` disimpan hanya 3/5/7 (validasi Pydantic); pratinjau boleh menilai horizon lain untuk saran.
- **Konsumsi stok:** hanya lewat `cooked_log`, transaksional, sekali per `meal_plan_entry_id`; undo idempoten (`undone_at` + `reversal_of_id`).
- **Idempotensi outbox:** mutasi domain menerima `X-Client-Request-Id` (UUID); replay aman; sinkron mobile FIFO single-flight per akun.
- **Gambar:** 1:N (`ingredient_images`, `recipe_images`), `source` = `seed|link|upload`; `provider`/`storage_key` disiapkan untuk upload masa depan.
- **Makanan/rempah dasar:** garam/gula/minyak/air tidak jadi blokir rekomendasi (sesuai perilaku domain yang disepakati).

## 6. Non-Goals (MVP)

- Fitur sosial penuh (komentar/profil publik/share feed). Pengecualian: hitung favorit global untuk "Resep unggulan".
- Scan foto kulkas/struk (CV/CNN), embedding/ML ranking.
- Resep buatan/publish user, estimasi kalori/gizi.
- Upload gambar ke storage eksternal (skema siap, implementasi ditunda).
- iOS native. CRDT/auto-merge multi-device aktif, E2EE, observability berat.

## 7. Testing

- Seam utama: HTTP FastAPI (`pytest` + `httpx`) untuk perilaku domain (normalisasi, scoring, simulasi kumulatif, cooked log/undo, idempotensi, scoping).
- DB test terisolasi; migrasi bisa dijalankan dari kosong; `alembic check` hijau.
- Mobile: uji manual E2E di HP untuk alur offline/sync/UI (sesuai arahan proyek, tanpa test otomatis tambahan).

## 8. Risks

- Tabel konversi/alias belum lengkap → seed satuan umum + tandai bahan pribadi tanpa konversi.
- Simulasi kumulatif salah → skenario uji stok/planner (target success criteria #4).
- Kualitas data katalog → kurasi + `source_reference`.
- Drift dokumen skema → jangan duplikasi schema manual; rujuk `server/app/models/` dan migrasi.
