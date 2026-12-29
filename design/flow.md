# Dapur Kos — Prototype Flow

Status: spesifikasi build yang dibaca agent sebelum menyentuh FigCraft. Kalau `design.md` menjawab "seperti apa tampilannya", dokumen ini menjawab "layar apa, isi apa, klik ke mana, dibuat urutan apa".

Source of truth:
- visual → `design.md`
- fitur → `docs/prd/2026-12-19-dapur-kos-prd.md` dan `docs/specs/2026-12-19-fondasi-data-spec.md`
- referensi tampilan → `design/references/app.jpeg`
- hasil → `design/dapur-kos.figcraft`

Tidak ada landing page pemasaran. `Beranda` adalah layar pertama setelah login (sambutan + rekomendasi + ringkasan stok); `Stok` adalah halaman `Dapur` untuk daftar lengkap stok. Nama layar polos tanpa numbering: `Stok`, bukan `01 Stok`.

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

Termasuk: alur akun, kelola stok dengan normalisasi satuan, rekomendasi deterministik, planner dengan simulasi kumulatif, pencatatan "sudah dimasak", semua state kosong/error/peringatan, dan drawer/dialog pendukung.

Tidak termasuk: landing page/web, backend, animasi Motion yang rumit, ilustrasi generatif, ikon filled besar, dan variasi warna selain yang ada di `design.md`.

Target akhir: **47 frame** — 34 layar + 13 overlay (termasuk `Beranda` yang dipisah dari `Stok`; dua overlay lama `Tambah bahan`/`Tambah bahan pribadi` menjadi drawer, dan `Stok — segera dipakai` + `Pengingat kedaluwarsa` dihapus). Jangan menyederhanakan menjadi delapan layar. Semua keputusan di §14 sudah diputuskan; enam fitur tambahan disetujui pada 2026-12-21.

## 3. Konvensi frame & koordinat

Frame mobile: **390×844**. Pembagian vertikal yang dipakai konsisten di semua layar:

| Region | y | Tinggi | Keterangan |
|---|---|---|---|
| Header | 0–76 | 76 | Tombol back / judul kecil / aksi kanan |
| Konten | 76–758 | 682 | Tempat judul besar, search, kartu, daftar |
| Tab bar | 758–826 | 68 | Inset kiri/kanan 16, radius 32 |

**Status bar (jam, sinyal, baterai) dan home indicator (garis bawah) tidak digambar di frame mana pun** — keduanya disediakan perangkat saat aplikasi di-run, jadi menggambarnya akan dobel. Layer tersebut sudah dihapus dari semua frame.

Inset samping konten: **24px** → konten selebar 342px. Inset tab bar: **16px** → lebar 358px. Overlay menutupi seluruh frame (scrim + sheet/dialog). Tidak ada chip kategori/filter maupun chip status stok; tidak ada ikon filter di search field.

Grid kanvas page `Prototype`: frame berjarak **120px** horizontal dan **160px** vertikal. Overlay dikumpulkan di kolom terpisah di kanan kanvas (x=3200), bertumpuk vertikal tiap 1004px, supaya tidak menutupi frame layar mana pun. Section dikelompokkan dengan Section layer per area.

## 4. Penamaan layer

- Nama frame = nama layar persis seperti di inventaris.
- Nama layer pakai peran, bukan nomor: `Judul utama`, `Search field`, `Baris stok — Tomat`, `Tab bar`, `Tombol favorit`.
- Overlay nama frame persis `Tambah bahan`, `Hapus bahan`, dst. Kata "(overlay)" hanya di dokumen ini, bukan di FigCraft.
- Komponen master di page `Design System` diberi awalan `DS /`, misalnya `DS / Tombol utama`.
- Variable warna memakai token `design.md`: `--color-accent`, `--color-ink`, dst., atau nama tanpa awalan `--` bila dibuat di FigCraft.
- Jangan memakai `Frame 12`, `Rectangle 3` — semua layer diberi nama.

## 5. Konvensi wiring FigCraft

- Satu interaksi per elemen klik. `proto.interaction.add` dipasang pada layer elemen (atau frame pembungkusnya), bukan pada seluruh layar.
- Navigasi maju: `action.type: "navigate"`, `transition.type: "push"`, `durationMs: 240`, easing `gentle`.
- Navigasi mundur (tombol back): `navigate` ke frame tujuan dengan transisi `moveOut`/`back` 240ms.
- Sheet/dialog: **pop-up in-page** di atas halaman yang sama (bukan `pushNamed`/route baru di Flutter). Frame sumber visual tetap disimpan di kolom kanan; interaksi prototype memakai `openOverlay`, ditutup dengan tombol atau klik di luar. Toast sukses global auto-dismiss 2,5 detik.
- Tutup overlay: `navigate`/`back` pada tombol tutup atau Batal.
- Toggle (hati/checkbox/eye): `setVariable` pada boolean variable, bukan navigate.
- Toast: overlay dengan latar terang, lalu `afterDelay {ms: 2500}` yang menutupnya.
- Flow mulai (`proto.flow.add`) untuk tiga kumpulan: `Onboarding & akun`, `Core loop`, `Edge & error`.
- Satu layar boleh menjadi tujuan dari banyak layar; itu diperbolehkan. Hindari duplikasi frame.

## 6. Data contoh — bahan

Dipakai di semua layar supaya jumlah, satuan, dan tanggal konsisten. Tanggal acuan prototype: **22 Desember 2026**.

| Bahan | Jumlah di stok | Satuan dasar |
|---|---|---|
| Tomat | 3 buah | gram (300 g) |
| Kangkung | 1 iket (≈100 g) | gram (perkiraan) |
| Ayam | 2 potong (≈200 g) | gram (perkiraan) |
| Telur | 6 butir | butir |
| Terigu | 500 g | gram |
| Bawang putih | 5 siung | siung |
| Wortel | 4 buah | buah |
| Minyak | 250 ml | ml |
| Susu | 200 ml | ml |
| Pisang | 4 buah | buah |
| Mentega | 100 g | gram |
| Tahu | 3 potong | potong |
| Cabai | 50 g | gram |
| Madu | 0 g | gram |

Bahan pribadi contoh: `Saus sambal botolan` — label "Belum ada resep yang pakai ini".

Data contoh bersifat sementara; yang dipakai tetap fiturnya. Bahan inti: kangkung, cabe, bawang putih, tomat, telur, tahu, dll. Bahan dasar seperti garam tidak dipakai. Normalisasi nama berlaku untuk alias: `baput` → `Bawang putih`, `bamer` → `Bawang merah`, `cabai`/`cabe` → `Cabe`, `tomat merah`/`tomato` → `Tomat`, dan sejenisnya.

## 7. Data contoh — resep & rencana

| Resep | Bahan | Stok | Porsi |
|---|---|---|---|---|---|
| Telur Dadar Sayur | Telur, kangkung, wortel, bawang putih, cabe | 5 dari 5 | 2 |
| Tumis Tahu Tomat | Tahu, tomat, cabe, bawang putih, kangkung | 5 dari 5 | 2 |
| Nasi Goreng Bawang | Nasi, telur, bawang putih, cabe, kecap | 4 dari 5 | 2 |
| Pancake Pisang Madu | Terigu, pisang, telur, susu, mentega, madu | 4 dari 6 | 3 |

Tiap resep punya foto sendiri (sementara) yang tampil di `Detail resep` bersama langkah memasak.

Rencana contoh: `Rencana 5 hari`, 22–26 Des 2026, 3 dari 5 hari tersusun. Hari 1 `Telur Dadar Sayur` + `Tumis Tahu Tomat`; Hari 2 `Nasi Goreng Bawang`; Hari 3 kekurangan telur 1 butir dan kangkung ½ iket → butuh restock; Hari 4 `Tumis Tahu Tomat`; Hari 5 `Telur Dadar Sayur`.

Setelah masak: Telur 6→4 butir, Kangkung 1→½ iket, Tahu 3→2 potong.

## 8. Spesifikasi per layar

### A. Akun & masuk

#### Splash

- **Tujuan:** memberi tiga pintu masuk tanpa memaksa login di awal (keputusan 29 Des 2026).
- **Blok:** wallpaper foto nasi goreng penuh 390×844; scrim linear krem `#FAF1E8` transparan mulai y≈300 dan penuh di y≈560; wordmark `Dapur Kos` serif 26px; tagline `Masak dari yang kamu punya.` 14px; tombol utama `Masuk` (primary 48 px, satu aksen kuning); tombol sekunder `Daftar` (secondary 44 px, `primary: false`); teks link `Jelajahi dulu tanpa akun`.
- **Konten:** `Dapur Kos`, `Masak dari yang kamu punya.`, `Masuk`, `Daftar`, `Jelajahi dulu tanpa akun`.
- **Komponen:** wallpaper + scrim krem, display serif, lead, tombol primary, tombol secondary, text link.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Masuk` | onClick | navigate push | Masuk |
| `Daftar` | onClick | navigate push | Daftar |
| `Jelajahi dulu tanpa akun` | onClick | muat katalog anonim, reset stack | Beranda |

- **Catatan:** splash **tidak auto-navigate**, walau ada token tersimpan. Aksi tulis pertama saat anonim (stok, rencana, favorit, catat masak) mengarah ke **route `Masuk`** (bukan sheet/drawer); setelah login/register, kembali ke halaman asal dan aksi dilanjutkan. Wallpaper memakai foto dari `https://images.unsplash.com/photo-1603133872878-684f208fb84b` (Unsplash License), disimpan sebagai `mobile/assets/images/splash_wallpaper.jpg` dan di-embed di `.figcraft`. User story 1.

### Status sinkron (29 Des 2026)

Satu baris `metaText` 11 px di bawah header (`ScreenShell`), tanpa chip, ikon, atau warna baru, **hanya muncul saat ada yang perlu diketahui user**: *"N perubahan menunggu sinkron"* saat antrean offline belum terkirim; *"Belum tersinkron"* saat restore sesi tertunda. **Kondisi normal tidak menampilkan baris status.** Perubahan offline langsung tampil di UI; angka stok & rekomendasi menyusul dari server saat sinkron selesai.

