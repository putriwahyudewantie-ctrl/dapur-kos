# Dapur Kos — Prototype Flow

Status: spesifikasi build yang dibaca agent sebelum menyentuh FigCraft. Kalau `design.md` menjawab "seperti apa tampilannya", dokumen ini menjawab "layar apa, isi apa, klik ke mana, dibuat urutan apa".

Source of truth:
- visual → `design.md`
- fitur → `docs/prd/2026-12-19-dapur-kos-prd.md` dan `docs/specs/2026-12-19-fondasi-data-spec.md`
- referensi tampilan → `design/references/app.jpeg`
- hasil → `design/dapur-kos.figcraft`

Tidak ada landing page. Nama layar polos tanpa numbering: `Stok`, bukan `01 Stok`.

## 1. Cara pakai dokumen ini

Bagian 2–5 adalah konvensi. Bagian 6–7 adalah data contoh supaya semua layar memakai bahan, angka, dan tanggal yang sama. Bagian 8 adalah spesifikasi 42 layar satu per satu. Bagian 9–10 merangkum wiring. Bagian 11–13 operasional dan urutan build. Bagian 14 keputusan yang sudah diputuskan.

Untuk setiap layar, pola penulisannya:

- **Tujuan** — alasan layar ada.
- **Blok** — urutan region dari atas ke bawah, lengkap dengan perkiraan y dalam frame 390×844.
- **Konten** — teks/angka nyata yang ditampilkan (bukan placeholder `Lorem`).
- **Komponen** — komponen dari `design.md` yang dipakai.
- **Interaksi** — tabel `Elemen | Trigger | Aksi | Tujuan`.
- **Catatan** — user story, edge case, atau hal yang jangan diubah.

## 2. Tujuan & batasan

Prototype ini adalah seluruh UI aplikasi mobile sebelum coding. Hasilnya harus bisa diputar klik-demi-klik di prototype FigCraft, bukan sekadar kumpulan screenshot.

Termasuk: alur akun, kelola stok dengan normalisasi dan perkiraan kedaluwarsa, rekomendasi deterministik, planner dengan simulasi kumulatif, pencatatan "sudah dimasak", ringkasan kalori, semua state kosong/error/peringatan, dan sheet/dialog pendukung.

Tidak termasuk: landing page/web, backend, animasi Motion yang rumit, ilustrasi generatif, ikon filled besar, dan variasi warna selain yang ada di `design.md`.

Target final: **42 frame** — 30 layar + 10 overlay, masing-masing puluhan layer (1.748 node total). Jangan menyederhanakan menjadi delapan layar. Enam keputusan terbuka di §14 sudah diputuskan pada 2026-12-20 dan spesifikasinya diperbarui.

## 3. Konvensi frame & koordinat

Frame mobile: **390×844**. Pembagian vertikal yang dipakai konsisten di semua layar:

| Region | y | Tinggi | Keterangan |
|---|---|---|---|
| Status bar | 0–44 | 44 | Jam `15:16`, ikon sinyal/baterai. Boleh digambar sebagai dekorasi teks + ikon. |
| Header | 44–120 | 76 | Tombol back / judul kecil / aksi kanan |
| Konten | 120–740 | 620 | Tempat judul besar, search, kartu, daftar |
| Area tab | 740–830 | 90 | Ruang kosong sebelum tab bar; tombol utama mepet di y≈680–736 |
| Tab bar | 758–826 | 68 | Inset kiri/kanan 16, radius 32 |
| Home indicator | 826–844 | 18 | Garis tipis 120×4 di tengah |

Inset samping konten: **24px** → konten selebar 342px. Inset tab bar: **16px** → lebar 358px. Overlay menutupi seluruh frame (scrim + sheet/dialog).

Grid kanvas page `Prototype`: frame berjarak **120px** horizontal dan **160px** vertikal. Overlay dikumpulkan di kolom terpisah di kanan kanvas (x=3200), bertumpuk vertikal tiap 1004px, supaya tidak menutupi frame layar mana pun. Section dikelompokkan dengan Section layer per area.

## 4. Penamaan layer

- Nama frame = nama layar persis seperti di inventaris.
- Nama layer pakai peran, bukan nomor: `Judul utama`, `Search field`, `Baris stok — Tomat`, `Chip segera dipakai`, `Tab bar`, `Tombol simpan`.
- Overlay nama frame persis `Tambah bahan`, `Hapus bahan`, dst. Kata "(overlay)" hanya di dokumen ini, bukan di FigCraft.
- Komponen master di page `Design System` diberi awalan `DS /`, misalnya `DS / Tombol utama`.
- Variable warna memakai token `design.md`: `--color-accent`, `--color-ink`, dst., atau nama tanpa awalan `--` bila dibuat di FigCraft.
- Jangan memakai `Frame 12`, `Rectangle 3` — semua layer diberi nama.

## 5. Konvensi wiring FigCraft

- Satu interaksi per elemen klik. `proto.interaction.add` dipasang pada layer elemen (atau frame pembungkusnya), bukan pada seluruh layar.
- Navigasi maju: `action.type: "navigate"`, `transition.type: "push"`, `durationMs: 240`, easing `gentle`.
- Navigasi mundur (tombol back): `navigate` ke frame tujuan dengan transisi `moveOut`/`back` 240ms.
- Sheet/dialog: `action.type: "openOverlay"`, `position` sesuai preset layar, `background` berisi scrim, `close_on_outside: true`.
- Tutup overlay: `closeOverlay` pada tombol tutup/Batal, atau `close_on_outside` saat scrim diklik.
- Toggle (hati/bookmark/checkbox/eye): `setVariable` pada boolean variable, bukan navigate.
- Toast: overlay dengan `openOverlay`, lalu `afterDelay {ms: 2500}` yang menjalankan `closeOverlay`.
- Flow mulai (`proto.flow.add`) untuk tiga kumpulan: `Onboarding & akun`, `Core loop`, `Edge & error`.
- Satu layar boleh menjadi tujuan dari banyak layar; itu diperbolehkan. Hindari duplikasi frame.

## 6. Data contoh — bahan

Dipakai di semua layar supaya jumlah, satuan, dan tanggal konsisten. Tanggal acuan prototype: **22 Desember 2026**.

| Bahan | Jumlah di stok | Satuan dasar | shelf_life | Status di mock |
|---|---|---|---|---|
| Tomat | 3 buah | gram (300 g) | 7 hari | Segera · 2 hari |
| Bayam | 100 g | gram | 3 hari | Segera · 3 hari |
| Ayam | 200 g | gram | 2 hari | Segera · 1 hari |
| Telur | 6 butir | butir | 7 hari | Aman |
| Terigu | 500 g | gram | 90 hari | Aman |
| Bawang merah | 5 butir | butir | 14 hari | Aman |
| Wortel | 4 buah | buah | 14 hari | Aman |
| Minyak | 250 ml | ml | 365 hari | Aman |
| Garam | 200 g | gram | 365 hari | Aman |
| Susu | 200 ml | ml | 7 hari | Aman |
| Pisang | 4 buah | buah | 5 hari | Aman |
| Mentega | 100 g | gram | 30 hari | Aman |
| Tahu | 3 potong | potong | 3 hari | Segera · 2 hari |
| Cabai | 50 g | gram | 7 hari | Aman |
| Madu | 0 | gram | 365 hari | Tidak ada di stok |

Bahan pribadi contoh: `Saus sambal botolan` — label "Belum ada resep yang pakai ini".

## 7. Data contoh — resep & rencana

