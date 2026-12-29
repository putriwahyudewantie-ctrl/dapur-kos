# PRD — Dapur Kos

## 1. Executive Summary

**Problem Statement:** Mahasiswa dan anak kos yang memasak sendiri sering membiarkan bahan terbuang karena tidak tahu harus memasak apa dari stok yang sedang ada; aplikasi resep yang ada berangkat dari nama masakan, bukan dari bahan yang dimiliki.

**Proposed Solution:** Aplikasi mobile yang menjadikan stok pribadi per akun sebagai pusat, lalu memberi rekomendasi resep berdasarkan seberapa banyak bahan di stok yang kepakai, dan perencana menu 3/5/7 hari yang menyimulasikan konsumsi stok serta menolak rencana yang tidak realistis.

**Success Criteria:**

1. Minimal 70% dari bahan yang tercatat di stok terpakai dalam 7 hari, diukur dari pencatatan "sudah dimasak" dibanding stok awal minggu tersebut.
2. Minimal 60% dari pengguna aktif mingguan membuat atau menyimpan rencana makan minimal sekali per minggu.
3. Rata-rata pengguna membuka aplikasi minimal 3 kali per minggu.
4. Nol kasus dari 50 skenario uji validasi menghasilkan rencana yang tidak bisa dipenuhi stok tanpa penanda "butuh restock".

## 2. User Experience & Functionality

### User Personas

- **Pengguna utama:** mahasiswa atau anak kos yang memasak sendiri.
- **Asumsi yang dipakai (usulan asisten, bisa dikoreksi):** dapur minimal dengan satu kompor, tidak memiliki timbangan sehingga perlu menginput dalam butir/gram/buah, belanja sekitar seminggu sekali, dan ingin mengurangi makanan terbuang.
- **Kebutuhan inti:** tahu harus memasak apa dari bahan yang ada, tahu kapan bahan harus dipakai, dan bisa menyusun jadwal makan beberapa hari ke depan tanpa kehabisan bahan di tengah.

### User Stories

1. **Sebagai pengguna baru, saya ingin membuat akun dan login, agar stok dan rencana saya tersimpan per akun.**
   - Register dengan email dan kata sandi berhasil dan mengembalikan token.
   - Email yang sudah terdaftar ditolak dengan pesan yang jelas.
   - Token tersimpan aman di perangkat dan dipakai untuk permintaan berikutnya.

2. **Sebagai pengguna, saya ingin menambah bahan ke stok dengan jumlah dan satuan, agar aplikasi tahu apa yang saya punya.**
   - Bahan dari katalog bisa dipilih dan jumlah beserta satuannya diinput.
   - Data tersimpan untuk akun yang sedang login dan muncul di daftar stok.
   - Satuan yang tidak dikenal ditolak atau ditandai sebelum disimpan.

3. **Sebagai pengguna, saya ingin melihat bahwa jumlah saya dinormalisasi, agar saya tidak mengira aplikasi mengubah input saya dengan salah.**
   - Nilai asli dan hasil normalisasi tampil berdampingan.
   - Hint bahwa data dinormalisasi muncul di form dan di detail stok.
   - Konversi memakai satu tabel yang sama untuk stok, resep, dan planner.

6. **Sebagai pengguna, saya ingin menyimpan bahan yang belum ada di katalog sebagai bahan pribadi, agar stok saya tetap lengkap.**
   - Bahan pribadi hanya terlihat oleh akun yang menginputnya.
   - Bahan diberi label "belum ada resep yang pakai ini".
   - Bahan pribadi tidak menaikkan skor resep mana pun.

7. **Sebagai pengguna, saya ingin melihat katalog resep kurasi bersama bahan, takaran, dan porsi, agar saya punya inspirasi tanpa menginput resep sendiri.**
   - Daftar resep menampilkan judul, bahan, takaran, dan jumlah porsi.
   - Sumber referensi ditampilkan jika tersedia.
   - Katalog sudah tersedia saat aplikasi pertama dipakai.

8. **Sebagai pengguna, saya ingin resep diurutkan dari seberapa banyak bahan saya yang kepakai, agar stok saya tidak mubazir.**
   - Urutan ditentukan dari rasio bahan resep yang tersedia di stok terhadap total bahan resep.
   - Stok dan input yang sama selalu menghasilkan urutan yang sama.
   - Alasan skor ditampilkan, misalnya "4 dari 5 bahan ada di stok".