#### Masuk

- **Tujuan:** pengguna masuk dengan email dan kata sandi.
- **Blok:** header back berupa panah polos tanpa lingkaran (y≈70); judul serif `Selamat datang kembali.` dengan `kembali` kuning (y≈140); field email (y≈250); field kata sandi + toggle mata (y≈320); link `Lupa kata sandi?`; tombol utama `Masuk` (y≈430); divider `atau` (y≈496); tombol sekunder `Daftar` (y≈530); teks bantuan (y≈600). Link `Lupa kata sandi?` mengikuti keputusan §14.1 yang membatalkan keputusan lama.
- **Konten:** email `name@example.com`, kata sandi `••••••••`, `Lupa kata sandi?`, `Masuk`, `Daftar`, `Belum punya akun? Daftar sekarang`.
- **Komponen:** tombol back panah polos, display, field form, text link, tombol utama, tombol sekunder.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Splash |
| Toggle mata | onClick | setVariable `sandiTerlihat` | tetap di layar |
| `Lupa kata sandi?` | onClick | navigate push | Lupa kata sandi |
| `Masuk` | onClick | navigate push | Beranda |
| `Masuk` (dengan email belum terdaftar) | onClick | navigate push | Masuk — email belum terdaftar |
| `Daftar` | onClick | navigate push | Daftar |

- **Catatan:** jangan menaruh error default; error punya layar khusus. User story 1.

#### Daftar

- **Tujuan:** membuat akun baru.
- **Blok:** header back berupa panah polos tanpa lingkaran; judul `Mulai dari dapurmu.` dengan `dapurmu` kuning; field email; field kata sandi; field konfirmasi kata sandi; checkbox `Setuju untuk menyimpan data stok saya`; tombol utama `Buat akun`; link `Sudah punya akun? Masuk`.
- **Konten:** `name@example.com`, `Buat akun`, hint `Minimal 8 karakter`.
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
| `Tambah bahan pertama` | onClick | navigate | Tambah bahan |
| `Nanti saja` | onClick | navigate push | Stok kosong |

- **Catatan:** user story 2. Jangan langsung menuju `Stok` yang penuh; state kosong punya layar sendiri.

### B. Beranda & Dapur / Stok

#### Beranda

- **Tujuan:** layar pertama setelah login dan tiap buka aplikasi; menyapa pengguna dan menawarkan resep yang bisa langsung dimasak dari stok, plus ringkasan singkat stok.
- **Blok:** header wordmark `Dapur Kos` 18px + FAB chef kanan; judul `Halo, {nama}.` satu baris; subtitle ringkas `7 bahan tersimpan`; section `Masak hari ini` + tautan `Lihat semua ›` berisi 2–3 baris kartu resep yang 100% tersedia (foto kecil, judul, `5 dari 5 bahan ada di stok`, skor kanan); judul section `Sisa stokmu` + tautan `Lihat semua stok ›`; 3 baris stok teratas (nama + jumlah, tanpa chip status); tab bar `Beranda` aktif. Tidak ada search field, carousel, maupun FAB plus.
- **Konten:** `Halo, Dewantie.`; `7 bahan tersimpan`; `Masak hari ini` / `Lihat semua ›`; `Telur Dadar Sayur · 5 dari 5 bahan ada di stok`, `Tumis Tahu Tomat · 5 dari 5 bahan ada di stok`; `Sisa stokmu` / `Lihat semua stok ›`; `Tomat · 3 buah`, `Kangkung · 1 iket`, `Ayam · 2 potong`.
- **Komponen:** wordmark serif, FAB chef, display satu baris, subtitle, judul section, kartu baris daftar, baris stok, tab bar.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| FAB chef | onClick | navigate push | Rekomendasi |
| Baris resep `Masak hari ini` | onClick | navigate push | Detail resep |
| `Lihat semua ›` | onClick | navigate push | Rekomendasi |
| `Lihat semua stok ›` | onClick | navigate push | Stok |
| Baris Tomat / Kangkung / Ayam | onClick | navigate push | Detail bahan |
| Tab `Resep` | onClick | navigate | Resep |
| Tab `Rencana` | onClick | navigate | Rencana |
| Tab `Profil` | onClick | navigate | Profil |

- **Catatan:** user story 2, 8. Muncul tiap buka aplikasi, baik user baru maupun yang sudah pernah input stok (keputusan §14.25–26). Kartu hanya memuat resep dengan `missing` kosong, diambil dari urutan deterministik `Rekomendasi`, maksimal 3; resep yang kurang bahan tetap di `Rekomendasi`. Bila stok ada tapi belum ada resep yang cukup, kartu menampilkan `Tambah N bahan lagi untuk membuka resep pertama` dengan aksi `Tambah bahan`. Bila stok kosong, `Beranda` menampilkan state `Dapur masih kosong` (`Tambah bahan pertama` / `Nanti saja` → `Stok kosong`). Ringkasan hanya menampilkan 3 baris pertama; kelola stok lengkap ada di `Stok` (`Dapur`). Tidak ada chip filter maupun chip status stok.

#### Stok

- **Tujuan:** halaman `Dapur` untuk melihat dan mengelola seluruh stok per akun tanpa batas jumlah.
- **Blok:** header back + judul `Dapur` + FAB chef kanan; judul `Stok dapur.`; ringkasan `7 bahan tersimpan`; search field ketik langsung dengan kontrol urutan di dalamnya (`Urutan | Sisa ↑ | Sisa ↓`); daftar baris stok lengkap (nama + jumlah, tanpa chip status, di-scroll); tombol `Tambah bahan`.
- **Konten:** baris `Tomat · 3 buah`; `Kangkung · 1 iket`; `Ayam · 2 potong`; `Telur · 6 butir`; `Bawang putih · 5 siung`, dan seterusnya. Saat mengetik `tom`, hanya `Tomat · 3 buah` yang tampil; jika tidak ada yang cocok tampil `Tidak ada bahan di stok yang cocok.`
- **Komponen:** back button, judul header, FAB chef, display, search field inline, select, baris stok, tombol utama, link.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Beranda / induk |
| FAB chef | onClick | navigate push | Rekomendasi |
| Search field | onChanged | filter inline daftar stok user | tetap di `Stok` |
| Kontrol urutan di search | onSelected | sort sisa stok ASC/DESC | tetap di `Stok` |
| Baris Tomat / Kangkung / Ayam / Telur / Terigu / Bawang | onClick | navigate push | Detail bahan |
| Tombol `Tambah bahan` | onClick | navigate | Tambah bahan |

- **Catatan:** user story 2. Dibuka dari `Beranda` lewat `Lihat semua stok ›` (keputusan §14.26). Pencarian dilakukan di tempat, **hanya memfilter stok milik akun ini** dengan normalisasi nama/alias (`baput` → `Bawang putih`), tidak berpindah layar dan tidak mencari katalog global; saat tidak ada hasil, tombol `Tambah bahan` membuka katalog global. Tidak memakai tab bar; daftar tidak di-limit dan di-scroll. Bila stok kosong, tampilkan state `Stok kosong` (`Belum ada stok.` + `Tambah bahan`). Tidak ada chip filter maupun chip status stok.

#### Stok kosong

- **Tujuan:** state saat akun baru belum punya bahan.
- **Blok:** header wordmark; judul `Belum ada stok.` dengan `stok` kuning; ilustrasi mangkuk 120px; tombol utama `Tambah bahan`; link `Lihat semua resep`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Tambah bahan` | onClick | navigate | Tambah bahan |
| `Lihat semua resep` | onClick | navigate | Resep |
| Tab lain | onClick | navigate | hub terkait |

- **Catatan:** user story 2. Jangan menampilkan daftar kosong tanpa ajakan.

#### Stok — cari bahan

- **Tujuan:** mencari bahan di stok dan katalog.
- **Blok:** search field aktif dengan teks `tom`, tanpa ikon filter; hasil `Tomat · 3 buah`; `Tomat merah · 3 buah` (alias dikenali sebagai satu bahan); kartu hint `Nama yang berbeda tetap dikenali sebagai satu bahan.`; tombol `+ Tambah baru`.
- **Konten:** query `tom`; hasil `Tomat · 3 buah`; alias `tomat merah` → `Tomat`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` | onClick | navigate back | Stok |
| Baris hasil | onClick | navigate push | Detail bahan |
| `+ Tambah baru` | onClick | navigate | Tambah bahan |

- **Catatan:** user story 2, 16. Route peninggalan prototype; pencarian stok di aplikasi kini inline di `Stok` (keputusan §14.27) dan hanya menghasilkan stok milik akun ini, bukan katalog global. Pencarian katalog global berada di sheet `Tambah bahan`. Contoh alias yang benar: `Tomat merah` dan `tomato`.

#### Detail bahan

- **Tujuan:** menjelaskan asal angka dan perkiraan berat.
- **Blok:** header back + judul `Tomat`; foto thumbnail 96px (y≈140); tabel (y≈260) `Yang kamu input | Perkiraan berat` dengan baris `3 buah | ≈ 300 g`; banner `Berat hanya perkiraan. Cukup pakai satuan yang kamu lihat di dapur, seperti 1 iket atau 1 buah.`; kartu `Dipakai 3 resep` (y≈600); tombol sekunder `Ubah` + `Hapus` (y≈680).
- **Konten:** `3 buah` → `≈ 300 g`, `Dipakai 3 resep`, `Ubah`, `Hapus`.
- **Komponen:** back button, foto, kartu dua kolom, hint card, tombol sekunder.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| `Ubah` | onClick | navigate | Ubah bahan |
| `Hapus` | onClick | navigate | Hapus bahan |
| `Dipakai 3 resep` | onClick | navigate push | Rekomendasi |