| Resep | Bahan | Stok | Waktu | Porsi | Kalori |
|---|---|---|---|---|---|
| Telur Dadar Sayur | Telur, bayam, wortel, bawang, garam | 5 dari 5 | 15 mnt | 2 | 240 kcal |
| Tumis Tahu Tomat | Tahu, tomat, cabai, bawang, garam | 5 dari 5 | 15 mnt | 2 | 220 kcal |
| Nasi Goreng Bawang | Nasi, telur, bawang, kecap, garam | 4 dari 5 | 20 mnt | 2 | 360 kcal |
| Pancake Pisang Madu | Terigu, pisang, telur, susu, mentega, madu | 4 dari 6 | 25 mnt | 3 | 310 kcal |

Boost kedaluwarsa: `Telur Dadar Sayur` naik ke urutan pertama karena memakai bayam yang segera dipakai.

Rencana contoh: `Rencana 5 hari`, 22–26 Des 2026, 5 hari, 1.640 kcal total. Hari 1 `Telur Dadar Sayur` + `Tumis Tahu Tomat` (460 kcal); Hari 2 `Nasi Goreng Bawang` (360 kcal); Hari 3 kekurangan telur 1 butir dan bayam 50 g → butuh restock; Hari 4 `Tumis Tahu Tomat` + 1 porsi `Nasi Goreng Bawang` (400 kcal); Hari 5 `Telur Dadar Sayur` + 1 porsi `Nasi Goreng Bawang` (420 kcal).

Setelah masak: Telur 6→4 butir, Bayam 100→50 g, Tahu 3→2 potong.

## 8. Spesifikasi per layar

### A. Akun & masuk

#### Splash

- **Tujuan:** menyiapkan sesi dan memberi pintu masuk ke Masuk.
- **Blok:** latar kreatif penuh; ilustrasi panci + daun 160px di tengah (y≈250); wordmark `Dapur Kos` serif 28px (y≈430); tagline `Masak dari yang kamu punya.` 15px (y≈470); tombol utama `Mulai` (y≈650); teks `Sudah punya akun? Masuk` (y≈700).
- **Konten:** `Dapur Kos`, `Masak dari yang kamu punya.`, `Bahan di dapur, rencana di depan mata.`, `Mulai`, `Sudah punya akun? Masuk`.
- **Komponen:** ilustrasi lingkaran `accent-soft`, display serif, lead, tombol utama, text link.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Mulai` | onClick | navigate push | Masuk |
| `Masuk` (teks) | onClick | navigate push | Masuk |

- **Catatan:** di aplikasi nyata splash berlangsung ±1,5 detik lalu auto-navigate. Di prototype pakai tombol agar tetap bisa diklik. User story 1.

#### Masuk

- **Tujuan:** pengguna masuk dengan email dan kata sandi.
- **Blok:** header back (y≈60); judul serif `Selamat datang kembali.` dengan `kembali` kuning (y≈140); lead `Stok dan rencana kamu ada di sini.` (y≈190); field email (y≈250); field kata sandi + toggle mata (y≈320); tombol utama `Masuk` (y≈430); divider `atau` (y≈496); tombol sekunder `Daftar` (y≈530); teks bantuan (y≈600). Tidak ada link `Lupa kata sandi?` (keputusan §14.1).
- **Konten:** email `nadia@kos.id`, kata sandi `••••••••`, `Masuk`, `Daftar`, `Belum punya akun? Daftar sekarang`.
- **Komponen:** tombol ikon bulat, display, lead, field form, tombol utama, tombol sekunder.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Splash |
| Toggle mata | onClick | setVariable `sandiTerlihat` | tetap di layar |
| `Masuk` | onClick | navigate push | Stok |
| `Masuk` (dengan email belum terdaftar) | onClick | navigate push | Masuk — email belum terdaftar |
| `Daftar` | onClick | navigate push | Daftar |

- **Catatan:** jangan menaruh error default; error punya layar khusus. User story 1.

#### Daftar

- **Tujuan:** membuat akun baru.
- **Blok:** header back; judul `Mulai dari dapurmu.` dengan `dapurmu` kuning; lead `Email dan kata sandi saja. Stok bisa diisi setelahnya.`; field email; field kata sandi; field konfirmasi kata sandi; checkbox `Setuju untuk menyimpan data stok saya`; tombol utama `Buat akun`; link `Sudah punya akun? Masuk`.
- **Konten:** `nadia@kos.id`, `Buat akun`, hint `Minimal 8 karakter`.
- **Komponen:** field form, checkbox, tombol utama, text link.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Masuk |
| `Buat akun` | onClick | navigate push | Dapur masih kosong |
| `Buat akun` (email dipakai) | onClick | navigate push | Daftar — email sudah dipakai |
| `Masuk` (teks) | onClick | navigate push | Masuk |

- **Catatan:** user story 1. Validasi kata sandi ditampilkan sebagai helper text, bukan dialog.

#### Masuk — email belum terdaftar

- **Tujuan:** memberi pesan jelas saat email belum terdaftar.
- **Blok:** sama seperti `Masuk`; field email ber-border `danger`; helper text merah di bawah field; banner `danger-soft`; tombol utama `Daftar sekarang`; tombol sekunder `Coba lagi`.
- **Konten:** helper `Email ini belum terdaftar.`, banner `Coba daftar dengan email ini, atau periksa lagi ejaannya.`, `Daftar sekarang`, `Coba lagi`.
- **Komponen:** field error state, banner peringatan, tombol utama, tombol sekunder.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Masuk |
| `Daftar sekarang` | onClick | navigate push | Daftar |
| `Coba lagi` | onClick | navigate back | Masuk |

- **Catatan:** user story 1. Fokus helper text harus menyebut solusi, bukan hanya "gagal".

#### Daftar — email sudah dipakai

- **Tujuan:** memberi jalan keluar saat email sudah terdaftar.
- **Blok:** sama seperti `Daftar`; field email error; helper text; banner; tombol utama `Masuk saja`; tombol sekunder `Ganti email`.
- **Konten:** helper `Email ini sudah terdaftar.`, banner `Masuk untuk melihat stok dan rencana kamu.`, `Masuk saja`, `Ganti email`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Daftar |
| `Masuk saja` | onClick | navigate push | Masuk |
| `Ganti email` | onClick | navigate back | Daftar |

- **Catatan:** user story 1.

#### Dapur masih kosong

- **Tujuan:** onboarding setelah akun dibuat; mengajak mengisi stok pertama.
- **Blok:** ilustrasi mangkuk kosong 140px (y≈200); judul `Dapur masih kosong.` dengan `kosong` kuning (y≈380); lead `Tambahkan beberapa bahan. Setelah itu kami carikan resep yang bisa langsung dimasak.` (y≈430); tombol utama `Tambah bahan pertama` (y≈620); teks `Nanti saja` (y≈680).
- **Komponen:** empty state, lead, tombol utama, text link.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Tambah bahan pertama` | onClick | openOverlay | Tambah bahan |
| `Nanti saja` | onClick | navigate push | Stok kosong |

- **Catatan:** user story 2. Jangan langsung menuju `Stok` yang penuh; state kosong punya layar sendiri.

### B. Dapur / Stok

#### Stok