9. **Sebagai pengguna, saya ingin melihat bahan yang kurang dari sebuah resep, agar saya bisa menyiapkan belanja tambahan.**
   - Resep yang kurang satu bahan tetap muncul dengan penanda.
   - Daftar bahan kurang beserta jumlahnya ditampilkan.

10. **Sebagai pengguna, saya ingin memilih rencana 3, 5, atau 7 hari, agar planner menyesuaikan dengan kebutuhan saya.**
    - Horizon bisa dipilih dari 3, 5, atau 7 hari.
    - Setiap hari bisa berisi satu atau lebih menu beserta porsi.

11. **Sebagai pengguna, saya ingin planner menyimulasikan stok dari hari ke hari, agar hari kelima tidak mengira stok masih penuh seperti hari pertama.**
    - Simulasi hari ke-N memakai sisa stok setelah hari 1 sampai N-1.
    - Hari yang tidak cukup ditandai "butuh restock" dan mencantumkan bahan yang kurang.
    - Pratinjau rencana tidak menulis perubahan ke stok.

12. **Sebagai pengguna, saya ingin rencana mustahil ditolak, agar saya tidak mendapat jadwal yang tidak bisa dijalani.**
    - Rencana dengan horizon jauh melebihi stok ditolak dengan pesan yang jelas.
    - Saran berupa persingkatan horizon atau daftar belanja ditampilkan.
    - Seluruh 50 skenario uji lolos tanpa menghasilkan rencana mustahil yang tidak ditandai.

13. **Sebagai pengguna, saya ingin mengubah rencana tanpa mengurangi stok, agar saya bebas mencoba jadwal berbeda.**
    - Menambah, mengubah, atau menghapus menu dalam rencana tidak mengubah stok.
    - Rencana tersimpan per akun dan bisa dibuka kembali.

14. **Sebagai pengguna, saya ingin menandai menu sebagai "sudah dimasak", agar stok baru berkurang saat benar-benar dipakai.**
    - Menandai menu memotong stok sesuai porsi yang dimasak.
    - Menandai menu dua kali tidak memotong stok dua kali.
    - Sisa stok yang ditampilkan sesuai dengan hasil pemotongan.

15. **Sebagai pengguna, saya ingin nama bahan yang berbeda tetap dikenali sebagai satu bahan, agar stok dan resep tetap cocok.**
    - "Tomat merah" dan "tomato" dikenali sebagai "tomat".
    - Alias berlaku baik saat menginput stok maupun saat mencocokkan resep.

16. **Sebagai pengguna, saya ingin data saya terpisah dari pengguna lain, agar privasi stok saya terjaga.**
    - Stok dan rencana akun lain tidak bisa diakses.
    - Token yang sudah kedaluwarsa ditolak dengan pesan yang jelas.

18. **Sebagai pengguna, saya ingin menghapus atau membatalkan rencana, agar jadwal yang salah tidak mengganggu.**
    - Menghapus rencana tidak mengubah stok dan tidak menghapus riwayat masak.
    - Rencana kosong menjadi state setelah penghapusan.

19. **Sebagai pengguna, saya ingin membatalkan catatan masak dari riwayat, agar kesalahan pencatatan bisa diperbaiki.**
    - Pembatalan mengembalikan stok yang dipotong, hanya sekali per catatan.
    - Catatan yang sudah dibatalkan tidak bisa dibatalkan ulang.

20. ~~**Sebagai pengguna, saya ingin melihat bahan yang habis, agar saya tahu apa yang perlu dibeli.**~~ — dibatalkan 26 Des 2026; daftar `Lihat bahan habis` dihapus dari UI.

21. **Sebagai pengguna, saya ingin mengubah nama dan email akun, agar data profil tetap akurat.**
    - Perubahan profil tidak mengubah stok, rencana, atau riwayat.

22. **Sebagai pengguna, saya ingin meminta tautan reset kata sandi, agar bisa masuk lagi saat lupa kata sandi.**
    - Permintaan memberi konfirmasi tanpa membocorkan apakah email terdaftar.
    - Tautan reset berlaku sekali dan kedaluwarsa.

24. **Sebagai pengembang, saya ingin skema bisa dijalankan ulang dan katalog bisa di-seed, agar fondasi data dapat berubah tanpa kehilangan data.**
    - Migrasi berhasil dijalankan dari database kosong.
    - Seed katalog menghasilkan data yang sama di semua lingkungan.