- **Catatan:** user story 3, 6. Berat dalam gram hanya perkiraan; satuan dapur dipakai apa adanya. Untuk bahan pribadi, ganti `Dipakai 3 resep` dengan `Belum ada resep yang pakai ini` dan hapus tautan.

#### Tambah bahan (drawer)

- **Tujuan:** satu jalur input bahan dari katalog dengan satuan dapur dan perkiraan berat, tanpa meninggalkan layar induk.
- **Blok:** drawer dari bawah (bukan route baru) dengan handle dan header `Tambah bahan` + tombol tutup; select `Bahan dari katalog` (semua `catalogIngredients`); field `Jumlah`; select `Satuan` (satuan default bahan + `gram`); teks `Opsional: 3 buah ≈ 300 g (perkiraan)`; banner `Pakai satuan yang kamu lihat di dapur. Berat hanya perkiraan untuk menghitung.`; tombol utama `Simpan ke stok`; link `Bahan tidak ditemukan?`.
- **Konten:** `Tomat`, `3`, `buah`, `Opsional: 3 buah ≈ 300 g (perkiraan)`, `Simpan ke stok`, `Bahan tidak ditemukan?`.
- **Komponen:** `BottomDrawer` (komponen drawer reusable), `SelectBox`, field form, hint card, tombol utama.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup | onClick | tutup drawer | kembali ke induk |
| Select bahan | onChange | setVariable `bahanTerpilih` + satuan default | tetap di drawer |
| Select satuan | onChange | setVariable `satuan` + perbarui hint | tetap di drawer |
| `Simpan ke stok` | onClick | tutup drawer + toast | Stok tersimpan |
| `Bahan tidak ditemukan?` | onClick | ganti drawer | Tambah bahan pribadi |

- **Catatan:** user story 2, 3. Dibuka dari `Stok`, `Beranda`, `Stok kosong`, `Daftar belanja`, dan `Dapur masih kosong` tanpa pindah layar. Input memakai satuan wajar dapur (`butir`, `buah`, `iket`, `potong`, `genggam`, `sendok`); gram/kg hanya perkiraan opsional di belakang layar. Tampilkan angka asli dan perkiraan berat berdampingan sebelum simpan. Validasi satuan tidak dikenal tetap menjadi tanggung jawab server.

#### Tambah bahan pribadi (drawer)

- **Tujuan:** menyimpan bahan di luar katalog tanpa menaikkan skor resep.
- **Blok:** drawer; header `Tambah bahan pribadi`; field `Nama bahan`; field jumlah + satuan; hint card `Bahan ini hanya terlihat oleh akun kamu.`; banner `danger-soft` `Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.`; tombol `Simpan`.
- **Konten:** nama `Saus sambal botolan`, jumlah `1 botol`, hint sesuai di atas.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup | onClick | tutup drawer | kembali ke induk |
| `Simpan` | onClick | tutup drawer + toast | Stok tersimpan |
| `Kembali ke daftar bahan` | onClick | ganti drawer | Tambah bahan |

- **Catatan:** user story 6. Jangan menampilkan tombol "Lihat resep yang pakai ini" di detail bahan pribadi.

#### Ubah bahan (overlay)

- **Tujuan:** mengoreksi jumlah atau satuan.
- **Blok:** latar terang; sheet; header `Ubah Tomat`; field jumlah `3`; segmented satuan `buah` aktif; banner `Perubahan tidak menghapus riwayat masak. Nilai asli tetap ditampilkan.`; footer `Simpan perubahan`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup | onClick | back | Detail bahan |
| `Simpan perubahan` | onClick | navigate | Stok tersimpan |

- **Catatan:** user story 2. Nilai asli tetap ditampilkan berdampingan dengan perkiraan berat.

#### Hapus bahan (overlay)

- **Tujuan:** konfirmasi penghapusan.
- **Blok:** latar terang; dialog 320px radius 24; ikon peringatan; judul `Hapus Tomat dari stok?`; body `Bahan ini dipakai 3 resep. Rencana yang sudah dibuat tidak berubah.`; tombol sekunder `Batal`; tombol teks `Hapus` dengan teks `danger`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` | onClick | back | Detail bahan |
| `Hapus` | onClick | navigate | Stok, dengan toast "Bahan dihapus" |

- **Catatan:** user story 2. Body dialog harus menyebut dampak ke rencana, bukan hanya konfirmasi generik.

#### Stok tersimpan (overlay)

- **Tujuan:** konfirmasi singkat bahwa perubahan tersimpan.
- **Blok:** latar terang transparan; pill gelap di atas tab bar, teks krem `Stok tersimpan · Tomat 3 buah`; ikon cek `sage`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| — | afterDelay 2500ms | back | balik ke induk |

- **Catatan:** pakai komponen toast. Varian teks: `Bahan dihapus`, `Perubahan disimpan`, `Stok sudah dipotong`.

### C. Resep

#### Resep

- **Tujuan:** katalog resep kurasi sebagai inspirasi.
- **Blok:** header wordmark + FAB chef; judul `Resep untuk kamu.` dengan `kamu` kuning; search field ketik langsung tanpa ikon filter; satu kartu unggulan `Pancake Pisang Madu` foto 3:2 + judul + helper `Paling banyak disukai · 12 favorit` (tanpa bookmark, bukan carousel); `Lihat resep favorit kamu ›`; judul section `Semua resep` + tautan `Paling disukai ›` (mengurutkan daftar dari favorit terbanyak, tap lagi kembali ke `Urutan tersimpan ›`); daftar seluruh resep (foto, judul, `2 porsi · N favorit`, heart); tab bar `Resep` aktif. Saat query aktif, kartu unggulan dan link favorit disembunyikan, judul section menjadi `Hasil pencarian`, dan hanya baris yang cocok yang tampil.
- **Komponen:** kartu media unggulan, search field inline, kartu baris daftar, heart.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| FAB chef | onClick | navigate push | Rekomendasi |
| Search field | onChanged | filter inline daftar `Semua resep` berdasarkan nama resep | tetap di `Resep` |
| Kartu unggulan | onClick | navigate push | Detail resep — kurang satu bahan |
| `Lihat resep favorit kamu ›` | onClick | navigate push | Resep favorit |
| `Paling disukai ›` / `Urutan tersimpan ›` | onClick | sort daftar favorit / asli | tetap di layar |
| Baris resep di `Semua resep` / `Hasil pencarian` | onClick | navigate push | Detail resep / Detail resep — kurang satu bahan |
| Heart | onClick | setVariable `favorit` | tetap di layar |
| Tab `Beranda` | onClick | navigate | Beranda |
| Tab `Rencana` | onClick | navigate | Rencana |
| Tab `Profil` | onClick | navigate | Profil |

- **Catatan:** user story 7, 26. Pencarian resep dilakukan di tempat tanpa pindah layar (keputusan §14.2, §14.34): hanya mencocokkan **nama resep** dari daftar `Semua resep`, bukan nama bahan. Halaman ini adalah katalog lengkap: hero favorit global + seluruh resep dengan meta porsi/favorit. Ranking stok tidak diulang di sini (keputusan §14.33); pintu ke `Rekomendasi` adalah FAB chef.

#### Rekomendasi

- **Tujuan:** menyajikan resep yang diurutkan dari seberapa banyak stok kepakai.
- **Blok:** header back + judul `Masak dari yang kamu punya.` dengan `punya` kuning; kartu skor `5 dari 5 bahan ada di stok` dengan progress; daftar kartu resep: `Telur Dadar Sayur (5/5)`, `Tumis Tahu Tomat (5/5)`, `Nasi Goreng Bawang (4/5, kurang kecap)`, `Pancake Pisang Madu (4/6, kurang madu & susu)`; tombol `Lihat semua resep` di bawah.
- **Komponen:** display, lead, kartu skor, progress, banner, kartu baris daftar dengan badge skor.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| Kartu `Telur Dadar Sayur` | onClick | navigate push | Detail resep |
| Kartu `Pancake Pisang Madu` | onClick | navigate push | Detail resep — kurang satu bahan |
| Baris `Nasi Goreng Bawang` | onClick | navigate push | Detail resep — kurang satu bahan |
| `Lihat semua resep` | onClick | navigate push | Resep |

- **Catatan:** user story 8, 9, 22. Urutan harus deterministik dan alasan skor selalu terlihat. Kartu dengan bahan kurang tetap muncul.

#### Rekomendasi kosong

- **Tujuan:** menjelaskan mengapa tidak ada resep cocok dan memberi jalan keluar.
- **Blok:** header back; ilustrasi panci 120px; judul `Belum ada resep yang cocok.` dengan `cocok` kuning; lead `Tambah dua bahan lagi untuk membuka enam resep.`; kartu saran `Bahan yang sering dipakai: telur, bawang, garam`; tombol utama `Tambah bahan`; tombol sekunder `Lihat semua resep`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Stok |
| `Tambah bahan` | onClick | navigate | Tambah bahan |
| `Lihat semua resep` | onClick | navigate push | Resep |

- **Catatan:** user story 8, 36. Pesan harus menyebut jumlah konkret, bukan "stok tidak cukup" saja.

#### Detail resep

- **Tujuan:** memberi gambaran lengkap sebelum memasak atau menjadwalkan.
- **Blok:** header back; foto 3:2; judul serif `Telur Dadar Sayur`; tombol Favorit; banner `sage` `5 dari 5 bahan ada di stok`; segmented `Ada di stok (5)` / `Perlu beli (0)`; daftar bahan dengan takaran (`Telur 2 butir`, `Kangkung 1 iket`, `Wortel 1 buah`, `Bawang putih 2 siung`, `Cabe 2 buah`); judul `Langkah` + daftar 1–4; tombol utama `Tambah ke rencana`; tombol sekunder `Ubah resep`.
- **Komponen:** foto, serif, badge, segmented, daftar bahan, daftar langkah, tombol utama, tombol sekunder.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rekomendasi |
| `Tombol favorit` | onClick | setVariable `favorit` | tetap di layar |
| `Tambah ke rencana` | onClick | navigate | Tambah ke rencana |
| `Ubah resep` | onClick | navigate | Ubah resep |

- **Catatan:** user story 7, 15, 16. Jangan mengarang URL atau nama tokoh.

#### Detail resep — kurang satu bahan

- **Tujuan:** tetap menjual resep yang hampir bisa dibuat sambil jujur soal kekurangan.
- **Blok:** sama seperti `Detail resep` tanpa baris meta; banner `danger-soft` `Kurang 1 bahan: madu 2 sdm`; segmented `Ada di stok (4)` / `Perlu beli (1)`; baris madu dengan ikon keranjang; tombol utama `Lihat daftar belanja`; tombol sekunder `Tetap tambah ke rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rekomendasi |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |
| `Tetap tambah ke rencana` | onClick | navigate | Tambah ke rencana |