- **Tujuan:** hub stok; melihat bahan, filter, dan menambah bahan.
- **Blok:** status bar; header wordmark `Dapur Kos` 18px + FAB chef kanan (y≈60); judul `Stok dapur.` dengan `dapur` kuning (y≈132); ringkasan `7 bahan tersimpan · 3 segera dipakai` (y≈178); search field (y≈214); chip row `Semua` (aktif), `Segera`, `Habis`, `Pribadi` (y≈274); kartu ringkasan "3 bahan perlu dipakai dulu" dengan progress dan arrow (y≈326); daftar baris stok mulai y≈420: Tomat, Bayam, Ayam, Telur, Terigu, Bawang merah; tombol `+` mengambang (y≈700); tab bar `Dapur` aktif.
- **Konten:** chip `Semua`, `Segera`, `Habis`, `Pribadi`. Baris: `Tomat · 3 buah · Segera · 2 hari`; `Bayam · 100 g · Segera · 3 hari`; `Ayam · 200 g · Segera · 1 hari`; `Telur · 6 butir · Aman`; `Terigu · 500 g · Aman`; `Bawang merah · 5 butir · Aman`. Kartu ringkasan `3 bahan mendekati perkiraan kedaluwarsa` + `Lihat`.
- **Komponen:** wordmark serif, FAB chef, display, lead, search field, chip kategori, kartu ringkasan, baris stok, FAB plus, tab bar.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| FAB chef | onClick | navigate push | Rekomendasi |
| Search field | onClick | navigate push | Stok — cari bahan |
| Chip `Segera` | onClick | navigate push | Stok — segera dipakai |
| Chip `Habis` / `Pribadi` | onClick | setVariable filter | tetap di layar, daftar berubah |
| Kartu ringkasan | onClick | navigate push | Stok — segera dipakai |
| Baris Tomat / Bayam / Ayam / Telur / Terigu / Bawang | onClick | navigate push | Detail bahan |
| FAB `+` | onClick | openOverlay | Tambah bahan |
| Tab `Resep` | onClick | navigate | Rekomendasi |
| Tab `Rencana` | onClick | navigate | Rencana |
| Tab `Profil` | onClick | navigate | Profil |

- **Catatan:** user story 2, 5. Chip aktif = kuning penuh; hanya satu chip aktif. Baris diurutkan dari yang paling mendesak.

#### Stok kosong

- **Tujuan:** state saat akun baru belum punya bahan.
- **Blok:** header wordmark; judul `Belum ada stok.` dengan `stok` kuning; ilustrasi mangkuk 120px; lead `Mulai dari satu bahan yang paling sering kamu pakai.`; tombol utama `Tambah bahan`; link `Lihat katalog resep`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Tambah bahan` | onClick | openOverlay | Tambah bahan |
| `Lihat katalog resep` | onClick | navigate push | Resep |
| Tab lain | onClick | navigate | hub terkait |

- **Catatan:** user story 2. Jangan menampilkan daftar kosong tanpa ajakan.

#### Stok — segera dipakai

- **Tujuan:** fokus pada bahan mendesak tanpa menghilangkannya dari daftar.
- **Blok:** header back + judul `Segera dipakai`; lead `Diurutkan dari perkiraan kedaluwarsa.`; chip `Segera` aktif, chip `Semua` pasif; banner `warn` `Perkiraan, bukan tanggal pasti. Cek label kemasan bila ada.`; daftar Ayam (1 hari), Tomat (2 hari), Tahu (2 hari), Bayam (3 hari); tombol `+`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| Chip `Semua` | onClick | navigate back | Stok |
| Baris bahan | onClick | navigate push | Detail bahan |
| `+` | onClick | openOverlay | Tambah bahan |

- **Catatan:** user story 5, 22. Faktor kedaluwarsa adalah bobot, bukan filter keras — di sini ini hanya tampilan terfokus.

#### Stok — cari bahan

- **Tujuan:** mencari bahan di stok dan katalog.
- **Blok:** search field aktif dengan teks `tom`; tombol `Batal`; chip `Di stok` aktif / `Katalog`; hasil `Tomat · 3 buah`; `Tomat merah · 3 buah` (alias dikenali sebagai satu bahan); kartu hint `Nama yang berbeda tetap dikenali sebagai satu bahan.`; tombol `+ Tambah baru`.
- **Konten:** query `tom`; hasil `Tomat · 3 buah · Segera 2 hari`; alias `tomat merah` → `Tomat`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` | onClick | navigate back | Stok |
| Chip `Katalog` | onClick | setVariable scope | tetap di layar |
| Baris hasil | onClick | navigate push | Detail bahan |
| `+ Tambah baru` | onClick | openOverlay | Tambah bahan |

- **Catatan:** user story 2, 16. Hilangkan hasil `Tahu` agar tidak membingungkan; contoh alias yang benar: `Tomat merah` dan `tomato`.

#### Detail bahan

- **Tujuan:** menjelaskan asal angka, normalisasi, dan perkiraan kedaluwarsa.
- **Blok:** header back + judul `Tomat`; foto thumbnail 96px (y≈140); kartu `Jumlah kamu` (y≈260) dua kolom: kiri `3 buah` label `Yang kamu input`, kanan `300 g` label `Satuan dasar`; hint card (y≈380) `Dinormalisasi memakai tabel konversi yang sama untuk stok, resep, dan planner.`; kartu tanggal (y≈460): `Tanggal beli 21 Des 2026 (kemarin)`, `Perkiraan habis 26 Des 2026 · perkiraan`, `Tanggal pasti dari label —`; badge `Perkiraan · 2 hari lagi` (warn); kartu `Dipakai 3 resep` (y≈600); tombol sekunder `Ubah` + `Hapus` (y≈680).
- **Konten:** `3 buah` → `300 g`, `21 Des 2026`, `26 Des 2026`, `Belum ada tanggal pasti`, `Dipakai 3 resep`, `Ubah`, `Hapus`.
- **Komponen:** back button, foto, kartu dua kolom, hint card, badge status, tombol sekunder, tanggal.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| `Ubah` | onClick | openOverlay | Ubah bahan |
| `Hapus` | onClick | openOverlay | Hapus bahan |
| `Dipakai 3 resep` | onClick | navigate push | Rekomendasi |

- **Catatan:** user story 3, 4, 5, 6. Untuk bahan pribadi, ganti `Dipakai 3 resep` dengan `Belum ada resep yang pakai ini` dan hapus tautan. Jangan pernah menulis "kedaluwarsa 26 Des" tanpa kata "perkiraan" bila `exact_expiry` kosong.

#### Tambah bahan (overlay)

- **Tujuan:** satu jalur input bahan katalog dengan normalisasi dan tanggal beli.
- **Blok:** scrim; sheet radius atas 28px, tinggi 86% layar; handle; header `Tambah bahan` + tombol tutup; search field `Cari di katalog`; daftar hasil katalog (Tomat, Telur, Bayam, Terigu, Bawang merah) dengan tanda cek di `Tomat`; kartu jumlah: angka `3` + segmented satuan `butir | gram | buah`; baris `Tanggal beli` dengan segmented `Hari ini | Kemarin | Pilih tanggal`; hint card normalisasi; baris perkiraan `Perkiraan habis 26 Des 2026`; footer tombol utama `Simpan ke stok`; link `Bahan tidak ada di katalog?`.
- **Konten:** `Cari di katalog`, `Tomat`, `3`, `butir`, `Kemarin`, `Perkiraan habis 26 Des 2026`, `Simpan ke stok`, `Bahan tidak ada di katalog?`.
- **Komponen:** bottom sheet, search field, baris katalog, stepper/angka, segmented control, hint card, tombol utama.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup / scrim | onClick | closeOverlay | balik ke induk |
| Baris katalog | onClick | setVariable `bahanTerpilih` | tetap di sheet |
| Satuan `gram` | onClick | setVariable `satuan` + perbarui hint | tetap di sheet |
| `Pilih tanggal` | onClick | openOverlay date picker (boleh digambar sebagai sub-sheet) | tetap di sheet |
| `Simpan ke stok` | onClick | openOverlay | Stok tersimpan |
| `Bahan tidak ada di katalog?` | onClick | swapOverlay | Tambah bahan pribadi |

- **Catatan:** user story 2, 3, 4. Validasi satuan tidak dikenal: helper `Satuan ini belum ada di tabel konversi.` Tampilkan angka asli dan hasil ternormalisasi berdampingan sebelum simpan.

