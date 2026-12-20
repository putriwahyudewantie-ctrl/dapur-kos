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
## Implementation Decisions

- **Pendekatan build: schema-first.** Seluruh tabel, relasi, dan migrasi diselesaikan lebih dulu, lalu satu jalur API tipis ditambahkan di akhir untuk membuktikan scoring dan simulasi planner berjalan. Ini mengikuti arah "dibangun bertahap dari bawah, mulai dari fondasi data & relasi".
- **Stack terkunci:** FastAPI + SQLAlchemy 2.0 async + Alembic + PostgreSQL di server; autentikasi native Python; Flutter dengan Riverpod, Dio, go_router, dan flutter_secure_storage di mobile.
- **Entitas inti:**
  - `users`: identitas akun dan kredensial.
  - `ingredients`: master bahan bersama dengan nama, satuan dasar, `shelf_life_days`, dan daftar alias.
  - `ingredient_conversions`: pasangan satuan dan faktor konversi ke satuan dasar.
  - `recipes`: judul, langkah, jumlah porsi, dan `sumber_referensi` yang nullable untuk menampung referensi yang nanti dicari tim.
  - `recipe_ingredients`: relasi resep-bahan dengan jumlah dan satuan.
  - `pantry_items`: stok per akun dengan bahan, jumlah, satuan, `purchased_at`, `created_at`, `exact_expiry` nullable, dan penanda bahan pribadi.
  - `meal_plans`: akun, tanggal mulai, dan jumlah hari horizon.
  - `meal_plan_entries`: tanggal, resep, dan porsi dalam sebuah rencana.
  - `cooked_log`: catatan menu yang benar-benar dimasak beserta porsi dan waktunya.
- **Normalisasi satuan:** konversi ke satuan dasar terjadi saat data disimpan, memakai tabel konversi. Input asli tetap ditampilkan berdampingan dengan nilai ternormalisasi. Antarmuka wajib menampilkan hint bahwa data dinormalisasi agar pengguna tidak mengira nilainya diubah secara keliru.
- **Perkiraan kedaluwarsa:** dihitung dari `COALESCE(purchased_at, created_at) + shelf_life_days`. Form stok menyediakan `tanggal_beli` dengan default hari ini serta opsi "kemarin" dan pemilih tanggal. `exact_expiry` bisa meng-overwrite perkiraan. Semua tampilan menyebutnya sebagai perkiraan. Faktor kedaluwarsa hanya menjadi bobot halus dalam peringkat resep, bukan filter keras, agar bahan yang masih layak tidak dibuang karena estimasi meleset.
- **Bahan pribadi:** bahan di luar katalog boleh disimpan untuk akun yang menginputnya, ditandai, dan diberi label bahwa tidak ada resep yang memakainya. Bahan ini tidak pernah menyumbang skor rekomendasi. Alias tetap berlaku untuk bahan yang sudah ada di master.
- **Katalog resep:** resep bersifat kurasi internal, bukan input pengguna pada MVP.
- **Scoring:** deterministik. Skor utama adalah rasio bahan resep yang tersedia di stok terhadap total bahan resep, dengan bobot halus untuk bahan yang segera kedaluwarsa. Tidak ada embedding atau peringkat ML pada MVP.
- **Planner:** bersifat simulasi. Rencana dibuat dan diubah tanpa mengubah stok. Simulasi menghitung konsumsi kumulatif hari 1 sampai N memakai satuan yang sudah ternormalisasi. Hari yang tidak tercukupi ditandai "butuh restock" beserta daftar bahan kurang dan jumlahnya. Ketidakcocokan ekstrem (misal rencana satu bulan dengan stok minim) ditolak lebih awal dengan saran memperpendek horizon atau menyusun daftar belanja.
- **Konsumsi stok:** pengurangan stok hanya terjadi lewat `cooked_log` ketika pengguna menandai menu sudah dimasak, secara transaksional dan hanya sekali per pencatatan. Pembatalan dicatat dengan `undone_at` + `reversal_of_id` dan mengembalikan stok sekali; undo ulang ditolak.
- **Autentikasi:** token disimpan di flutter_secure_storage — keputusan yang diambil untuk konsisten dengan stack yang sudah dikunci.
- **Kontrak API (seam):** endpoint untuk register/login; lupa dan reset kata sandi; CRUD pantry items termasuk filter `status=habis`; daftar dan rekomendasi resep; pratinjau rencana yang tidak menulis data; simpan, ubah, dan hapus rencana; pencatatan menu selesai + undo; `GET/PATCH /users/me`; pengaturan pengingat. Semua respons memakai bentuk data yang sama antara pratinjau dan rencana tersimpan.
- **Migrasi:** skema dibuat lewat Alembic agar perubahan fondasi dapat dijalankan ulang dan dilacak. Seed katalog memakai skrip idempoten `python -m app.seed` yang dipanggil terpisah dari migrasi.

## Testing Decisions

- **Definisi test baik:** menguji perilaku eksternal — status dan isi respons HTTP, serta efek samping yang teramati lewat API — bukan helper internal, rumus privat, atau detail implementasi.
- **Satu seam utama:** batas HTTP server FastAPI. Tidak ada seam existing karena kedua repo masih berupa scaffold. Semua perilaku fondasi diuji melalui endpoint: normalisasi dan hint lewat respons pantry, perkiraan kedaluwarsa lewat field respons, scoring lewat endpoint rekomendasi, validasi dan konsumsi kumulatif lewat pratinjau rencana, serta pengurangan stok lewat pencatatan menu selesai.
- **Infrastruktur baru:** klien HTTP asynchronous terhadap aplikasi dengan skema database terpisah untuk tes, fixture katalog bahan dan resep yang di-seed, serta pengujian bahwa migrasi dapat dijalankan dari kosong.
- **Mobile menyusul:** seam boundary repository/Dio dipakai setelah seam server stabil; pengujian widget memakai repository tiruan, bukan server sungguhan. Ini sengaja ditunda agar jumlah seam tetap satu pada tahap ini.
- **Prior art:** belum ada pola pengujian di repo; Flutter hanya memiliki test scaffold dan server belum memiliki test sama sekali.

## Out of Scope

- Fitur sosial: upload, berbagi, dan komentar resep antar pengguna.
- Fitur visi atau CNN: memindai foto kulkas atau struk belanja.
- Peringkat berbasis embedding/ML dan pembelajaran dari riwayat pengguna.
- Resep yang dibuat dan dipublikasikan pengguna pada MVP.
- Estimasi kalori dan ringkasan gizi harian/mingguan.
- Sinkronisasi offline dan dukungan multi-perangkat konkret.
- Pembangunan aplikasi iOS (repo mobile saat ini baru memiliki scaffold Android).

## Further Notes

- Spec ini disimpan sebagai file lokal di workspace. Tidak memakai papan tugas eksternal, tidak perlu dipublish atau diberi label.
- Root workspace adalah git repo dengan remote `origin`; status dan branch mengikuti repo utama. Belum ada file ADR atau glosarium proyek yang ditemukan.
- Keputusan yang diambil oleh asisten, bukan kesepakatan eksplisit pengguna: opsi bahan pribadi (B), penyimpanan token di flutter_secure_storage, dan pemilihan satu seam HTTP. Pengguna bisa mengganti salah satu tanpa mengubah arah keseluruhan.
- Kata "perkiraan" pada kedaluwarsa dan "dinormalisasi" pada satuan adalah bagian dari pengalaman pengguna, bukan sekadar detail teknis, dan harus muncul di antarmuka.