- **Catatan:** user story 9, 23, 24. Jangan menyembunyikan resep hanya karena kurang satu bahan.

#### Tambah ke rencana (overlay)

- **Tujuan:** memilih hari dan porsi sebelum menu masuk planner.
- **Blok:** latar terang; sheet; header `Tambah ke rencana`; kartu resep mini `Telur Dadar Sayur · 2 porsi`; label `Hari`; segmented `Sen 22 | Sel 23 | Rab 24`; label `Porsi`; stepper `− 2 +`; kartu pratinjau `Stok setelah masak: Telur 4 butir · Kangkung ½ iket`; footer `Tambahkan`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup | onClick | back | balik ke induk |
| Hari | onClick | setVariable `hari` | tetap di sheet |
| Stepper | onClick | setVariable `porsi` | perbarui pratinjau |
| `Tambahkan` | onClick | navigate | Detail rencana |

- **Catatan:** user story 10, 13. Pratinjau tidak menulis stok; ini hanya simulasi.

### D. Rencana / Planner

#### Rencana

- **Tujuan:** hub untuk rencana tersimpan.
- **Blok:** header judul `Rencana`; segmented `Aktif (N)` / `Draf (M)` / `Selesai (K)`; kartu rencana aktif (dengan progress, badge restock, dan aksi `Hapus rencana` hanya di tab `Aktif`); kartu draf di tab `Draf` (ketuk → lanjutkan di `Planner`, atau `Hapus draf`); tab `Selesai` menampilkan rencana yang seluruh menunya sudah dimasak; banner pengingat `Hari ini kamu ada jadwal masak. Jangan lupa masak, ya!`; tombol utama `Buat rencana baru`; link `Lihat daftar belanja`; tab bar `Rencana` aktif.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Kartu rencana | onClick | navigate push | Detail rencana |
| `Buat rencana baru` | onClick | navigate push | Buat rencana |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |
| Tab `Beranda` / `Resep` / `Profil` | onClick | navigate | hub terkait |

- **Catatan:** user story 13, 31. Rencana tersimpan per akun; ubah rencana tidak memotong stok.

#### Rencana kosong

- **Tujuan:** state sebelum ada rencana.
- **Blok:** ilustrasi kalender 120px; judul `Belum ada rencana.` dengan `rencana` kuning; tombol utama `Buat rencana`; tombol sekunder `Lihat resep dulu`.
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
- **Blok:** header back + judul `Rencana 5 hari`; tanggal `22–26 Des 2026`; tab hari horizontal `Sen 22 | Sel 23 | Rab 24 | Kam 25 | Jum 26` (Sen aktif); kartu hari: `Senin, 22 Desember`; menu `Telur Dadar Sayur · 2 porsi` (dengan stepper), `Tumis Tahu Tomat · 2 porsi`; tombol `+ Tambah menu`; ringkasan `Sisa stok setelah hari ini: Telur 2 butir, Kangkung 0 iket`; footer tombol utama `Pratinjau rencana`; tombol sekunder `Simpan draf`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Buat rencana |
| Tab hari | onClick | navigate | Planner (tetap di layar) |
| Stepper porsi | onClick | setVariable `porsi` | perbarui ringkasan |
| `+ Tambah menu` | onClick | navigate | Pilih resep |
| `Pratinjau rencana` | onClick | navigate push | Pratinjau rencana |
| `Simpan draf` | onClick | navigate | Rencana + toast `Draf tersimpan` |

- **Catatan:** user story 10, 11, 13, 26, 31. Jangan pernah menulis ke stok dari layar ini.

#### Pilih resep (overlay)

- **Tujuan:** memilih resep untuk hari yang sedang disusun.
- **Blok:** latar terang; sheet; header `Pilih resep · Senin 22 Des`; search field; daftar resep dengan skor `5/5`, `5/5`, `4/5`, `4/6`; badge `Kangkung segera dipakai`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Tutup | onClick | back | Planner |
| Baris resep | onClick | back | Planner, menu bertambah |

- **Catatan:** user story 10. Daftar memakai urutan yang sama dengan `Rekomendasi`.

#### Pratinjau rencana

- **Tujuan:** menunjukkan simulasi kumulatif hari-per-hari sebelum menyimpan.
- **Blok:** header back; judul `Simulasi 5 hari.` dengan `hari` kuning; timeline 5 baris: H1 `Telur 4 butir`, H2 `Telur 2 butir`, H3 `Kurang telur 1 butir · butuh restock` (danger), H4 `Tumis Tahu Tomat`, H5 `Telur Dadar Sayur`; banner `danger-soft` `1 hari tidak bisa dipenuhi stok.`; tombol utama `Lihat hari yang bermasalah`; tombol sekunder `Sesuaikan rencana`; tombol teks `Simpan rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Planner |
| `Lihat hari yang bermasalah` | onClick | navigate push | Pratinjau — butuh restock |
| `Sesuaikan rencana` | onClick | navigate back | Planner |
| `Simpan rencana` | onClick | navigate push | Detail rencana |

- **Catatan:** user story 11, 26. Pratinjau tidak menulis data. Tampilkan sisa stok, bukan stok awal, di setiap hari.

#### Pratinjau — butuh restock

- **Tujuan:** merinci hari yang tidak tercukupi stok.
- **Blok:** header back; judul `Hari 3 butuh restock.` dengan `restock` terracotta; banner `Perkiraan konsumsi hari 3 melebihi sisa stok.`; tabel `Bahan | Kebutuhan | Sisa | Kurang`: Telur `2 butir | 1 butir | 1 butir`, Kangkung `50 g | 0 g | 50 g`; kartu `Menu terdampak: Telur Dadar Sayur · 2 porsi`; tombol utama `Buat daftar belanja`; tombol sekunder `Kembali ke planner`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Pratinjau rencana |
| `Buat daftar belanja` | onClick | navigate push | Daftar belanja |
| `Kembali ke planner` | onClick | navigate back | Planner |

- **Catatan:** user story 11, 27, 28. Kata "butuh restock" harus persis seperti ini, bukan "gagal".

#### Rencana ditolak

- **Tujuan:** menolak rencana mustahil lebih awal dan menawarkan alternatif.
- **Blok:** latar `danger-soft` penuh bagian atas; ilustrasi kalender dengan tanda seru; judul `Rencana 30 hari terlalu jauh.` dengan `terlalu jauh` terracotta; dua kartu saran: `Persingkat jadi 3 hari` (panah), `Lihat daftar belanja`; tombol sekunder `Ubah horizon`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Persingkat jadi 3 hari` | onClick | navigate push | Planner (horizon 3) |
| `Lihat daftar belanja` | onClick | navigate push | Daftar belanja |
| `Ubah horizon` | onClick | navigate back | Buat rencana |

- **Catatan:** user story 12, 29, 30. Ini satu dari dua momen warna penuh; sisanya kreatif tetap krem.

#### Daftar belanja

- **Tujuan:** mengumpulkan bahan kurang jadi daftar yang bisa dicentang.
- **Blok:** header back; judul `Daftar belanja.` dengan `belanja` kuning; lead `3 bahan untuk menutup rencana 5 hari.`; daftar checkbox: `Telur 1 butir`, `Kangkung ½ iket`, `Madu 2 sdm`; progress `0 dari 3 dibeli`; kartu info `Madu tidak ada resep lain yang memakainya minggu ini.`; tombol utama `Sudah belanja, tambah stok`; tombol sekunder `Kembali ke rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | induk (Pratinjau — butuh restock / Rencana) |
| Checkbox | onClick | setVariable `sudahDibeli` | tetap di layar |
| `Sudah belanja, tambah stok` | onClick | navigate | Tambah bahan |
| `Kembali ke rencana` | onClick | navigate back | Rencana |

- **Catatan:** user story 9, 28. Setelah menambah stok, stok bertambah — bukan planner yang berubah.

#### Detail rencana

- **Tujuan:** melihat dan mengubah rencana tersimpan tanpa memotong stok.
- **Blok:** header back + aksi `Ubah`; judul `Rencana 5 hari`; tanggal `22–26 Des 2026`; kartu ringkasan `3 dari 5 hari tersusun`; timeline hari dengan menu; badge `Hari 3 butuh restock`; baris `Telur Dadar Sayur · 2 porsi` dengan tombol `Tandai sudah dimasak`; tombol sekunder `Selesai masak & keluar`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Rencana |
| `Ubah` | onClick | navigate | Ubah rencana |
| `Tandai sudah dimasak` | onClick | navigate | Sudah dimasak |
| Menu sudah ditandai | onClick | navigate | Sudah ditandai |
| `Selesai masak & keluar` | onClick | navigate | Sudah dimasak |
| Badge restock | onClick | navigate push | Pratinjau — butuh restock |

- **Catatan:** user story 13, 31, 32. Tombol "Ubah" mengubah rencana, bukan stok.

#### Sudah dimasak (overlay)

- **Tujuan:** konfirmasi pencatatan yang akan memotong stok.
- **Blok:** latar terang; dialog; judul `Tandai sudah dimasak?`; body `Telur Dadar Sayur · 2 porsi`; kartu rincian pemotongan `Telur 2 butir · Kangkung ½ iket · Wortel 1 buah`; hint `Stok dipotong sekali untuk pencatatan ini.`; tombol sekunder `Batal`; tombol utama `Tandai & potong stok`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` | onClick | back | Detail rencana |
| `Tandai & potong` | onClick | navigate | Stok setelah masak |