#### Tambah bahan pribadi (overlay)

- **Tujuan:** menyimpan bahan di luar katalog tanpa menaikkan skor resep.
- **Blok:** scrim; sheet; header `Tambah bahan pribadi`; field `Nama bahan`; field jumlah + satuan; hint card `Bahan ini hanya terlihat oleh akun kamu.`; banner `danger-soft` `Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.`; footer `Simpan`.
- **Konten:** nama `Saus sambal botolan`, jumlah `1 botol`, hint sesuai di atas.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup / scrim | onClick | closeOverlay | balik ke induk |
| `Simpan` | onClick | openOverlay | Stok tersimpan |
| `Kembali ke katalog` | onClick | swapOverlay | Tambah bahan |

- **Catatan:** user story 6. Jangan menampilkan tombol "Lihat resep yang pakai ini" di detail bahan pribadi.

#### Ubah bahan (overlay)

- **Tujuan:** mengoreksi jumlah, satuan, atau tanggal beli.
- **Blok:** scrim; sheet; header `Ubah Tomat`; field jumlah `3`; segmented satuan `butir` aktif; baris tanggal beli `21 Des 2026`; tanggal pasti opsional `—`; hint `Perubahan tidak menghapus riwayat masak.`; footer `Simpan perubahan`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup / scrim | onClick | closeOverlay | Detail bahan |
| `Simpan perubahan` | onClick | openOverlay | Stok tersimpan |

- **Catatan:** user story 2. Nilai asli tetap ditampilkan berdampingan dengan hasil normalisasi.

#### Hapus bahan (overlay)

- **Tujuan:** konfirmasi penghapusan.
- **Blok:** scrim; dialog 320px radius 24; ikon peringatan; judul `Hapus Tomat dari stok?`; body `Bahan ini dipakai 3 resep. Rencana yang sudah dibuat tidak berubah.`; tombol sekunder `Batal`; tombol teks `Hapus` dengan teks `danger`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` / scrim | onClick | closeOverlay | Detail bahan |
| `Hapus` | onClick | navigate + closeOverlay | Stok, dengan toast "Bahan dihapus" |

- **Catatan:** user story 2. Body dialog harus menyebut dampak ke rencana, bukan hanya konfirmasi generik.

#### Stok tersimpan (overlay)

- **Tujuan:** konfirmasi singkat bahwa perubahan tersimpan.
- **Blok:** scrim transparan; pill gelap di atas tab bar, teks krem `Stok tersimpan · Tomat 3 buah`; ikon cek `sage`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| — | afterDelay 2500ms | closeOverlay | balik ke induk |

- **Catatan:** pakai komponen toast. Varian teks: `Bahan dihapus`, `Perubahan disimpan`, `Stok sudah dipotong`.

### C. Resep

#### Resep

- **Tujuan:** katalog resep kurasi sebagai inspirasi.
- **Blok:** header wordmark + FAB chef; judul `Resep untuk kamu.` dengan `kamu` kuning; lead `Dari bahan yang biasa kamu pakai.`; search field; kartu unggulan `Pancake Pisang Madu` foto 3:2 + judul + meta `25 mnt · Sedang` + bookmark; dot indicator 4; chip kategori `Sarapan` (aktif), `Makan siang`, `Makan malam`, `Dessert`; baris `Resep populer` + `Lihat semua ›`; daftar kartu baris `Telur Dadar Sayur`, `Tumis Tahu Tomat`, `Nasi Goreng Bawang`; tab bar `Resep` aktif.
- **Komponen:** kartu media unggulan, chip kategori, kartu baris daftar, heart, bookmark, dot indicator.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| FAB chef | onClick | navigate push | Rekomendasi |
| Search field | onClick | navigate push | Stok — cari bahan (scope resep: lihat catatan) |
| Kartu unggulan | onClick | navigate push | Detail resep |
| Bookmark | onClick | setVariable `disimpan` | tetap di layar |
| Chip kategori | onClick | setVariable kategori | tetap di layar |
| `Lihat semua` | onClick | navigate push | Rekomendasi |
| Baris resep | onClick | navigate push | Detail resep |
| Heart | onClick | setVariable `favorit` | tetap di layar |
| Tab `Dapur` | onClick | navigate | Stok |
| Tab `Rencana` | onClick | navigate | Rencana |
| Tab `Profil` | onClick | navigate | Profil |

- **Catatan:** user story 7, 18, 19. Search field menuju frame `Resep — cari` (keputusan §14.2).

#### Rekomendasi

- **Tujuan:** menyajikan resep yang diurutkan dari seberapa banyak stok kepakai.
- **Blok:** header back + judul `Masak dari yang kamu punya.` dengan `punya` kuning; lead `Diurutkan dari bahan yang paling kepakai.`; kartu skor `5 dari 5 bahan ada di stok` dengan progress; banner `sage` `Bayam segera dipakai — resep ini naik peringkat.`; daftar kartu resep: `Telur Dadar Sayur (5/5)`, `Tumis Tahu Tomat (5/5)`, `Nasi Goreng Bawang (4/5, kurang kecap)`, `Pancake Pisang Madu (4/6, kurang madu & susu)`; tombol `Lihat katalog` di bawah.
- **Komponen:** display, lead, kartu skor, progress, banner, kartu baris daftar dengan badge skor.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| Kartu `Telur Dadar Sayur` | onClick | navigate push | Detail resep |
| Kartu `Pancake Pisang Madu` | onClick | navigate push | Detail resep — kurang satu bahan |
| Baris `Nasi Goreng Bawang` | onClick | navigate push | Detail resep — kurang satu bahan |
| `Lihat katalog` | onClick | navigate push | Resep |

- **Catatan:** user story 8, 9, 22. Urutan harus deterministik dan alasan skor selalu terlihat. Kartu dengan bahan kurang tetap muncul.

#### Rekomendasi kosong

- **Tujuan:** menjelaskan mengapa tidak ada resep cocok dan memberi jalan keluar.
- **Blok:** header back; ilustrasi panci 120px; judul `Belum ada resep yang cocok.` dengan `cocok` kuning; lead `Tambah dua bahan lagi untuk membuka enam resep dari katalog.`; kartu saran `Bahan yang sering dipakai: telur, bawang, garam`; tombol utama `Tambah bahan`; tombol sekunder `Lihat katalog`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| `Tambah bahan` | onClick | openOverlay | Tambah bahan |
| `Lihat katalog` | onClick | navigate push | Resep |

- **Catatan:** user story 8, 36. Pesan harus menyebut jumlah konkret, bukan "stok tidak cukup" saja.

#### Detail resep

- **Tujuan:** memberi gambaran lengkap sebelum memasak atau menjadwalkan.
- **Blok:** header back + bookmark; foto 3:2; judul serif `Telur Dadar Sayur`; meta `15 mnt · Mudah · 2 porsi`; kartu kalori `240 kcal` serif 28; banner `sage` `5 dari 5 bahan ada di stok`; segmented `Ada di stok (5)` / `Perlu beli (0)`; daftar bahan dengan takaran (`Telur 2 butir`, `Bayam 50 g`, `Wortel 1 buah`, `Bawang merah 2 butir`, `Garam ½ sdt`); judul `Langkah` + daftar 1–4; kartu sumber `Sumber referensi: tim Dapur Kos`; tombol utama `Tambah ke rencana`; tombol sekunder `Lihat nilai gizi`.
- **Komponen:** foto, serif, badge, segmented, daftar bahan, daftar langkah, tombol utama.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rekomendasi |
| Bookmark | onClick | setVariable `disimpan` | tetap di layar |
| `Tambah ke rencana` | onClick | openOverlay | Tambah ke rencana |
| `Lihat nilai gizi` | onClick | navigate push | Ringkasan harian |

- **Catatan:** user story 7, 17, 18, 19. Sumber bisa kosong; kalau kosong tulis `Belum ada sumber referensi.` Jangan mengarang URL atau nama tokoh.

#### Detail resep — kurang satu bahan

- **Tujuan:** tetap menjual resep yang hampir bisa dibuat sambil jujur soal kekurangan.
- **Blok:** sama seperti `Detail resep`; banner `danger-soft` `Kurang 1 bahan: madu 2 sdm`; segmented `Ada di stok (4)` / `Perlu beli (1)`; baris madu dengan ikon keranjang; tombol utama `Lihat daftar belanja`; tombol sekunder `Tetap tambah ke rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rekomendasi |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |
| `Tetap tambah ke rencana` | onClick | openOverlay | Tambah ke rencana |

