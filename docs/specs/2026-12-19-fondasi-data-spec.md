# Fondasi Data & Relasi — Dapur Kos
## Problem Statement

Anak kos dan mahasiswa yang memasak sendiri punya stok bahan yang terbatas dan sering terbuang karena mereka tidak tahu harus memasak apa dari bahan yang sedang ada. Aplikasi resep yang ada berangkat dari nama masakan, bukan dari bahan yang sedang dimiliki, sehingga tidak membantu mereka memaksimalkan stok atau merencanakan menu beberapa hari ke depan. Tanpa fondasi data yang jelas, semua fitur itu tidak bisa dibangun dengan andal.

## Solution

Aplikasi mobile yang menjadikan **stok pribadi per akun** sebagai pusat. Rekomendasi resep dihitung dari seberapa banyak bahan di stok yang kepakai, dan planner 3/5/7 hari menyimulasikan konsumsi stok hari-per-hari serta memberi validasi kecukupan. MVP dimulai dari fondasi data dan relasi dengan pendekatan schema-first, lalu disisipkan satu jalur API tipis untuk membuktikan scoring berjalan.

## User Stories

1. Sebagai pengguna baru, saya ingin membuat akun dengan email dan kata sandi, agar stok dan planner saya tersimpan per akun.
2. Sebagai pengguna, saya ingin login dan tetap terautentikasi saat membuka aplikasi lagi, agar tidak perlu menginput kredensial tiap kali.
3. Sebagai pengguna, saya ingin menambah bahan ke stok dengan nama dan jumlah, agar aplikasi tahu apa yang saya punya.
4. Sebagai pengguna, saya ingin menginput jumlah dalam satuan yang saya pakai sehari-hari (butir, gram, buah), agar saya tidak perlu menimbang semua bahan.
5. Sebagai pengguna, saya ingin melihat hint bahwa jumlah saya dinormalisasi ke satuan dasar, agar saya tidak mengira aplikasi mengubah input saya dengan salah.
6. Sebagai pengguna, saya ingin melihat jumlah asli yang saya input berdampingan dengan hasil normalisasi, agar saya bisa memverifikasi konversinya.
7. Sebagai pengguna, saya bisa mengubah jumlah dan satuan stok, agar stok tetap akurat setelah saya pakai atau beli lagi.
8. Sebagai pengguna, saya bisa menghapus bahan dari stok, agar stok tidak berisi barang yang sudah habis.
9. Sebagai pengguna, saya ingin menginput tanggal beli saat menambah stok, agar perkiraan kedaluwarsa dihitung dari waktu yang tepat.
10. Sebagai pengguna, saya ingin mengubah tanggal beli ke "kemarin" atau tanggal lain, agar saya tetap bisa mencatat belanja yang baru diinput beberapa hari kemudian.
11. Sebagai pengguna, saya ingin melihat perkiraan kedaluwarsa untuk setiap bahan, agar saya tahu mana yang harus segera dipakai.
12. Sebagai pengguna, saya ingin mengerti bahwa tanggal kedaluwarsa itu perkiraan, bukan fakta, agar saya tidak mengira aplikasi mengetahui label kemasan saya.
13. Sebagai pengguna dengan bahan berkemasan berlabel, saya ingin mengisi tanggal kedaluwarsa pasti, agar perkiraan program bisa saya timpa dengan data yang saya punya.
14. Sebagai pengguna, saya ingin menambahkan bahan yang belum ada di katalog aplikasi sebagai bahan pribadi, agar stok saya tetap lengkap.
15. Sebagai pengguna, saya ingin melihat label "belum ada resep yang pakai ini" pada bahan pribadi, agar saya tahu bahan itu tidak akan menaikkan rekomendasi.
16. Sebagai pengguna, saya ingin melihat daftar resep dari katalog kurasi aplikasi, agar saya punya inspirasi masak dari stok saya.
17. Sebagai pengguna, saya ingin melihat bahan dan takaran tiap resep, agar saya bisa mengecek apakah stok saya cukup.
18. Sebagai pengguna, saya ingin melihat sumber referensi resep jika tersedia, agar saya bisa menelusuri asal resepnya.
19. Sebagai pengguna, saya ingin melihat resep diurutkan berdasarkan seberapa banyak bahan yang sudah ada di stok saya, agar bahan saya kepakai maksimal.
20. Sebagai pengguna, saya ingin tahu mengapa sebuah resep direkomendasikan, agar saya memahami skornya.
21. Sebagai pengguna, saya ingin resep yang memakai bahan yang segera kedaluwarsa mendapat peringkat lebih tinggi, agar makanan tidak terbuang.
22. Sebagai pengguna, saya ingin tetap melihat resep yang kurang satu bahan, selama skornya tidak berbohong, agar saya punya opsi memasak dengan sedikit belanja tambahan.
23. Sebagai pengguna, saya ingin melihat daftar bahan yang kurang untuk sebuah resep, agar saya bisa menyiapkan belanja tambahan.
24. Sebagai pengguna, saya ingin memilih horizon perencanaan 3, 5, atau 7 hari, agar planner menyesuaikan dengan kebutuhan saya.
25. Sebagai pengguna, saya ingin planner menyimulasikan konsumsi stok dari hari ke hari secara kumulatif, agar hari kelima tidak mengira stok masih penuh seperti hari pertama.
26. Sebagai pengguna, saya ingin melihat hari-hari yang tidak bisa dipenuhi dari stok, agar saya tahu kapan harus berbelanja.
27. Sebagai pengguna, saya ingin melihat daftar bahan yang kurang beserta jumlahnya pada hari yang tidak bisa dipenuhi, agar saya bisa langsung membuat daftar belanja.
28. Sebagai pengguna, saya ingin aplikasi menolak rencana satu bulan ketika stok saya sangat minim, agar saya tidak mendapat rencana yang mustahil dijalani.
29. Sebagai pengguna, saya ingin aplikasi menyarankan memperpendek horizon ketika stok tidak mencukupi, agar saya tetap bisa merencanakan sesuatu yang realistis.
30. Sebagai pengguna, saya ingin mengubah rencana yang sudah dibuat tanpa mengurangi stok, agar saya bebas bereksperimen dengan jadwal makan.
31. Sebagai pengguna, saya ingin menandai satu menu sebagai "sudah dimasak", agar stok baru berkurang saat benar-benar dipakai.
32. Sebagai pengguna, saya ingin pengurangan stok terjadi sekali dan konsisten saat saya menandai menu selesai, agar stok tidak berkurang dua kali.
33. Sebagai pengguna, saya ingin melihat stok saya mengalami perubahan setelah menu dimasak, agar saya bisa memantau sisa bahan.
34. Sebagai pengguna, saya ingin aplikasi memberi pesan yang jelas saat stok tidak cukup, agar saya tidak bingung mengapa resep tidak muncul.
35. Sebagai pengguna, saya ingin data stok saya tidak tercampur dengan akun lain, agar privasi stok saya terjaga.
36. Sebagai pengguna, saya ingin katalog resep dan master bahan sudah tersedia saat aplikasi pertama dipakai, agar saya tidak perlu menginput resep sendiri di awal.
37. Sebagai pengguna, saya ingin aliases bahan seperti "tomat merah" dan "tomato" dikenali sebagai satu bahan, agar stok dan resep tetap cocok walau nama berbeda.
38. Sebagai pengguna, saya ingin konversi satuan berlaku konsisten di stok, resep, dan planner, agar perhitungan tidak bertentangan antarfitur.
39. Sebagai pengembang, saya ingin migrasi skema tercatat dan bisa dijalankan berulang, agar fondasi data bisa berubah tanpa kehilangan data.
40. Sebagai pengembang, saya ingin katalog awal bisa di-seed, agar lingkungan pengujian memiliki data yang sama dengan produksi.