- **Catatan:** user story 14, 32, 33. Rincian pemotongan harus sesuai porsi, bukan resep utuh.

#### Stok setelah masak

- **Tujuan:** menunjukkan hasil pemotongan stok.
- **Blok:** header back; judul `Stok setelah masak.` dengan `setelah` kuning; tabel sebelum→sesudah: `Telur 6 → 4 butir`, `Kangkung 1 → ½ iket`, `Tahu 3 → 2 potong`; banner `sage` `Dipotong sekali. Menandai lagi tidak memotong dua kali.`; tombol utama `Lihat stok`; tombol sekunder `Lihat rencana`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Detail rencana |
| `Lihat stok` | onClick | navigate push | Stok |
| `Lihat rencana` | onClick | navigate | Detail rencana |

- **Catatan:** user story 14, 33, 35. Stok berubah hanya lewat jalur ini.

#### Sudah ditandai

- **Tujuan:** menolak pencatatan kedua tanpa mengubah stok.
- **Blok:** latar terang; dialog; ikon cek; judul `Menu ini sudah ditandai.`; body `Stok tidak dipotong dua kali. Pencatatan tersimpan di riwayat masak.`; tombol sekunder `Lihat riwayat`; tombol utama `Mengerti`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Mengerti` | onClick | back | Detail rencana |
| `Lihat riwayat` | onClick | navigate | Riwayat masak |

- **Catatan:** user story 14, 33. Ini state proteksi, bukan error.

### E. Gizi & Profil

#### Profil

- **Tujuan:** akun, preferensi, dan pintu ke penjelasan data.
- **Blok:** header judul `Profil`; kartu avatar + nama + email (tap → pop-up `Ubah profil`); baris `Riwayat masak`, `Akun & keamanan`, `Tentang normalisasi`; tombol `Keluar` dengan teks danger; tab bar `Profil` aktif.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Kartu akun | onClick | openOverlay | Ubah profil (sheet) |
| `Riwayat masak` | onClick | navigate push | Riwayat masak |
| `Akun & keamanan` | onClick | navigate push | Akun & keamanan |
| `Tentang normalisasi` | onClick | navigate push | Tentang normalisasi |
| `Keluar` | onClick | openOverlay | Keluar (dialog) |
| Tab lain | onClick | navigate | hub terkait |

- **Catatan:** user story 17. Tidak ada menu duplikat: `Resep favorit` sudah ada di tab `Resep`, `Stok`/`Kelola stok` sudah ada dari `Beranda`, `Ubah profil` dipanggil dari kartu akun, dan `Pengingat kedaluwarsa` sudah dihapus. Panah di setiap baris menghadap kanan.

#### Tentang normalisasi

- **Tujuan:** penjelasan permanen untuk konsep yang paling sering disalahpahami.
- **Blok:** header back; judul `Angka yang jujur.` dengan `jujur` kuning; section `Normalisasi` dengan contoh `3 buah tomat = 300 g`, teks `Tabel konversi yang sama dipakai stok, resep, dan planner. Nilai asli tetap ditampilkan.`; section `Bahan pribadi` dengan teks `Tidak menaikkan skor resep mana pun.`; tombol `Mengerti`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back / `Mengerti` | onClick | navigate back | Profil |

- **Catatan:** user story 3. Teks ini harus sama persis dengan hint di `Detail bahan` dan `Tambah bahan`.

#### Riwayat masak

- **Tujuan:** daftar permanen pencatatan menu yang sudah dimasak (keputusan §14.3).
- **Blok:** header back; judul `Riwayat` / `masak.` kuning; lead `Stok dipotong sekali untuk setiap pencatatan.`; tiga baris `22 Des 2026 · Telur Dadar Sayur · Telur 2 butir, Kangkung ½ iket`, `22 Des 2026 · Tumis Tahu Tomat · Tahu 1 potong, Tomat 2 buah`, `21 Des 2026 · Nasi Goreng Bawang · Telur 1 butir, Nasi 100 g`; kartu `Menandai lagi tidak memotong stok dua kali.`; tombol sekunder `Kembali ke profil`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Profil |
| `Kembali ke profil` | onClick | navigate | Profil |

- **Catatan:** user story 14, 32, 33. `Sudah ditandai → Lihat riwayat` kini menuju frame ini, bukan `Profil`.

#### Keluar (overlay)

- **Tujuan:** konfirmasi logout.
- **Blok:** latar terang; dialog; judul `Keluar dari akun?`; body `Stok dan rencana tetap tersimpan. Kamu bisa masuk lagi kapan saja.`; tombol sekunder `Batal`; tombol teks `Keluar`.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| `Batal` | onClick | back | Profil |
| `Keluar` | onClick | navigate | Splash |

- **Catatan:** user story 17. Token di perangkat dihapus; data server tidak.

#### Lupa kata sandi

- **Tujuan:** meminta tautan reset saat kata sandi terlupa (membatalkan §14.1).
- **Blok:** header back; judul `Reset kata sandi.`; field email `name@example.com`; helper `Kami kirim tautan ke email ini.`; tombol `Kirim tautan`; link `Kembali ke masuk`.
- **Interaksi:** Back / `Kembali ke masuk` → Masuk; `Kirim tautan` → toast `Tautan terkirim` (afterDelay 2500ms → balik).

#### Ubah profil

- **Tujuan:** mengubah nama dan email akun (membatalkan §14.4 untuk baris `Akun & keamanan`).
- **Blok:** header back; judul `Ubah profil.`; field `Dewantie`, `name@example.com`; tombol `Simpan perubahan`.
- **Interaksi:** Back / `Simpan perubahan` → Profil.

#### Hapus rencana (overlay)

- **Tujuan:** menghapus rencana tersimpan tanpa menyentuh stok/riwayat.
- **Blok:** latar terang; dialog `Hapus rencana ini?`; body `Rencana dihapus. Stok dan riwayat masak tetap tersimpan.`; tombol `Batal` dan `Hapus`.
- **Interaksi:** Batal → back; Hapus → Rencana kosong.

#### Batalkan catatan (overlay)

- **Tujuan:** membatalkan pencatatan "sudah dimasak" dan mengembalikan stok sekali.
- **Blok:** latar terang; dialog `Batalkan catatan?`; body `Stok yang sudah dipotong akan dikembalikan sekali ini.`; tombol `Batal` dan `Batalkan`.
- **Interaksi:** Batal → back; Batalkan → Riwayat masak.

#### Tautan terkirim (overlay toast)

- **Tujuan:** konfirmasi singkat permintaan reset kata sandi.
- **Blok:** latar terang; pill tinta gelap berisi `Tautan reset dikirim ke emailmu.`
- **Interaksi:** afterDelay 2500ms → back.

#### Resep favorit

- **Tujuan:** daftar resep yang ditandai hati oleh akun ini (frame ke-50, selaras dengan route Flutter).
- **Blok:** header back `Resep favorit`; judul `Menu yang kamu sukai.` dengan `sukai` kuning; daftar baris resep favorit (`Telur Dadar Sayur`, `Tumis Tahu Tomat`) dengan `Meta` `Difavoritkan` dan hati terisi `#E9B84E`; `Lihat semua resep`.
- **Komponen:** header back, judul serif, kartu baris daftar, heart terisi, link.
- **Interaksi:**

| Elemen | Trigger | Aksi | Tujuan |
|---|---|---|---|
| Back | onClick | navigate back | Profil |
| Baris resep | onClick | navigate push | Detail resep |
| Heart | onClick | setVariable `favorit` | tetap di layar |
| `Lihat semua resep` | onClick | navigate push | Resep |

## 9. Rangkuman wiring per flow

### Onboarding & akun

```
Splash → Masuk
Masuk ⇄ Daftar
Masuk → Masuk — email belum terdaftar → Daftar
Daftar → Daftar — email sudah dipakai → Masuk
Masuk → [Lupa kata sandi] → [Kirim tautan] → Tautan terkirim → Masuk
Masuk / Daftar → Beranda (stok kosong: `Dapur masih kosong`) → [Tambah bahan pertama] → Stok
Dapur masih kosong → Stok kosong
Beranda → [Lihat semua stok ›] → Stok
```

### Core loop

```
Beranda → [Foto / rekomendasi] → Detail resep → [Tambah ke rencana] → Planner
Beranda → [Sisa stokmu] → Detail bahan
Stok → [cari inline] → Detail bahan
Stok → [Tambah bahan] → Stok tersimpan → Stok
Stok → Rekomendasi → Detail resep → [Tambah ke rencana] → Planner
Planner → [Pilih resep] → Planner
Planner → Pratinjau rencana → Pratinjau — butuh restock → Daftar belanja
Planner → Rencana → Detail rencana → [Sudah dimasak] → Stok setelah masak
Detail rencana → [Selesai masak & keluar] → Sudah dimasak
Rencana → [Hapus rencana] → Rencana kosong
Stok setelah masak → Detail rencana
Detail resep → [Ubah resep] → Ubah resep → Detail resep
```

### Edge & error

```
Stok kosong → [Tambah bahan]
Rekomendasi kosong → [Tambah bahan] / Resep
Detail resep — kurang satu bahan → Daftar belanja
Buat rencana (horizon ekstrem) → Rencana ditolak → Planner / Daftar belanja
Detail bahan → [Hapus bahan] → Stok
Detail rencana → Sudah ditandai → Riwayat masak
Riwayat masak → [Batalkan catatan] → Riwayat masak
Profil → [Ubah profil] → Profil
Profil → [Keluar] → Splash
```

### Tab bar (global)