25. **Sebagai pengguna, saya ingin melihat foto bahan dan resep, agar lebih mudah mengenali stok dan masakan.**
    - Bahan dan resep menampilkan satu foto utama dengan fallback blok warna dan ikon bila foto tidak ada.
    - Beberapa foto per item bisa diurutkan dan ditandai sebagai foto utama.
    - Sumber foto berasal dari katalog, tautan yang dimasukkan pengguna, atau unggahan yang menyusul.

26. **Sebagai pengguna, saya ingin menandai resep favorit dan melihat resep yang paling banyak disukai, agar tahu resep mana yang paling disukai banyak orang.**
    - Satu akun hanya bisa memberi satu hati per resep dan dapat membatalkannya (toggle idempoten).
    - Jumlah favorit dihitung global lintas akun; resep dengan jumlah favorit terbanyak ditampilkan sebagai "Resep unggulan" (kartu unggulan di halaman `Resep`).
    - Jumlah favorit global **tidak** mengubah urutan rekomendasi deterministik berbasis stok pada user story 8.
    - Daftar `Resep favorit` hanya menampilkan hati milik akun yang sedang login.

### Alur Beranda, Dapur, dan Rekomendasi

Aplikasi dibuka di `Splash` dengan tiga opsi: `Masuk`, `Daftar`, atau `Jelajahi dulu tanpa akun`. Opsi terakhir langsung membuka `Beranda` (tab pertama dari empat: `Beranda · Resep · Rencana · Profil`), bukan daftar stok lengkap; login diwajibkan hanya saat aksi tulis pertama (stok, rencana, favorit, catat masak) melalui **route `Masuk`**, lalu aksi yang tertahan dilanjutkan setelah sesi valid. Pengguna yang sudah login juga masuk ke `Beranda`, bukan langsung ke daftar stok lengkap. `Beranda` menyapa pengguna, menampilkan 3 rekomendasi resep terdekat (urutan deterministik yang sama dengan rekomendasi, user story 8) beserta rasio bahan tersedia dan daftar bahan yang kurang (termasuk bila stok belum cukup 100%, agar pengguna langsung tahu berapa bahan lagi yang dibutuhkan), serta ringkasan `Sisa stokmu` maksimal 6 bahan dan tautan `Lihat semua stok ›`. Halaman `Dapur` (`Stok`) dibuka dari tautan tersebut dan menampilkan seluruh stok aktif tanpa batas jumlah, pencarian bahan, serta pintu tambah/ubah/hapus bahan.

Pemisahan ini hanya lapisan UI/navigasi mobile. Kontrak backend tidak berubah: rekomendasi tetap deterministik dari rasio bahan tersedia, stok tetap di-scoped per `user_id`, dan tidak ada endpoint atau tabel baru yang diperlukan. Pencarian bahan (dengan normalisasi alias) dan pengurutan sisa stok ASC/DESC dilakukan di klien atas data stok akun; form tambah bahan dibuka sebagai drawer dan memakai katalog bahan dari seed yang sudah ada, jadi API tidak butuh parameter baru.

Estimasi kedaluwarsa (tanggal beli, tanggal pasti, `shelf_life_days`, pengingat kedaluwarsa) dihapus dari produk pada 23 Des 2026: pengguna tahu sendiri kapan bahan layak dipakai dan estimasi otomatis tidak bisa dijamin akurat. Rekomendasi tidak lagi memakai bobot kedaluwarsa; skor murni rasio bahan tersedia.

### Keputusan interaksi & identitas bahan (28 Des 2026)