- **Catatan:** user story 9, 23, 24. Jangan menyembunyikan resep hanya karena kurang satu bahan.

#### Resep — cari

- **Tujuan:** mencari resep berdasarkan nama resep atau bahan (keputusan §14.2).
- **Blok:** header back + judul `Cari resep`; search field aktif berisi `pisang`; tombol `Batal`; chip `Semua` aktif / `Sarapan`; hasil `Pancake Pisang Madu · 25 mnt · 4 dari 6 bahan`, `Pisang Goreng · 15 mnt · 3 dari 4 bahan`; kartu hint `Cari berdasarkan nama resep atau bahan yang kamu punya.`
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back / `Batal` | onClick | navigate back | Resep |
| Baris hasil | onClick | navigate push | Detail resep / Detail resep — kurang satu bahan |
| Chip `Sarapan` | onClick | setVariable kategori | tetap di layar |

- **Catatan:** user story 7. Pintu cari resep tidak lagi memakai `Stok — cari bahan`.

#### Tambah ke rencana (overlay)

- **Tujuan:** memilih hari dan porsi sebelum menu masuk planner.
- **Blok:** scrim; sheet; header `Tambah ke rencana`; kartu resep mini `Telur Dadar Sayur · 2 porsi`; label `Hari`; segmented `Sen 22 | Sel 23 | Rab 24`; label `Porsi`; stepper `− 2 +`; kartu pratinjau `Stok setelah masak: Telur 4 butir · Bayam 50 g`; footer `Tambahkan`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup / scrim | onClick | closeOverlay | balik ke induk |
| Hari | onClick | setVariable `hari` | tetap di sheet |
| Stepper | onClick | setVariable `porsi` | perbarui pratinjau |
| `Tambahkan` | onClick | navigate + closeOverlay | Planner |

- **Catatan:** user story 10, 13. Pratinjau tidak menulis stok; ini hanya simulasi.

### D. Rencana / Planner

#### Rencana

- **Tujuan:** hub untuk rencana tersimpan.
- **Blok:** header judul `Rencana makanmu.` dengan `makanmu` kuning; lead `Atur sekali, jalani seminggu.`; segmented `Aktif (1)` / `Selesai (0)`; kartu rencana `Rencana 5 hari · 22–26 Des` dengan progress `3 dari 5 hari disusun`, `1.640 kcal`, badge `1 hari butuh restock`; tombol utama `Buat rencana baru`; link `Lihat daftar belanja`; tab bar `Rencana` aktif.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Kartu rencana | onClick | navigate push | Detail rencana |
| `Buat rencana baru` | onClick | navigate push | Buat rencana |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |
| Tab `Dapur` / `Resep` / `Profil` | onClick | navigate | hub terkait |

- **Catatan:** user story 13, 31. Rencana tersimpan per akun; ubah rencana tidak memotong stok.

#### Rencana kosong

- **Tujuan:** state sebelum ada rencana.
- **Blok:** ilustrasi kalender 120px; judul `Belum ada rencana.` dengan `rencana` kuning; lead `Pilih 3, 5, atau 7 hari. Kami cek stokmu hari demi hari.`; tombol utama `Buat rencana`; tombol sekunder `Lihat resep dulu`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Buat rencana` | onClick | navigate push | Buat rencana |
| `Lihat resep dulu` | onClick | navigate push | Rekomendasi |

- **Catatan:** user story 13.

#### Buat rencana

- **Tujuan:** memilih horizon dengan kesadaran bahwa planner itu simulasi.
- **Blok:** header back; judul `Berapa hari mau direncanakan?` dengan `direncanakan` kuning; segmented besar `3 hari | 5 hari | 7 hari` (5 aktif); kartu info `Planner hanya menyimulasi. Stok belum berubah.`; kartu saran `Dengan stok kamu saat ini, 5 hari paling realistis.`; tombol utama `Lanjut susun`; tombol sekunder `Lihat daftar belanja dulu`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rencana |
| Segmented horizon | onClick | setVariable `horizon` | perbarui saran |
| `Lanjut susun` | onClick | navigate push | Planner |
| `Lihat daftar belanja dulu` | onClick | navigate push | Daftar belanja |
| Horizon jauh melebihi stok | onClick+lanjut | navigate push | Rencana ditolak |

- **Catatan:** user story 10, 25, 29, 30. Saran realistis berasal dari simulasi, bukan angka acak.

#### Planner

- **Tujuan:** menyusun menu per hari tanpa mengubah stok.
- **Blok:** header back + judul `Rencana 5 hari`; tanggal `22–26 Des 2026`; tab hari horizontal `Sen 22 | Sel 23 | Rab 24 | Kam 25 | Jum 26` (Sen aktif); kartu hari: `Senin, 22 Desember` + `460 kcal`; menu `Telur Dadar Sayur · 2 porsi` (dengan stepper), `Tumis Tahu Tomat · 2 porsi`; tombol `+ Tambah menu`; ringkasan `Sisa stok setelah hari ini: Telur 2 butir, Bayam 0 g`; footer tombol utama `Pratinjau rencana`; tombol sekunder `Simpan draf`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Buat rencana |
| Tab hari | onClick | setVariable `hariAktif` | tetap di layar |
| Stepper porsi | onClick | setVariable `porsi` | perbarui ringkasan |
| `+ Tambah menu` | onClick | openOverlay | Pilih resep |
| `Pratinjau rencana` | onClick | navigate push | Pratinjau rencana |
| `Simpan draf` | onClick | navigate | Rencana + toast `Draf tersimpan` |

- **Catatan:** user story 10, 11, 13, 26, 31. Jangan pernah menulis ke stok dari layar ini.

#### Pilih resep (overlay)

- **Tujuan:** memilih resep untuk hari yang sedang disusun.
- **Blok:** scrim; sheet; header `Pilih resep · Senin 22 Des`; search field; daftar resep dengan skor `5/5`, `5/5`, `4/5`, `4/6`; badge `Bayam segera dipakai`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup / scrim | onClick | closeOverlay | Planner |
| Baris resep | onClick | closeOverlay | Planner, menu bertambah |

- **Catatan:** user story 10. Daftar memakai urutan yang sama dengan `Rekomendasi`.

#### Pratinjau rencana

- **Tujuan:** menunjukkan simulasi kumulatif hari-per-hari sebelum menyimpan.
- **Blok:** header back; judul `Simulasi 5 hari.` dengan `hari` kuning; lead `Stok dihitung ulang setiap hari dari sisa hari sebelumnya.`; timeline 5 baris: H1 `Telur 4 butir · 460 kcal`, H2 `Telur 2 butir · 360 kcal`, H3 `Kurang telur 1 butir · butuh restock` (danger), H4 `400 kcal`, H5 `420 kcal`; grafik batang kalori harian; kartu total `1.640 kcal`; banner `danger-soft` `1 hari tidak bisa dipenuhi stok.`; tombol utama `Lihat hari yang bermasalah`; tombol sekunder `Sesuaikan rencana`; tombol teks `Simpan rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Planner |
| `Lihat hari yang bermasalah` | onClick | navigate push | Pratinjau — butuh restock |
| `Sesuaikan rencana` | onClick | navigate back | Planner |
| `Simpan rencana` | onClick | navigate push | Detail rencana |