41. Sebagai pengguna, saya ingin menghapus rencana tanpa mengubah stok dan riwayat masak.
42. Sebagai pengguna, saya ingin membatalkan catatan masak dan mengembalikan stok sekali, dengan jaminan idempoten.
43. Sebagai pengguna, saya ingin melihat bahan dengan jumlah habis, terpisah dari state akun baru.
44. Sebagai pengguna, saya ingin mengubah nama dan email akun.
45. Sebagai pengguna, saya ingin meminta dan memakai tautan reset kata sandi yang sekali pakai dan kedaluwarsa.
46. Sebagai pengguna, saya ingin mengaktifkan/menonaktifkan pengingat kedaluwarsa dan mengatur jamnya.
47. Sebagai pengguna, saya ingin menandai dan membatalkan favorit resep, agar daftar `Resep favorit` berisi menu yang saya sukai.
48. Sebagai pengguna, saya ingin melihat resep unggulan dari jumlah favorit terbanyak lintas akun, tanpa mengubah urutan rekomendasi berbasis stok saya.
## Implementation Decisions

- **Pendekatan build: schema-first.** Seluruh tabel, relasi, dan migrasi diselesaikan lebih dulu, lalu satu jalur API tipis ditambahkan di akhir untuk membuktikan scoring dan simulasi planner berjalan. Ini mengikuti arah "dibangun bertahap dari bawah, mulai dari fondasi data & relasi".
- **Stack terkunci:** FastAPI + SQLAlchemy 2.0 async + Alembic + PostgreSQL di server; autentikasi native Python; Flutter dengan Riverpod, Dio, go_router, dan flutter_secure_storage di mobile.
- **Entitas inti:**
  - `users`: identitas akun dan kredensial (schema `auth`).
  - `ingredients`: master bahan dengan nama, `owner_id` nullable, `base_unit`, dan `shelf_life_days`. `owner_id = NULL` berarti katalog bersama; terisi berarti bahan pribadi milik satu akun.
  - `ingredient_aliases`: alias bahan, unik per pasangan bahan-alias.
  - `ingredient_conversions`: pasangan satuan dan faktor konversi ke satuan dasar. Baris dengan `ingredient_id = NULL` berlaku global; baris dengan `ingredient_id` terisi khusus untuk bahan itu.
  - `ingredient_images`: gambar bahan 1:N, berisi `url`, `source`, `provider`, `storage_key`, metadata opsional, `position`, `is_primary`, dan `uploaded_by`.
  - `recipes`: judul, jumlah porsi, dan `sumber_referensi` nullable. Langkah tidak disimpan di tabel ini.
  - `recipe_ingredients`: relasi resep-bahan dengan jumlah dan satuan.
  - `recipe_steps`: langkah memasak 1:N per resep, diurutkan dengan `position`.
  - `recipe_images`: gambar resep dengan kolom yang sama seperti `ingredient_images`.
  - `pantry_items`: stok per akun dengan jumlah asli dan ternormalisasi, `purchased_at`, `created_at`, `exact_expiry` nullable, dan relasi ke bahan. Satuan hasil normalisasi dibaca dari `ingredients.base_unit`, tidak diduplikat. Jumlah 0 menandakan bahan habis.
  - `meal_plans`: akun, tanggal mulai, dan jumlah hari horizon.
  - `meal_plan_entries`: tanggal, resep, dan porsi dalam sebuah rencana.
  - `cooked_log`: catatan menu yang benar-benar dimasak beserta porsi, waktu, `undone_at`, dan `reversal_of_id` untuk pembatalan idempoten.
  - `recipe_favorites`: relasi 1 hati per pasangan `(user_id, recipe_id)` dengan unique constraint; menjadi sumber jumlah favorit global untuk "Resep unggulan".
  - `user_preferences`: pengingat kedaluwarsa 1:1 per akun (status aktif dan jam).