- Tombol aksi (`Simpan`, `Tambah`, `Ubah`, `Hapus`, `Batal`, `Tandai & potong`) selalu menampilkan pop-up (sheet input, dialog konfirmasi, atau toast sukses) di halaman yang sama dengan latar scrim semi-transparan; aksi yang berhasil tidak memindahkan pengguna ke halaman konfirmasi baru.
- Drawer `Tambah bahan` menyertakan pencarian bahan katalog inline (mendukung kunci nama kanonik) dan menampilkan satuan konversi yang valid dari server (`iket`, `sdm`, `kilogram`, `liter`, dll.).
- Fitur **Simpan Rencana** (`status = active`, toast `Rencana tersimpan`) dan **Simpan Draft** (`status = draft`, toast `Draf tersimpan`) dibedakan secara eksplisit. Halaman `Rencana` menampilkan segmen `Aktif · Draf · Selesai` untuk mengelola rencana aktif, draf yang belum difinalisasi, dan rencana yang seluruh menunya sudah dimasak — tanpa membuat halaman baru.
- Seluruh tombol mutasi (simpan, ubah, hapus, tandai masak, undo) mencegah klik berulang selama permintaan masih berjalan dan menampilkan indikator sibuk.
- Halaman `Profil` berisi kartu akun (→ `Ubah profil`), `Riwayat masak`, `Akun & keamanan`, `Tentang normalisasi`, dan `Keluar`. Daftar `Resep favorit` dibuka dari tab `Resep`, stok lengkap dari `Beranda`; keduanya tidak diulang di `Profil`.
- Nama bahan dikenali secara kanonik (huruf kecil tanpa spasi + alias), sehingga `Madu`, `madu`, dan `M adu` adalah satu bahan. Satuan yang belum punya konversi (mis. `botol`) dipertahankan apa adanya dan tidak dipaksa menjadi liter; stok dalam beberapa satuan asli tampil dalam satu kartu bahan berdampingan dengan nilai ternormalisasi.

### Mode offline (29 Des 2026)

- Server tetap *source of truth*. HP menyimpan **snapshot baca** (katalog + stok/rencana/riwayat/favorit terakhir per akun) dan **outbox tulis sementara** di SQLite privat aplikasi; perubahan offline langsung tampil di UI (0 ms) lalu di-replay ke server saat online dengan `X-Client-Request-Id` agar retry tidak memotong stok dua kali.
- Status jujur satu baris **hanya saat dibutuhkan**: *"N perubahan menunggu sinkron"* bila ada antrean offline, *"Belum tersinkron"* bila sesi belum terverifikasi; kondisi normal tidak menampilkan baris status. Saat `Tandai & potong` offline, catatan masak langsung muncul; angka stok dan rekomendasi diperbarui setelah sinkron karena perhitungan tetap di server.
- Jika sesi berakhir saat sinkron, pengguna diminta masuk lagi tanpa kehilangan antrean perubahan.

### Non-Goals

- Fitur sosial: upload, berbagi, dan komentar resep antar pengguna. Pengecualian ringan: angka favorit global untuk "Resep unggulan" (user story 26) tidak membuka fitur sosial penuh, profil publik, atau komentar.
- Pemindaian foto kulkas atau struk belanja dengan visi komputer/CNN.
- Peringkat berbasis embedding atau machine learning pada MVP.
- Resep yang dibuat dan dipublikasikan oleh pengguna pada MVP.
- Estimasi kalori, ringkasan gizi harian/mingguan, dan penyimpanan kalori per 100g.
- Unggah gambar ke penyedia eksternal pada MVP — ditunda ke tahap 3; kolom `provider` dan `storage_key` sudah disiapkan di skema.
- Dukungan iOS pada MVP (sinkronisasi offline Android sudah masuk cakupan implementasi 29 Des 2026).

## 3. AI System Requirements

Pada MVP tidak ada sistem AI/ML — peringkat resep dihitung secara deterministik. Bagian ini dicantumkan untuk menegaskan batas tersebut dan cara menilai kualitas peringkat.

- **Tool Requirements:** fungsi scoring deterministik, tabel konversi satuan, master bahan, dan katalog resep. Tidak ada model, API eksternal, atau embedding yang dipakai.
- **Evaluation Strategy:**
  - 50 skenario stok dengan hasil urutan yang diharapkan; 100% harus reproducible untuk input yang sama.
  - Penandaan "butuh restock" dibandingkan dengan simulasi manual pada 50 skenario; target sesuai Success Criteria nomor 4.
  - Urutan hanya bergantung pada rasio bahan tersedia per resep dengan tie-break judul yang deterministik, tanpa faktor kedaluwarsa.
  - Ranking berbasis embedding baru dievaluasi pada v2.0, setelah ada data histories pengguna.

## 4. Technical Specifications

### Architecture Overview

Aplikasi Flutter mengirim permintaan ke server FastAPI; server menyimpan dan membaca data melalui SQLAlchemy asynchronous ke PostgreSQL; perubahan skema dikelola dengan Alembic. Alur data utama: input stok dinormalisasi lalu disimpan; katalog resep dipakai untuk mencocokkan bahan; permintaan rekomendasi menghasilkan urutan resep; pratinjau planner mensimulasikan konsumsi tanpa menulis data; pencatatan "sudah dimasak" memotong stok secara transaksional.