- **Catatan:** user story 11, 26, 34. Pratinjau tidak menulis data. Tampilkan sisa stok, bukan stok awal, di setiap hari.

#### Pratinjau — butuh restock

- **Tujuan:** merinci hari yang tidak tercukupi stok.
- **Blok:** header back; judul `Hari 3 butuh restock.` dengan `restock` terracotta; banner `Perkiraan konsumsi hari 3 melebihi sisa stok.`; tabel `Bahan | Kebutuhan | Sisa | Kurang`: Telur `2 butir | 1 butir | 1 butir`, Bayam `50 g | 0 g | 50 g`; kartu `Menu terdampak: Telur Dadar Sayur · 2 porsi`; tombol utama `Buat daftar belanja`; tombol sekunder `Kembali ke planner`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Pratinjau rencana |
| `Buat daftar belanja` | onClick | navigate push | Daftar belanja |
| `Kembali ke planner` | onClick | navigate back | Planner |

- **Catatan:** user story 11, 27, 28. Kata "butuh restock" harus persis seperti ini, bukan "gagal".

#### Rencana ditolak

- **Tujuan:** menolak rencana mustahil lebih awal dan menawarkan alternatif.
- **Blok:** latar `danger-soft` penuh bagian atas; ilustrasi kalender dengan tanda seru; judul `Rencana 30 hari terlalu jauh.` dengan `terlalu jauh` terracotta; lead `Stok kamu hanya cukup untuk sekitar 3 hari menu ini.`; dua kartu saran: `Persingkat jadi 3 hari` (panah), `Lihat daftar belanja`; tombol sekunder `Ubah horizon`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Persingkat jadi 3 hari` | onClick | navigate push | Planner (horizon 3) |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |
| `Ubah horizon` | onClick | navigate back | Buat rencana |

- **Catatan:** user story 12, 29, 30. Ini satu dari dua momen warna penuh; sisanya kreatif tetap krem.

#### Daftar belanja

- **Tujuan:** mengumpulkan bahan kurang jadi daftar yang bisa dicentang.
- **Blok:** header back; judul `Daftar belanja.` dengan `belanja` kuning; lead `3 bahan untuk menutup rencana 5 hari.`; daftar checkbox: `Telur 1 butir`, `Bayam 50 g`, `Madu 2 sdm`; progress `0 dari 3 dibeli`; kartu info `Madu tidak ada resep lain yang memakainya minggu ini.`; tombol utama `Sudah belanja, tambah stok`; tombol sekunder `Kembali ke rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | induk (Pratinjau — butuh restock / Rencana) |
| Checkbox | onClick | setVariable `sudahDibeli` | tetap di layar |
| `Sudah belanja, tambah stok` | onClick | openOverlay | Tambah bahan |
| `Kembali ke rencana` | onClick | navigate back | Rencana |

- **Catatan:** user story 9, 28. Setelah menambah stok, stok bertambah — bukan planner yang berubah.

#### Detail rencana

- **Tujuan:** melihat dan mengubah rencana tersimpan tanpa memotong stok.
- **Blok:** header back + aksi `Ubah`; judul `Rencana 5 hari`; tanggal `22–26 Des 2026`; kartu ringkasan `1.640 kcal · 3 dari 5 hari tersusun`; timeline hari dengan menu; badge `Hari 3 butuh restock`; baris `Telur Dadar Sayur · 2 porsi` dengan tombol `Tandai sudah dimasak`; tombol sekunder `Lihat ringkasan mingguan`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rencana |
| `Ubah` | onClick | navigate push | Planner |
| `Tandai sudah dimasak` | onClick | openOverlay | Sudah dimasak |
| Menu sudah ditandai | onClick | openOverlay | Sudah ditandai |
| `Lihat ringkasan mingguan` | onClick | navigate push | Ringkasan mingguan |
| Badge restock | onClick | navigate push | Pratinjau — butuh restock |

- **Catatan:** user story 13, 31, 32. Tombol "Ubah" mengubah rencana, bukan stok.

#### Sudah dimasak (overlay)

- **Tujuan:** konfirmasi pencatatan yang akan memotong stok.
- **Blok:** scrim; dialog; judul `Tandai sudah dimasak?`; body `Telur Dadar Sayur · 2 porsi`; kartu rincian pemotongan `Telur 2 butir · Bayam 50 g · Wortel 1 buah`; hint `Stok dipotong sekali untuk pencatatan ini.`; tombol sekunder `Batal`; tombol utama `Tandai & potong stok`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` / scrim | onClick | closeOverlay | Detail rencana |
| `Tandai & potong stok` | onClick | navigate + closeOverlay | Stok setelah masak |

- **Catatan:** user story 14, 32, 33. Rincian pemotongan harus sesuai porsi, bukan resep utuh.

#### Stok setelah masak

- **Tujuan:** menunjukkan hasil pemotongan stok.
- **Blok:** header back; judul `Stok setelah masak.` dengan `setelah` kuning; tabel sebelum→sesudah: `Telur 6 → 4 butir`, `Bayam 100 → 50 g`, `Tahu 3 → 2 potong`; banner `sage` `Dipotong sekali. Menandai lagi tidak memotong dua kali.`; tombol utama `Lihat stok`; tombol sekunder `Lihat ringkasan harian`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Detail rencana |
| `Lihat stok` | onClick | navigate push | Stok |
| `Lihat ringkasan harian` | onClick | navigate push | Ringkasan harian |

- **Catatan:** user story 14, 33, 35. Stok berubah hanya lewat jalur ini.

#### Sudah ditandai

- **Tujuan:** menolak pencatatan kedua tanpa mengubah stok.
- **Blok:** scrim; dialog; ikon cek; judul `Menu ini sudah ditandai.`; body `Stok tidak dipotong dua kali. Pencatatan tersimpan di riwayat masak.`; tombol sekunder `Lihat riwayat`; tombol utama `Mengerti`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Mengerti` / scrim | onClick | closeOverlay | Detail rencana |
| `Lihat riwayat` | onClick | navigate push | Profil |

- **Catatan:** user story 14, 33. Ini state proteksi, bukan error.

### E. Gizi & Profil

#### Ringkasan harian

- **Tujuan:** melihat kalori hari ini setelah masak.
- **Blok:** header back; judul `Hari ini.` dengan `ini` kuning; tanggal `Senin, 22 Desember`; cincin kalori `460 / 2.000 kcal`; daftar menu `Telur Dadar Sayur 240 kcal`, `Tumis Tahu Tomat 220 kcal`; kartu `Sisa target 1.540 kcal`; tombol utama `Lihat mingguan`; tombol sekunder `Kembali ke stok`.
- **Catatan angka:** kalori per menu adalah total untuk porsi yang dimasak. Hari 1 memasak dua menu → 240 + 220 = 460 kcal. `Nasi Goreng Bawang` 360 kcal untuk 2 porsi, jadi 180 kcal per porsi.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok setelah masak |
| `Lihat mingguan` | onClick | navigate push | Ringkasan mingguan |
| `Kembali ke stok` | onClick | navigate push | Stok |

- **Catatan:** user story 15, 34. Kalori per porsi berasal dari takaran bahan, bukan angka bebas.

#### Ringkasan mingguan