| Tab | Tujuan |
|---|---|
| Beranda | Beranda |
| Resep | Resep |
| Rencana | Rencana |
| Profil | Profil |

`Dapur` (`Stok`) bukan tab; dibuka dari `Beranda` lewat `Lihat semua stok ›` dan dari `Stok setelah masak` lewat `Lihat stok`.

## 10. Overlay & state

| Overlay | Dibuka dari | Ditutup oleh | Stack |
|---|---|---|---|
| Tambah bahan | Beranda, Stok, Stok kosong, segera dipakai, cari, Dapur masih kosong, Daftar belanja | tutup / swap ke pribadi | drawer (`BottomDrawer`) |
| Tambah bahan pribadi | Tambah bahan | tutup / swap balik | drawer (`BottomDrawer`) |
| Ubah bahan | Detail bahan | tutup / simpan | sheet |
| Hapus bahan | Detail bahan | Batal / Hapus | dialog |
| Stok tersimpan | aksi simpan stok | afterDelay 2500ms | toast |
| Tambah ke rencana | Detail resep, Detail resep — kurang satu bahan | tutup / Tambahkan | sheet |
| Pilih resep | Planner | tutup / pilih resep | sheet |
| Ubah resep | Detail resep | tutup / Simpan perubahan | sheet |
| Ubah rencana | Detail rencana | tutup / Simpan perubahan / Buka planner | sheet |
| Sudah dimasak | Detail rencana | Batal / Tandai & potong | dialog |
| Sudah ditandai | Detail rencana (menu sudah dicatat) | Mengerti / Lihat riwayat | dialog |
| Keluar | Profil | Batal / Keluar | dialog |
| Hapus rencana | Rencana | Batal / Hapus | dialog |
| Batalkan catatan | Riwayat masak | Batal / Batalkan | dialog |
| Tautan terkirim | Lupa kata sandi | afterDelay 2500ms | toast |

State yang harus dibedakan secara visual: `default`, `hover`, `pressed`, `focus-visible`, `active` (chip/tab), `disabled`, `error` (field), `empty`, `warning`, `success`.

## 11. Operasional FigCraft

- App & CLI: `C:\Program Files\ArtCraft\FigCraft\figcraft-cli.exe`, versi `0.21.0` (sesuai skill `figcraft`).
- MCP sudah aktif (27 tool `figcraft`) lewat `C:\Program Files\ArtCraft\FigCraft\figcraft-cli.exe`, versi `0.21.0`. Workspace aktual = `D:\dapur-kos\dapur-kos`; file desain dibaca/ditulis agent lewat folder `C:\Users\Lenovo\Documents\ArtCraft\Agents\FigCraft`, lalu disalin kembali ke `design/`. Tool yang dipakai: `list_commands`, `run_command`, `batch`, `inspect_document`, `get_node`, `screenshot`, `design.audit`, `file.exportPrototypeHtml`.
- Implementasi mobile memakai MVVM tanpa paket tambahan: `data/models.dart` + `data/repository.dart` (Model), `viewmodels/app_viewmodel.dart` (ViewModel, `ChangeNotifier`), `ui/` (View via `AppScope`/`InheritedNotifier`). Route mengikuti nama frame prototype, ditambah `Beranda` (keputusan §14.26). Detail ada di `mobile/README.md`.
- Backend MCP headless (tanpa window). Jalur CLI tetap tersedia untuk verifikasi:

```
figcraft-cli run build.json --out design/dapur-kos.figcraft
figcraft-cli info design/dapur-kos.figcraft --json
figcraft-cli render design/dapur-kos.figcraft -o preview/ --scale 1
```

- Command yang benar-benar dipakai (diverifikasi lewat `list_commands`): `page.rename`, `page.add`, `page.setBackground`, `page.select`, `variable.createCollection`, `variable.create`, `variable.set`, `node.create`, `node.set`, `edit.delete`, `object.moveToPage`, `proto.interaction.add`, `proto.flow.add`, `design.audit`, `file.exportPrototypeHtml`, `file.save`. Catatan: `node.create` tidak menerima `fill` langsung — pakai `props: {fill: ...}`; referensi antar langkah `batch` memakai `{"$ref":"nama","field":"children/0/id"}`.
- `node.create` menerima `children` sehingga satu layar bisa dibuat dalam satu langkah bertingkat; pakai ini agar tiap batch tetap satu undo step.
- Skrip build tidak disimpan ke repo; artefak yang masuk repo hanya `.figcraft`-nya.
- Verifikasi tiap batch: render PNG → cek proporsi, inset 24px, satu aksi kuning, tidak ada nomor di nama frame. Verifikasi akhir sudah dijalankan: `design.audit` tidak `truncated`; `file.exportPrototypeHtml` menghasilkan 49 frame dan hanya satu warning ("text, fills and other properties bound to variables ... screens show their exported values") — tidak ada warning overlay.

### Hasil audit terakhir

`design.audit {scope:'document', preset:'recommended', limit:100000}` → 1.746 node, `truncated: false`, 51 temuan high, 27 medium, 2.050 low. Seluruh high adalah `color.contrast` pada pasangan warna yang **sengaja** dipertahankan dari `app.jpeg`: sorotan kuning `#F2C96B` di atas krem (21), chip peringatan `#E9B84E` di atas `#FBE7B6` (7), dan aksen sage `#7E8B6F` (23). `muted` dan `danger` sudah digelapkan masing-masing ke `#6F6556` dan `#A8442F`. Low mayoritas berasal dari `token.hardcoded-color` (warna literal memang disengaja untuk keandalan HTML export) dan `radius.off-scale` (pill 9999 sesuai `design.md`).

Setelah revisi visual: 375 node diberi bayangan ganda neumorphism (350 di `Prototype`, 25 di `Design System`), surface disamakan dengan kanvas `#FAF1E8`, field/search memakai shadow inset, 41 ikon geometris dan 51 glyph teks (`← › × ✓ − + !`) diganti line icon vector, chip row dirapikan agar tidak meluber, dan 23 judul display dibesarkan ke 36px. Satu foto pancake dari `app.jpeg` di-embed (images: 1). Wiring terbaru 193 interaksi, 50 frame, 0 tautan rusak, dan 3 flow. Aset sementara dihapus setelah image masuk ke `.figcraft`.
- Jangan menulis ulang `.figcraft` dengan tangan. Semua perubahan lewat command.

## 12. Urutan build & definition of done

| # | Batch | Selesai jika |
|---|---|---|
| 1 | `Design System` | Variable warna lengkap, master komponen + state, contoh tipografi, frame tidak lebih dari 4 |
| 2 | Akun & masuk | 8 frame + wiring internal benar |
| 3 | Dapur / Stok | 11 frame + overlay berfungsi, perkiraan berat tampil |
| 4 | Resep | 7 frame + skor dan alasan terlihat |
| 5 | Rencana / Planner | 17 frame + simulasi kumulatif terbaca |
| 6 | Profil | 6 frame + tab bar lengkap |
| 7 | Wiring & flow | semua elemen klik punya interaksi + 3 flow (`Onboarding & akun`, `Core loop`, `Edge & error`) |
| 8 | Verifikasi | render semua frame, audit terdokumentasi, HTML prototype 49 frame bisa diklik |
| 9 | `Catatan` | keputusan akhir + pemetaan user story tertulis |

Setiap batch dirender dulu sebelum batch berikutnya. Kalau proporsi atau warna melenceng, perbaiki sebelum lanjut.

## 13. Definition of done prototype

- 47 frame hadir, nama tanpa numbering.
- Semua frame 390×844 dengan inset 24px dan tab bar di hub (`Beranda · Resep · Rencana · Profil`).
- Lima page hadir: `Prototype` (47 frame), `Cover`, `Design System`, `Icon`, `Catatan`.
- Satu aksi kuning per layar; terracotta hanya untuk peringatan.
- Nilai asli + perkiraan berat muncul berdampingan di `Detail bahan`, `Tambah bahan`, `Ubah bahan`.
- Simulasi planner menunjukkan sisa stok per hari, bukan stok awal.
- Rencana ditolak memberi dua alternatif konkret.
- Tombol "sudah dimasak" tidak bisa memotong stok dua kali.
- Prototype HTML bisa diklik dari Splash sampai Keluar; setiap elemen yang terlihat seperti tombol, chip, tab, atau baris memiliki wiring; tidak ada tautan ke frame yang dihapus; enam fitur tambahan punya jalur klik sendiri.

## 14. Keputusan (sudah diputuskan 2026-12-20, diperbarui 2026-12-26)

User menyetujui default yang diusulkan. Build mengikuti keputusan ini:

1. **Lupa kata sandi** — keputusan lama dibatalkan: link ditambahkan di `Masuk`, frame `Lupa kata sandi` dan toast `Tautan terkirim` tersedia.
2. **Cari resep** — pencarian resep dilakukan inline di `Resep` tanpa pindah layar; lihat pembatalan frame `Resep — cari` di §14.34.
3. **Riwayat masak** — frame `Riwayat masak` ditambahkan berisi tiga catatan; `Sudah ditandai → Lihat riwayat` menuju ke sana.
4. **Stok & satuan / Akun & keamanan** — `Akun & keamanan` kini menuju `Ubah profil`; `Stok & satuan` tetap ke `Tentang normalisasi`.
5. **Date picker** — cukup segmented `Hari ini | Kemarin | Pilih tanggal` di sheet; tidak ada sub-sheet tersendiri.
6. **Foto** — sebagian besar media tetap placeholder kreatif (blok hangat + ikon bahan). Satu foto pancake di-crop dari `app.jpeg` dan di-embed untuk kartu unggulan `Resep`, `Detail resep — kurang satu bahan`, dan contoh kartu di `Design System`. Aset sementara sudah dihapus.
7. **Kalori** — fitur kalori/gizi dihapus dari prototype, PRD, spec, dan design system.
8. **Kontrol** — tombol back memakai panah polos; semua bulatan kuning dan FAB plus dihapus; overlay memakai latar terang; kata "katalog" diganti "resep"; teks meta waktu masak dihapus; panah menu Profil menghadap kanan; semua alur disinkronkan.
9. **Satuan bahan** — input utama memakai satuan wajar di dapur (`butir`, `buah`, `iket`, `potong`, `genggam`, `sendok`). Gram/kg hanya perkiraan opsional di belakang layar untuk perhitungan; contoh `1 iket ≈ 100 g`, `3 buah ≈ 300 g`. Tampilan stok, detail bahan, dan sheet tambah/ubah memakai satuan wajar.
10. **Hapus rencana** — tersedia dari `Rencana`; tidak memotong stok dan tidak menghapus riwayat masak.
11. **Batalkan catatan masak** — tersedia per baris di `Riwayat masak`; stok dikembalikan sekali dan idempoten.
12. ~~**Stok habis**~~ — dibatalkan 26 Des 2026 oleh §14.35; `Stok kosong` tetap untuk akun baru.
13. ~~**Pengingat kedaluwarsa**~~ — dibatalkan 23 Des 2026 oleh §14.32 (estimasi kedaluwarsa dihapus).
14. **Chrome perangkat** — status bar (jam/sinyal/baterai) dan home indicator (garis bawah) tidak digambar di frame mana pun; disediakan perangkat saat di-run. Layer terkait sudah dihapus dari FigCraft.
15. **Field akun** — email dan kata sandi pada `Masuk`/`Daftar`/`Lupa kata sandi` hanya contoh: field dikosongkan dan contoh ditampilkan sebagai placeholder.
16. **Bahan & resep sementara** — foto, resep, dan bahan adalah data contoh; fitur tetap dipakai. Bahan inti saja (kangkung, cabe, bawang putih, dll.), bahan dasar seperti garam tidak dipakai. Setiap resep punya foto sendiri dan langkah masak di `Detail resep`.
17. **Normalisasi nama** — alias seperti `baput` dikenali sebagai `Bawang putih`; berlaku untuk semua bahan yang punya nama pendek/nama lain.
18. **Simpan dihapus, favorit tetap** — tombol Simpan/bookmark dihapus dari semua layer karena sudah ada rencana harian; hati/favorit tetap berfungsi dan punya daftar di layar mobile `Resep favorit`.
19. **Kategori makan dihapus** — chip `Sarapan`, `Makan siang`, `Makan malam`, `Dessert` dihapus. Fokus aplikasi adalah memasak dengan bahan seadanya untuk anak kos dan rumah tangga, bukan mencari resep lengkap berdasar kategori.
20. **Filter & status stok belum diputuskan** — chip filter di search dan chip status stok di baris stok tetap dihapus; status stok kini hanya habis/tersedia.
21. **Pengingat rencana harian** — banner `Hari ini kamu ada jadwal masak. Jangan lupa masak, ya!` tampil di `Rencana`. Semua tombol wajib bisa diklik dengan tujuan jelas.
22. **Favorit = Opsi B (22 Des)** — hati per akun (boolean `favorit`, 1 akun 1 hati, bisa dibatalkan). **Jumlah favorit global menentukan resep unggulan** (kartu unggulan + seksi `Resep unggulan`, helper `Paling banyak disukai`), **tanpa menggeser urutan `Rekomendasi`** yang tetap deterministik dari stok. Frame `Resep favorit` ditambahkan di prototype.
23. **Planner tetap di MVP (22 Des)** — PRD dipertahankan; rencana 3/5/7 hari tetap masuk MVP dan dikerjakan belakangan setelah stok, rekomendasi, dan favorit.
24. **Wallpaper Splash (23 Des)** — ilustrasi panci yang kabur diganti foto nasi goreng dari Unsplash (bukan AI-generate), penuh 390×844 dengan scrim krem di bawah; layout judul/tombol diturunkan ke y≈564/676. Hanya `Splash` yang memakai wallpaper; layar lain tetap kanvas krem polos.
25. **Sambutan & rekomendasi (23 Des)**: `Beranda` menyapa `Halo, {nama}.` satu baris dan menampilkan section `Masak hari ini` berisi 2–3 baris resep yang 100% bisa dimasak dari stok (urutan deterministik yang sama dengan `Rekomendasi`) plus `Lihat semua ›`. Tidak memakai carousel karena hanya satu kartu terlihat dan butuh swipe; daftar baris lebih mudah dipindai. Baris tidak memuat resep yang kurang bahan; bila belum ada yang cocok tampil ajakan tambah bahan, bila stok kosong tampil state `Dapur masih kosong`.
26. **Pemisahan `Beranda` dan `Dapur` (23 Des)** — tab bar tetap 4 item: `Beranda · Resep · Rencana · Profil`. `Beranda` adalah layar pertama setelah login / tiap buka aplikasi, berisi sambutan, daftar rekomendasi `Masak hari ini`, dan ringkasan `Sisa stokmu` (3 baris pertama + `Lihat semua stok ›`). `Dapur` bukan tab melainkan halaman tersendiri (`Stok`) yang dibuka dari `Beranda`, berisi daftar lengkap seluruh stok tanpa limit, search, dan `Tambah bahan`. Tidak ada endpoint/perubahan skema baru; backend tetap menyajikan stok dan rekomendasi deterministik yang sama.
27. **Cari stok inline, katalog global saat tambah bahan (23 Des)** — field cari di `Stok` langsung bisa diketik dan memfilter daftar stok milik akun ini (dengan normalisasi alias), tanpa pindah ke `Stok — cari bahan`. Pencarian katalog global hanya ada di sheet `Tambah bahan`.
28. **Drawer reusable (23 Des)** — `Tambah bahan` dan `Tambah bahan pribadi` tidak lagi route/sheet penuh, melainkan dibuka sebagai drawer (`showModalBottomSheet` + komponen `BottomDrawer` di `mobile/lib/ui/design/drawer.dart`) di atas layar saat ini, dengan helper `showBottomDrawer`. Drawer dipakai berulang untuk form cepat; route lama `Tambah bahan`/`Tambah bahan pribadi` dihapus.
29. **Select, bukan button group (23 Des)** — pilihan bahan diambil dari seluruh katalog lewat select (`SelectBox`, `mobile/lib/ui/design/select.dart`) dan satuan memakai select (satuan default bahan + `gram`), agar hemat tempat dan tetap nyaman saat stok banyak.
30. **Urutan sisa stok (23 Des)** — daftar stok bisa diurutkan `Urutan tersimpan` (default), `Sisa tersedikit dulu` (ASC), atau `Sisa terbanyak dulu` (DESC) lewat menu kecil di dalam search field, bukan select terpisah. Perbandingan memakai satuan dasar (gram/ml) agar satuan berbeda tetap sebanding.
31. ~~**Tanggal beli**~~ — dibatalkan 23 Des 2026 oleh §14.32.
32. **Estimasi kedaluwarsa dihapus (23 Des)** — pengguna menilai sendiri kapan bahan layak dipakai dan estimasi otomatis tidak bisa dijamin akurat. Dihapus dari UI, ranking, API, dan DB: `ingredients.shelf_life_days`, `pantry_items.purchased_at/exact_expiry`, `cooked_log_items.purchased_at/exact_expiry`, tabel `user_preferences`, endpoint `/users/me/preferences`, frame `Stok — segera dipakai` dan `Pengingat kedaluwarsa`, serta date picker di drawer tambah bahan. Skor resep kini murni rasio bahan tersedia. Migrasi: `9c1e4b8a7d2f`.
33. **Resep = katalog lengkap, bukan rekomendasi stok (23 Des)** — section `Resep unggulan` di halaman `Resep` diganti daftar `Semua resep` (seluruh katalog dengan meta porsi/favorit dan heart, bisa diurutkan `Paling disukai ›`), karena versi lamanya menduplikasi rekomendasi stok sambil memakai label favorit global yang salah. Ranking stok tetap di `Beranda` (ringkas) dan `Rekomendasi` (lengkap). Tidak ada carousel di layar mana pun.
34. **Cari resep inline, nama resep saja (26 Des)** — frame `Resep — cari` dibatalkan; search field di `Resep` diketik langsung dan memfilter daftar `Semua resep` (= seluruh katalog resep mock, satu daftar tanpa katalog tersembunyi) berdasarkan **nama resep saja** (bukan nama bahan), tanpa pindah layar. Saat query aktif, kartu unggulan dan link favorit disembunyikan; judul section menjadi `Hasil pencarian`. Aturan nama saja juga berlaku untuk picker `Pilih resep` di planner.
35. **Fitur `Lihat bahan habis` dihapus (26 Des)** — link `Lihat bahan habis (N) ›` di `Stok`, route `Stok — habis`, getter `outOfStock`/`outOfStockLabel`, serta PRD user story 20 dan spec story 43 dihapus. Stok dengan jumlah 0 tetap tersaring dari `activePantry` tetapi tidak punya tampilan khusus. Tidak ada perubahan endpoint atau skema.
36. **Audit UX Flutter & penyelarasan (27 Des)** — hasil `$impeccable critique` (28/40) ditindaklanjuti di implementasi Flutter: layout responsif menggantikan frame tetap 390×844 (390×844 tetap jadi acuan desain), field contoh pada drawer tambah bahan dikosongkan, toast stok tidak lagi memakai data hardcode, menu `Profil` duplikat dirapikan (`Kelola stok` → `Stok`), dua halaman detail resep disatukan menjadi `Detail resep`, search inline mendapat tombol hapus & aksi keluar saat kosong, serta route prototype mati (`Dapur masih kosong`, `Rekomendasi kosong`, `Stok — cari bahan`) dan test widget lama dibersihkan. Spesifikasi FigCraft di atas tetap dipertahankan sebagai arsip prototype.
37. **Pop-up aksi, Profil ramping, dan nama bahan kanonik (28 Des)** — seluruh tombol aksi (`Simpan`, `Tambah`, `Ubah`, `Hapus`, `Batal`, `Tandai & potong`, `Keluar`) membuka pop-up in-page (`BottomDrawer`/`ConfirmDialog`/`SuccessToast`) dan tetap berada di halaman yang sama setelah berhasil; 11 route `OverlayShell` dan route konfirmasi/empty mati dihapus dari `appRoutes`. `Profil` hanya berisi kartu akun → sheet `Ubah profil`, `Riwayat masak`, `Akun & keamanan`, `Tentang normalisasi`, `Keluar` (tanpa `Resep favorit`, `Kelola stok`, baris `Ubah profil` ganda, `Pengingat kedaluwarsa`). Nama bahan dikenali lewat kunci kanonik (huruf kecil tanpa spasi + alias): `Madu`, `madu`, `M adu` satu bahan; satuan tanpa konversi seperti `botol` dipertahankan apa adanya (tidak diubah ke liter) dan stok multi-satuan dikelompokkan dalam satu kartu. FigCraft (`Profil` & `Catatan`) dan dokumentasi diselaraskan ke keputusan ini.
38. **Pencarian bahan, pop-up `Material` semi-transparan, dan pemisahan Rencana vs Draf (28 Des)** — `showAppPopup`, `SheetScaffold`, `ConfirmDialog`, `SuccessToast`, dan `showBottomDrawer` memakai wrapper `Material` dan scrim hangat semi-transparan (`cInk` 24%) agar tidak terjadi error `No Material widget found` maupun tampilan seperti berpindah halaman. Drawer `Tambah bahan` mendukung pencarian katalog inline dan satuan konversi dari server (`available_units`). `meal_plans.status` membedakan `active` (`Simpan rencana` → `Rencana tersimpan`) dan `draft` (`Simpan draf` → `Draf tersimpan`); tab `Rencana` memakai segmen `Aktif · Draf · Selesai` dan aksi `Hapus rencana` tidak tampil di tab `Selesai`. Seluruh aksi mutasi memakai guard anti klik ganda + `NeuButton.busy`, `loadDomain()` berjalan paralel, dan preview porsi di `Planner` di-debounce 350ms.