Pendekatan schema-first berarti tahap 1 hanya membangun fondasi data dan relasi: seluruh tabel domain, termasuk tabel gambar, sudah lengkap agar fase berikutnya tidak memerlukan migrasi tambahan. PRD ini dan `docs/specs/2026-12-19-fondasi-data-spec.md` menjadi sumber kebenaran bila ada catatan lain yang bertentangan, termasuk penyimpanan kalori yang memang dikecualikan dari MVP.

### Integration Points

- **API:** register dan login; tambah/ubah/hapus dan lihat stok; lihat resep dan minta rekomendasi; tandai/batalkan favorit resep dan lihat resep unggulan; pratinjau rencana; simpan dan ubah rencana; catat menu selesai.
- **Database:** tabel pengguna, master bahan dan alias, konversi satuan, gambar bahan dan resep, resep, relasi resep-bahan, langkah resep, favorit resep per akun, stok per akun, rencana, isi rencana, dan catatan menu selesai. Skema diwujudkan sebagai model SQLAlchemy di `server/app/models/` dan dikelola lewat migrasi Alembic di `server/migrations/versions/`.
- **Gambar:** relasi 1:N `ingredient_images` dan `recipe_images` dengan `source` = `seed` | `link` | `upload`. Tahap 2 hanya memakai seed dan tautan; upload Cloudinary menyusul di tahap 3 tanpa perubahan skema.
- **Autentikasi:** native di Python; token disimpan di `flutter_secure_storage` pada perangkat.
- **Konfigurasi awal:** seed katalog bahan, konversi satuan, dan resep kurasi memakai skrip idempoten yang dipanggil terpisah dari Alembic, menyusul pada tahap 2.

### Security & Privacy

- Kata sandi disimpan dalam bentuk hash, bukan teks biasa.
- Setiap permintaan stok dan rencana dibatasi pada akun yang sedang login.
- Token kedaluwarsa ditolak di server.
- Input jumlah, satuan, dan tanggal divalidasi di server sebelum disimpan.
- Bahan pribadi tidak pernah dipakai untuk mencocokkan resep akun lain.

## 5. Risks & Roadmap

### Phased Rollout

- **Tahap 1 — fondasi data:** seluruh tabel domain dan tabel gambar dibuat lewat Alembic, model SQLAlchemy didaftarkan, spec dan PRD diselaraskan, serta `pytest` dan `alembic check` hijau. Belum ada kode upload dan belum ada endpoint domain.
- **Tahap 2 — API tipis dan seed:** endpoint stok, rekomendasi, favorit & resep unggulan, planner, catatan masak, dan preferensi; gambar diisi via seed/tautan; seed katalog dipanggil terpisah dari migrasi; perilaku diuji lewat seam HTTP.
- **Tahap 3 — upload gambar:** implementasi `StorageService` dengan Cloudinary, endpoint upload, validasi tipe dan ukuran, serta test tiruan — hanya saat ada kebutuhan nyata. Schema tidak berubah.
- **v1.1:** aplikasi Flutter penuh — kelola stok, rekomendasi, dan planner dengan antarmuka yang menampilkan hint normalisasi.
- **v2.0:** fitur sosial, pemindaian gambar, dan peringkat berbasis embedding/ML.

### Technical Risks

- **Tabel konversi belum lengkap.** Mitigasi: seed satuan yang umum dipakai dan menandai bahan pribadi yang tidak bisa dicocokkan.
- **Pengguna membiarkan bahan terlalu lama**: tanpa estimasi, aplikasi tidak bisa memperingatkan. Mitigasi: stok tetap terlihat lengkap dan rekomendasi selalu memprioritaskan bahan yang tersedia; fitur pengingat bisa ditambahkan lagi nanti dengan data yang lebih akurat.
- **Simulasi kumulatif salah** sehingga hari berikutnya memakai stok yang sudah terpakai. Mitigasi: 50 skenario uji pada Success Criteria nomor 4.
- **Kualitas data katalog resep** belum terkontrol karena referensi masih akan dicari tim. Mitigasi: kolom sumber referensi dan proses kurasi sebelum seed.
- **Tanpa target tanggal**, ruang lingkup bisa berkembang. Mitigasi: daftar Non-Goals dipakai sebagai pagar dan urutan fase dipertahankan.