- **Normalisasi satuan:** konversi ke satuan dasar terjadi saat data disimpan, memakai tabel konversi. Input asli tetap ditampilkan berdampingan dengan nilai ternormalisasi. Antarmuka wajib menampilkan hint bahwa data dinormalisasi agar pengguna tidak mengira nilainya diubah secara keliru.
- **Perkiraan kedaluwarsa:** dihitung dari `COALESCE(purchased_at, created_at) + shelf_life_days`. Form stok menyediakan `tanggal_beli` dengan default hari ini serta opsi "kemarin" dan pemilih tanggal. `exact_expiry` bisa meng-overwrite perkiraan. Semua tampilan menyebutnya sebagai perkiraan. Faktor kedaluwarsa hanya menjadi bobot halus dalam peringkat resep, bukan filter keras, agar bahan yang masih layak tidak dibuang karena estimasi meleset.
- **Bahan pribadi:** bahan di luar katalog boleh disimpan untuk akun yang menginputnya, ditandai, dan diberi label bahwa tidak ada resep yang memakainya. Bahan ini tidak pernah menyumbang skor rekomendasi. Alias tetap berlaku untuk bahan yang sudah ada di master.
- **Katalog resep:** resep bersifat kurasi internal, bukan input pengguna pada MVP.
- **Scoring:** deterministik. Skor utama adalah rasio bahan resep yang tersedia di stok terhadap total bahan resep, dengan bobot halus untuk bahan yang segera kedaluwarsa. Tidak ada embedding atau peringkat ML pada MVP.
- **Favorit & resep unggulan (Opsi B, 22 Des):** `recipe_favorites` menyimpan satu baris per `(user_id, recipe_id)`; toggle bersifat idempoten (`PUT` menambah bila belum ada, `DELETE` menghapus bila ada). Jumlah favorit global dihitung lintas akun; resep dengan jumlah terbanyak menjadi "Resep unggulan" dengan tie-break deterministik (urutan `recipes.created_at`, `id`). Jumlah favorit **tidak** ikut menghitung skor atau menggeser urutan `Rekomendasi`; keduanya tetap murni berbasis stok. Daftar `Resep favorit` difilter `user_id` akun yang login.
- **Planner:** bersifat simulasi. Rencana dibuat dan diubah tanpa mengubah stok. Simulasi menghitung konsumsi kumulatif hari 1 sampai N memakai satuan yang sudah ternormalisasi. Hari yang tidak tercukupi ditandai "butuh restock" beserta daftar bahan kurang dan jumlahnya. Ketidakcocokan ekstrem (misal rencana satu bulan dengan stok minim) ditolak lebih awal dengan saran memperpendek horizon atau menyusun daftar belanja.
- **Konsumsi stok:** pengurangan stok hanya terjadi lewat `cooked_log` ketika pengguna menandai menu sudah dimasak, secara transaksional dan hanya sekali per pencatatan. Pembatalan dicatat dengan `undone_at` + `reversal_of_id` dan mengembalikan stok sekali; undo ulang ditolak.
- **Autentikasi:** token disimpan di flutter_secure_storage — keputusan yang diambil untuk konsisten dengan stack yang sudah dikunci.
- **Kontrak API (seam):** endpoint untuk register/login; lupa dan reset kata sandi; CRUD pantry items termasuk filter `status=habis`; daftar dan rekomendasi resep; `PUT/DELETE /recipes/{recipe_id}/favorite` dan `GET /recipes/featured`; pratinjau rencana yang tidak menulis data; simpan, ubah, dan hapus rencana; pencatatan menu selesai + undo; `GET/PATCH /users/me`; pengaturan pengingat. Semua respons memakai bentuk data yang sama antara pratinjau dan rencana tersimpan.
- **Migrasi:** skema dibuat lewat Alembic agar perubahan fondasi dapat dijalankan ulang dan dilacak. Seed katalog memakai skrip idempoten `python -m app.seed` yang dipanggil terpisah dari migrasi.
- **Gambar:** satu bahan atau resep dapat memiliki banyak gambar lewat tabel 1:N `ingredient_images` dan `recipe_images`. `source` bernilai `seed`, `link`, atau `upload`. Gambar seed berasal dari katalog, `link` diisi pengguna sebagai URL, dan `upload` disiapkan untuk Cloudinary. Kolom `provider` dan `storage_key` (public_id Cloudinary) sudah ada sejak skema pertama sehingga mengaktifkan upload kemudian tidak memerlukan migrasi.
- **Tahapan gambar:** Tahap 1 hanya schema, model, dan docs. Tahap 2 mendukung gambar via link/seed tanpa storage. Tahap 3 menambah upload Cloudinary (implementasi `StorageService`, endpoint, dan test tiruan) bila benar-benar dibutuhkan. Tidak ada kode upload maupun env var Cloudinary pada tahap 1 dan 2.
- **Konversi dua lapis:** pencarian konversi mengutamakan baris per-bahan, lalu jatuh ke baris global. Satuan universal (gram↔kilogram, mililiter↔liter) cukup satu baris global; satuan yang bergantung pada bahan (butir, buah) memakai baris per-bahan.
- **`horizon_days`:** tidak ada check di database. Pratinjau boleh menerima horizon di luar 3/5/7 untuk dinilai dan disarankan memperpendek; validasi Pydantic membatasi nilai yang disimpan ke 3/5/7. Aturan ini mengikuti `AGENTS.md`: validasi input ada di Pydantic, bukan di constraint database.
- **Tahapan implementasi:** (1) schema, model, docs, dan verifikasi hijau; (2) endpoint domain, CRUD gambar via link, dan seed katalog; (3) upload Cloudinary saat ada kebutuhan nyata.
- **Status implementasi (2026-12-23):** tahap 2 tersedia di server: endpoint pantry, resep/rekomendasi/favorit, planner, cooked log, profil, dan preferensi. Seed idempoten hanya mengisi katalog bersama; akun tetap dibuat melalui registrasi manual. Mobile masih memakai repository mock dan belum terhubung ke API.
- **Sumber kebenaran:** PRD dan spec ini mengikat. Jika `AGENTS.md` bertentangan, misalnya catatan tentang kalori per 100g, PRD yang menang: estimasi kalori dan ringkasan gizi berada di luar MVP sehingga tidak ada kolom kalori di skema.