## 15. Changelog

- 2026-12-20: dokumen dibuat versi ringkas.
- 2026-12-20: ditulis ulang menjadi spesifikasi per layar — blok, konten nyata, komponen, wiring elemen-per-elemen, data contoh bersama, dan operasional FigCraft.
- 2026-12-20: MCP FigCraft aktif dan terverifikasi dengan `agent_folders` + `list_commands`. Path agent pada workspace ini = `C:\Users\Lenovo\Documents\ArtCraft\Agents\FigCraft`; `opencode.json` tidak disimpan di repo. Bagian operasional disesuaikan.
- 2026-12-20: build FigCraft selesai. Inventaris saat itu 42 frame (30 layar + 12 overlay). Enam keputusan terbuka diputuskan; `Resep — cari` dan `Riwayat masak` ditambahkan. wiring saat itu 161 interaksi, 3 flow, 4 page. `muted` → `#6F6556` dan `danger` → `#A8442F` demi kontras. Bagian operasional, DoD, dan changelog disesuaikan.
- 2026-12-20: revisi visual mengikuti koreksi `design.md` — neumorphism diterapkan ke 350 node (bayangan ganda + inset), ikon geometris diganti line icon vector, judul display 36px, dan foto pancake dari `app.jpeg` di-embed. Wiring tetap utuh.
- 2026-12-20: library ikon (54 komponen `Icon/*`) ditambahkan user di page `Page 5`. 89 ikon prototype diganti instance library, item tab pasif diberi opacity 0.55, dan wiring FAB plus dipulihkan setelah penggantian. Overlay dipindah ke kolom terpisah (x=3200) agar tidak menumpuk frame layar.
- 2026-12-20: revisi alur menyeluruh — kalori/gizi dihapus; overlay jadi layar terang dengan konfirmasi tetap; tombol back panah polos; bulatan kuning dan FAB plus dihapus; stepper dirapikan; meta waktu masak dihapus; "katalog" → "resep"; panah Profil kanan; tambah `Ubah resep` dan `Ubah rencana`; keluar dari menu masak melalui `Selesai masak & keluar`; semua klik di-wire dan teks tidak penting dibuang.
- 2026-12-20: koreksi lanjutan — lingkaran ikon oranye/terracotta di banner, chip, dan dialog dihapus semua; judul header dipusatkan agar panah back tidak terkesan sebagai tombol "Masuk"/"Daftar"; jarak antar label, helper, dan field form diperlonggar.
- 2026-12-21: sinkronisasi spesifikasi dengan implementasi mobile — link `Lupa kata sandi?` aktif di `Masuk`; FAB plus dan dot indicator dihapus dari daftar komponen; tab `Resep` menuju `Resep`; `Akun & keamanan` menuju `Ubah profil`; satuan dapur dipakai apa adanya dengan berat gram sebagai perkiraan; jumlah frame per batch disesuaikan menjadi 8/11/7/17/6 (total 49).
- 2026-12-22: keputusan §14.14–18 — status bar & garis bawah dihapus dari semua frame FigCraft dan kode; field akun jadi placeholder; bahan inti tanpa garam; normalisasi alias nama; tiap resep punya foto & langkah masak; semua tombol diberi aksi. Catatan tebal ditulis di page `Catatan`.
- 2026-12-22: keputusan §14.18–21 — tombol Simpan/bookmark, kategori makan, chip filter/status stok, dan ikon filter dihapus dari UI & FigCraft; favorit tetap di `Resep favorit`; ditambahkan banner pengingat jadwal masak harian di `Rencana`; teks bahan disinkronkan ke kangkung.
- 2026-12-22: Tahap 1 penyelarasan prototype — variable `favorit`, 11 wiring hati (8 `Icon/Heart` + `Tombol favorit` di `Detail resep` + 2 hati di `Resep favorit`), frame `Resep favorit` (ke-50), perbaikan 3 tautan rusak di `Daftar belanja` + `Akun & keamanan` + kartu unggulan, pembersihan `15 mnt`/`Dot 2`/garam/bayam, dan takaran disamakan. Inventaris: 50 frame, 193 interaksi, 0 tautan rusak. Rencana & log: `docs/2026-12-22-prototype-flutter-alignment-plan.md`.
- 2026-12-23: `Splash` memakai wallpaper foto nasi goreng dari Unsplash + scrim krem; ilustrasi panci dihapus dari prototype, `design.md`/`flow.md`, dan `SplashIllustration` di Flutter. `ScreenSpec.wallpaper` ditambahkan; judul, tagline, tombol, dan link diturunkan.
- 2026-12-23: `Stok` disambut dengan `Halo, {nama}.` satu baris dan kartu media unggulan 3:2 ber-carousel (2–3 resep siap masak + `Lihat semua rekomendasi ›`), termasuk cabang belum ada resep cocok dan stok kosong; spesifikasi disinkronkan ke `flow.md` §8/§14.25.
- 2026-12-23: keputusan §14.26 — sambutan & carousel dipindah ke `Beranda` (tab pertama), sedangkan `Stok` kembali jadi halaman `Dapur` untuk stok lengkap tanpa limit; tab bar tetap 4 item; `authDestination`, tab bar, wiring, dan dokumentasi disinkronkan.
- 2026-12-23: keputusan §14.27 — pencarian di `Stok` diubah jadi inline (filter stok user + alias), tidak lagi membuka `Stok — cari bahan`; katalog global tetap di sheet `Tambah bahan`.
- 2026-12-23: keputusan §14.28–31 — `Tambah bahan`/`Tambah bahan pribadi` jadi drawer reusable (`BottomDrawer`) tanpa pindah layar, pilihan bahan/satuan memakai select (`SelectBox`), daftar stok bisa diurutkan sisa stok ASC/DESC, dan `Pilih tanggal` benar-benar membuka date picker.
- 2026-12-23: keputusan §14.33 — section `Resep unggulan` di `Resep` diganti daftar `Semua resep` karena versi lama menduplikasi `Beranda` dengan label yang salah; hero favorit global tetap, dan carousel Beranda diganti daftar baris karena hanya satu kartu terlihat per geser.
- 2026-12-23: keputusan §14.32 — estimasi kedaluwarsa dihapus menyeluruh (UI, ranking, API, kolom DB, `user_preferences`); frame `Stok — segera dipakai` dan `Pengingat kedaluwarsa` dihapus, `Pilih tanggal` ikut dihapus, dan skor rekomendasi menjadi rasio bahan murni.
- 2026-12-26: keputusan §14.34–35 — cari resep jadi inline di `Resep` (nama resep saja, dari daftar `Semua resep`, tanpa frame `Resep — cari`), dan fitur `Lihat bahan habis` / `Stok — habis` dihapus dari UI, ViewModel, PRD, dan spec.
- 2026-12-27: keputusan §14.36 — tindak lanjut audit UX Flutter: layout responsif, field & toast tanpa data contoh, menu Profil tanpa duplikat, satu halaman `Detail resep`, tombol hapus pencarian, kontrak loading/error domain, serta pembersihan route mati dan test widget.
- 2026-12-28: keputusan §14.37 — pop-up in-page untuk semua tombol aksi, Profil tanpa menu duplikat, pengenalan nama bahan kanonik (`Madu`/`madu`/`M adu`), satuan `botol` dipertahankan tanpa konversi ke liter, pengelompokan stok per bahan, dan sinkronisasi penuh Flutter + backend + FigCraft + dokumentasi.
- 2026-12-28: keputusan §14.38 — perbaikan wrapper `Material` & scrim semi-transparan di pop-up/drawer/toast, pencarian katalog inline + `available_units` di drawer `Tambah bahan`, pemisahan `Simpan rencana` vs `Simpan draf` (`meal_plans.status`), tab `Aktif · Draf · Selesai`, hapus menu per baris di `Planner`, guard anti double-click (`_runExclusive` + `NeuButton.busy`), dan sinkronisasi seluruh dokumentasi.