- **Tujuan:** melihat total kalori rencana dan hari yang bermasalah.
- **Blok:** header back; judul `Rencana minggu ini.` dengan `minggu` kuning; kartu total `1.640 kcal · rata-rata 328 kcal/hari`; grafik batang Sen 460 · Sel 360 · Rab 0 (butuh restock) · Kam 400 · Jum 420; banner `danger-soft` `Rabu belum bisa dipenuhi stok.`; tombol utama `Lihat rencana`; tombol sekunder `Lihat daftar belanja`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Ringkasan harian |
| `Lihat rencana` | onClick | navigate push | Detail rencana |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |

- **Catatan:** user story 15, 34. Hari dengan `butuh restock` tetap dihitung 0 kcal, bukan dihilangkan.

#### Profil

- **Tujuan:** akun, preferensi, dan pintu ke penjelasan data.
- **Blok:** header judul `Profil`; kartu avatar + nama `Nadia` + email `nadia@kos.id`; baris `Stok & satuan`, `Tentang normalisasi & perkiraan`, `Riwayat masak`, `Akun & keamanan`; baris `Keluar` dengan teks danger; tab bar `Profil` aktif.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Tentang normalisasi & perkiraan` | onClick | navigate push | Tentang normalisasi & perkiraan |
| `Riwayat masak` | onClick | navigate push | Riwayat masak |
| `Stok & satuan` / `Akun & keamanan` | — | dinonaktifkan | tanpa wiring, lihat §14.4 |
| `Keluar` | onClick | openOverlay | Keluar |
| Tab lain | onClick | navigate | hub terkait |

- **Catatan:** user story 17. `Riwayat masak` memakai frame khusus; dua baris lain sengaja dinonaktifkan pada prototype ini.

#### Tentang normalisasi & perkiraan

- **Tujuan:** penjelasan permanen untuk dua konsep yang paling sering disalahpahami.
- **Blok:** header back; judul `Angka yang jujur.` dengan `jujur` kuning; section `Normalisasi` dengan contoh `3 buah tomat = 300 g`, teks `Tabel konversi yang sama dipakai stok, resep, dan planner. Nilai asli tetap ditampilkan.`; section `Perkiraan kedaluwarsa` dengan `tanggal beli + shelf_life_days`, teks `Ini perkiraan. Tanggal pasti dari label kemasan bisa meng-overwrite.`; section `Bahan pribadi` dengan teks `Tidak menaikkan skor resep mana pun.`; tombol `Mengerti`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back / `Mengerti` | onClick | navigate back | Profil |

- **Catatan:** user story 3, 12. Teks ini harus sama persis dengan hint di `Detail bahan` dan `Tambah bahan`.

#### Riwayat masak

- **Tujuan:** daftar permanen pencatatan menu yang sudah dimasak (keputusan §14.3).
- **Blok:** header back; judul `Riwayat` / `masak.` kuning; lead `Stok dipotong sekali untuk setiap pencatatan.`; tiga baris `22 Des 2026 · Telur Dadar Sayur · Telur 2 butir, Bayam 50 g`, `22 Des 2026 · Tumis Tahu Tomat · Tahu 1 potong, Tomat 2 buah`, `21 Des 2026 · Nasi Goreng Bawang · Telur 1 butir, Nasi 100 g`; kartu `Menandai lagi tidak memotong stok dua kali.`; tombol sekunder `Kembali ke profil`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Profil |
| `Kembali ke profil` | onClick | navigate | Profil |

- **Catatan:** user story 14, 32, 33. `Sudah ditandai → Lihat riwayat` kini menuju frame ini, bukan `Profil`.

#### Keluar (overlay)

- **Tujuan:** konfirmasi logout.
- **Blok:** scrim; dialog; judul `Keluar dari akun?`; body `Stok dan rencana tetap tersimpan. Kamu bisa masuk lagi kapan saja.`; tombol sekunder `Batal`; tombol teks `Keluar`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` / scrim | onClick | closeOverlay | Profil |
| `Keluar` | onClick | navigate | Splash |

- **Catatan:** user story 17. Token di perangkat dihapus; data server tidak.

## 9. Rangkuman wiring per flow

### Onboarding & akun

```
Splash → Masuk
Masuk ⇄ Daftar
Masuk → Masuk — email belum terdaftar → Daftar
Daftar → Daftar — email sudah dipakai → Masuk
Masuk / Daftar → Dapur masih kosong → [Tambah bahan] → Stok
Dapur masih kosong → Stok kosong
```

### Core loop

```
Stok → Stok — cari bahan → Detail bahan
Stok → Stok — segera dipakai → Detail bahan
Stok → [Tambah bahan] → Stok tersimpan → Stok
Stok → Rekomendasi → Detail resep → [Tambah ke rencana] → Planner
Planner → [Pilih resep] → Planner
Planner → Pratinjau rencana → Pratinjau — butuh restock → Daftar belanja
Planner → Rencana → Detail rencana → [Sudah dimasak] → Stok setelah masak
Stok setelah masak → Ringkasan harian → Ringkasan mingguan
Detail resep → [Lihat nilai gizi] → Ringkasan harian
```

### Edge & error

```
Stok kosong → [Tambah bahan]
Rekomendasi kosong → [Tambah bahan] / Resep
Detail resep — kurang satu bahan → Daftar belanja
Buat rencana (horizon ekstrem) → Rencana ditolak → Planner / Daftar belanja
Detail bahan → [Hapus bahan] → Stok
Detail rencana → Sudah ditandai → Profil
Profil → [Keluar] → Splash
```

### Tab bar (global)

| Tab | Tujuan |
|---|---|
| Dapur | Stok |
| Resep | Rekomendasi |
| Rencana | Rencana |
| Profil | Profil |

## 10. Overlay & state

| Overlay | Dibuka dari | Ditutup oleh | Stack |
|---|---|---|---|
| Tambah bahan | Stok, Stok kosong, segera dipakai, cari, Dapur masih kosong, Daftar belanja | scrim / tutup / swap ke pribadi | sheet |
| Tambah bahan pribadi | Tambah bahan | scrim / tutup / swap balik | sheet |
| Ubah bahan | Detail bahan | scrim / tutup / simpan | sheet |
| Hapus bahan | Detail bahan | Batal / Hapus | dialog |
| Stok tersimpan | aksi simpan stok | afterDelay 2500ms | toast |
| Tambah ke rencana | Detail resep, Detail resep — kurang satu bahan | scrim / tutup / Tambahkan | sheet |
| Pilih resep | Planner | scrim / pilih resep | sheet |
| Sudah dimasak | Detail rencana | Batal / Tandai & potong | dialog |
| Sudah ditandai | Detail rencana (menu sudah dicatat) | Mengerti / Lihat riwayat | dialog |
| Keluar | Profil | Batal / Keluar | dialog |

State yang harus dibedakan secara visual: `default`, `hover`, `pressed`, `focus-visible`, `active` (chip/tab), `disabled`, `error` (field), `empty`, `warning`, `success`.

## 11. Operasional FigCraft

- App & CLI: `C:\Program Files\ArtCraft\FigCraft\figcraft-cli.exe`, versi `0.21.0` (sesuai skill `figcraft`).
- MCP sudah aktif (27 tool `figcraft`) lewat `C:\Program Files\ArtCraft\FigCraft\figcraft-cli.exe`, versi `0.21.0`. `opencode.json` sudah diperbaiki: path exe benar, automation root read/write = `C:\Study\fullstack\dapur-kos\design`. Tool yang dipakai: `list_commands`, `run_command`, `batch`, `inspect_document`, `get_node`, `screenshot`, `design.audit`, `file.exportPrototypeHtml`.
- Backend MCP headless (tanpa window). Jalur CLI tetap tersedia untuk verifikasi:

```
figcraft-cli run build.json --out design/dapur-kos.figcraft
figcraft-cli info design/dapur-kos.figcraft --json
figcraft-cli render design/dapur-kos.figcraft -o preview/ --scale 1
```

- Command yang benar-benar dipakai (diverifikasi lewat `list_commands`): `page.rename`, `page.add`, `page.setBackground`, `page.select`, `variable.createCollection`, `variable.create`, `variable.set`, `node.create`, `node.set`, `edit.delete`, `object.moveToPage`, `proto.interaction.add`, `proto.flow.add`, `design.audit`, `file.exportPrototypeHtml`, `file.save`. Catatan: `node.create` tidak menerima `fill` langsung — pakai `props: {fill: ...}`; referensi antar langkah `batch` memakai `{"$ref":"nama","field":"children/0/id"}`.
- `node.create` menerima `children` sehingga satu layar bisa dibuat dalam satu langkah bertingkat; pakai ini agar tiap batch tetap satu undo step.
- Skrip build tidak disimpan ke repo; artefak yang masuk repo hanya `.figcraft`-nya.
- Verifikasi tiap batch: render PNG → cek proporsi, inset 24px, satu aksi kuning, tidak ada nomor di nama frame. Verifikasi akhir sudah dijalankan: `design.audit` tidak `truncated`; `file.exportPrototypeHtml` menghasilkan 42 frame dan hanya satu warning ("text, fills and other properties bound to variables ... screens show their exported values") — tidak ada warning overlay.

### Hasil audit terakhir

`design.audit {scope:'document', preset:'recommended', limit:100000}` → 1.746 node, `truncated: false`, 51 temuan high, 27 medium, 2.050 low. Seluruh high adalah `color.contrast` pada pasangan warna yang **sengaja** dipertahankan dari `app.jpeg`: sorotan kuning `#F2C96B` di atas krem (21), chip peringatan `#E9B84E` di atas `#FBE7B6` (7), dan aksen sage `#7E8B6F` (23). `muted` dan `danger` sudah digelapkan masing-masing ke `#6F6556` dan `#A8442F`. Low mayoritas berasal dari `token.hardcoded-color` (warna literal memang disengaja untuk keandalan HTML export) dan `radius.off-scale` (pill 9999 sesuai `design.md`).

Setelah revisi visual: 375 node diberi bayangan ganda neumorphism (350 di `Prototype`, 25 di `Design System`), surface disamakan dengan kanvas `#FAF1E8`, field/search memakai shadow inset, 41 ikon geometris dan 51 glyph teks (`← › × ✓ − + !`) diganti line icon vector, chip row dirapikan agar tidak meluber, dan 23 judul display dibesarkan ke 36px. Satu foto pancake dari `app.jpeg` di-embed (images: 1). Wiring tetap 161 interaksi dan 3 flow. Aset sementara dihapus setelah image masuk ke `.figcraft`.
- Jangan menulis ulang `.figcraft` dengan tangan. Semua perubahan lewat command.

## 12. Urutan build & definition of done

| # | Batch | Selesai jika |
|---|---|---|
| 1 | `Design System` | Variable warna lengkap, master komponen + state, contoh tipografi, frame tidak lebih dari 4 |
| 2 | Akun & masuk | 6 frame + wiring internal benar |
| 3 | Dapur / Stok | 10 frame + overlay berfungsi, angka normalisasi tampil |
| 4 | Resep | 7 frame + skor dan alasan terlihat |
| 5 | Rencana / Planner | 13 frame + simulasi kumulatif terbaca |
| 6 | Gizi & Profil | 6 frame + tab bar lengkap |
| 7 | Wiring & flow | 161 interaksi + 3 flow (`Onboarding & akun`, `Core loop`, `Edge & error`) |
| 8 | Verifikasi | render semua frame, audit terdokumentasi, HTML prototype 42 frame bisa diklik |
| 9 | `Catatan` | keputusan akhir + pemetaan user story tertulis |

Setiap batch dirender dulu sebelum batch berikutnya. Kalau proporsi atau warna melenceng, perbaiki sebelum lanjut.

## 13. Definition of done prototype

- 42 frame hadir, nama tanpa numbering.
- Semua frame 390×844 dengan inset 24px dan tab bar di hub.
- Empat page hadir: `Prototype` (42 frame), `Cover`, `Design System` (4 frame), `Catatan`.
- Satu aksi kuning per layar; terracotta hanya untuk peringatan.
- Nilai asli + normalisasi muncul berdampingan di `Detail bahan`, `Tambah bahan`, `Ubah bahan`.
- Semua angka kedaluwarsa menyebut "perkiraan" kecuali ada tanggal pasti.
- Simulasi planner menunjukkan sisa stok per hari, bukan stok awal.
- Rencana ditolak memberi dua alternatif konkret.
- Tombol "sudah dimasak" tidak bisa memotong stok dua kali.
- Prototype HTML bisa diklik dari Splash sampai Ringkasan mingguan.

## 14. Keputusan (sudah diputuskan 2026-12-20)

User menyetujui default yang diusulkan. Build mengikuti keputusan ini:

1. **Lupa kata sandi** — tombol disembunyikan dari `Masuk`. Tidak ada frame `Lupa kata sandi`.
2. **Cari resep** — frame `Resep — cari` ditambahkan; `Resep → Search field` menuju ke sana, bukan ke `Stok — cari bahan`.
3. **Riwayat masak** — frame `Riwayat masak` ditambahkan berisi tiga catatan; `Sudah ditandai → Lihat riwayat` menuju ke sana.
4. **Stok & satuan / Akun & keamanan** — dua baris di `Profil` dinonaktifkan, tanpa wiring dan tanpa aksi.
5. **Date picker** — cukup segmented `Hari ini | Kemarin | Pilih tanggal` di sheet; tidak ada sub-sheet tersendiri.
6. **Foto** — sebagian besar media tetap placeholder kreatif (blok hangat + ikon bahan). Satu foto pancake di-crop dari `app.jpeg` dan di-embed untuk kartu unggulan `Resep`, `Detail resep — kurang satu bahan`, dan contoh kartu di `Design System`. Aset sementara sudah dihapus.

## 15. Changelog

- 2026-12-20: dokumen dibuat versi ringkas.
- 2026-12-20: ditulis ulang menjadi spesifikasi per layar — blok, konten nyata, komponen, wiring elemen-per-elemen, data contoh bersama, dan operasional FigCraft.
- 2026-12-20: `opencode.json` diperbaiki (path exe & automation root); MCP FigCraft aktif dan terverifikasi dengan `agent_folders` + `list_commands`. Bagian operasional disesuaikan.
- 2026-12-20: build FigCraft selesai. Inventaris final 42 frame (30 layar + 10 overlay). Enam keputusan terbuka diputuskan; `Resep — cari` dan `Riwayat masak` ditambahkan. 161 interaksi, 3 flow, 4 page. `muted` → `#6F6556` dan `danger` → `#A8442F` demi kontras. Bagian operasional, DoD, dan changelog disesuaikan.
- 2026-12-20: revisi visual mengikuti koreksi `design.md` — neumorphism diterapkan ke 350 node (bayangan ganda + inset), ikon geometris diganti line icon vector, judul display 36px, dan foto pancake dari `app.jpeg` di-embed. Wiring tetap utuh.
- 2026-12-20: library ikon (54 komponen `Icon/*`) ditambahkan user di page `Page 5`. 89 ikon prototype diganti instance library, item tab pasif diberi opacity 0.55, dan wiring FAB plus dipulihkan setelah penggantian. Overlay dipindah ke kolom terpisah (x=3200) agar tidak menumpuk frame layar.