## Testing Decisions

- **Definisi test baik:** menguji perilaku eksternal — status dan isi respons HTTP, serta efek samping yang teramati lewat API — bukan helper internal, rumus privat, atau detail implementasi.
- **Satu seam utama:** batas HTTP server FastAPI. Seam auth sudah terbukti lewat test yang ada; perilaku domain menyusul lewat endpoint yang sama: normalisasi dan hint lewat respons pantry, perkiraan kedaluwarsa lewat field respons, scoring lewat endpoint rekomendasi, validasi dan konsumsi kumulatif lewat pratinjau rencana, serta pengurangan stok lewat pencatatan menu selesai.
- **Infrastruktur baru:** klien HTTP asynchronous terhadap aplikasi dengan skema database terpisah untuk tes, fixture katalog bahan dan resep yang di-seed, serta pengujian bahwa migrasi dapat dijalankan dari kosong.
- **Mobile menyusul:** seam boundary repository/Dio dipakai setelah seam server stabil; pengujian widget memakai repository tiruan, bukan server sungguhan. Ini sengaja ditunda agar jumlah seam tetap satu pada tahap ini.
- **Batas seam tahap 1:** tahap schema hanya diverifikasi lewat `pytest`, `alembic check`, dan migrasi dari database kosong. Tidak ada test jaringan karena upload Cloudinary ditunda; saat diaktifkan pada tahap 3, test memakai `StorageService` tiruan.
- **Prior art:** pola pengujian sudah ada di server untuk auth (test HTTP end-to-end dengan klien asynchronous dan fixture sesi); Flutter baru memiliki test scaffold.

## Out of Scope

- Fitur sosial: upload, berbagi, dan komentar resep antar pengguna.
- Fitur visi atau CNN: memindai foto kulkas atau struk belanja.
- Peringkat berbasis embedding/ML dan pembelajaran dari riwayat pengguna.
- Resep yang dibuat dan dipublikasikan pengguna pada MVP.
- Estimasi kalori, ringkasan gizi harian/mingguan, dan penyimpanan kalori per 100g.
- Upload gambar ke penyedia eksternal pada MVP — ditunda ke tahap 3, kolomnya sudah disiapkan di skema.
- Sinkronisasi offline dan dukungan multi-perangkat konkret.
- Pembangunan aplikasi iOS (repo mobile saat ini baru memiliki scaffold Android).

## Further Notes

- Spec ini disimpan sebagai file lokal di workspace. Tidak memakai papan tugas eksternal, tidak perlu dipublish atau diberi label.
- Root workspace adalah git repo dengan remote `origin`; status dan branch mengikuti repo utama. Belum ada file ADR atau glosarium proyek yang ditemukan.
- Keputusan yang diambil oleh asisten, bukan kesepakatan eksplisit pengguna: opsi bahan pribadi (B), penyimpanan token di flutter_secure_storage, dan pemilihan satu seam HTTP. Pengguna bisa mengganti salah satu tanpa mengubah arah keseluruhan.
- Keputusan gambar, konversi dua lapis, `horizon_days`, dan penundaan upload disepakati pengguna pada 2026-12-21. Skema diwujudkan sebagai model SQLAlchemy di `server/app/models/` dan dikelola lewat migrasi Alembic di `server/migrations/versions/`.
- Kata "perkiraan" pada kedaluwarsa dan "dinormalisasi" pada satuan adalah bagian dari pengalaman pengguna, bukan sekadar detail teknis, dan harus muncul di antarmuka.
