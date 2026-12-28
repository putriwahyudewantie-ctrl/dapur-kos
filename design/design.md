# Dapur Kos — Design System

Status: acuan utama untuk seluruh UI aplikasi mobile. Diturunkan dari `design/references/app.jpeg`.
Rencana prototype, wiring, dan operasional FigCraft ada di `design/flow.md`.

Bahasa visual editorial lama ("Aboard", kertas hangat + cokelat + oranye) sudah tidak dipakai. Yang dipertahankan darinya hanya disiplin penulisan: kalimat pendek, jujur, tanpa hype.

## Overview

Dapur Kos adalah aplikasi masak yang berangkat dari stok bahan milik pengguna. Antarmukanya terasa seperti buku resep rumahan yang hangat: kertas krem mentega, sorotan kuning madu, kartu membulat lembut, foto makanan, dan tab bar mengambang. Judul serif membawa kehangatan; sans humanis yang membulat menjaga form, angka, dan label tetap jelas.

### Essentials

- Frame mobile **390×844**, inset samping **24px**, konten selebar **342px**. Status bar (jam/sinyal/baterai) dan home indicator (garis bawah) **tidak digambar** — disediakan perangkat saat di-run; menggambarnya akan dobel.
- Kanvas krem `#FAF1E8`. Permukaan kartu sedikit lebih terang `#FBF6EC`. Tidak ada gradient mesh; kedalaman dibangun dengan **neumorphism**: elemen timbul dari permukaan yang hampir sama warnanya memakai bayangan ganda — sorotan terang di kiri-atas dan bayangan hangat di kanan-bawah. Ini diambil langsung dari `app.jpeg` pada elemen yang tetap ada, tombol hati, search field, dan tab bar.
- Kuning madu `#F2C96B` adalah satu-satunya warna aksi. Maksimal satu elemen kuning solid per layar (tombol utama, chip aktif, atau tab aktif).
- Terracotta `#A8442F` khusus peringatan: hari "butuh restock", rencana ditolak, aksi hapus. Tidak untuk dekorasi.
- Judul besar serif dengan **satu kata** di-highlight kuning. Contoh: "Masak dari yang kamu *punya*."
- Kartu radius **24px**, media **20px**, chip **16px**, kontrol pil **9999px**.
- Foto makanan hangat, latar krem, cahaya lembut dari kiri. Thumbnail 1:1, kartu unggulan 3:2.
- Tab bar mengambang di bawah: `Beranda · Resep · Rencana · Profil`, item aktif berupa lingkaran kuning. `Beranda` memuat sambutan, carousel rekomendasi, dan ringkasan stok; halaman stok lengkap (`Dapur` / `Stok`) dibuka dari sana tanpa menambah tab.
- Label kecil uppercase hanya untuk eyebrow dan metadata, dengan tracking 0.12em.

## Warna

### Brand

| Nama | Nilai | Token | Peran |
|---|---|---|---|
| Kuning madu | `#F2C96B` | `--color-accent` | Aksi utama, chip/tab aktif, highlight kata di judul, tombol simpan |
| Kuning madu kuat | `#E9B84E` | `--color-accent-strong` | Hover/pressed aksi, garis progres |
| Kuning lembut | `#FBE7B6` | `--color-accent-soft` | Latar chip aktif sekunder, lingkaran ikon, badge |
| Tinta di atas madu | `#3B2C0E` | `--color-on-accent` | Teks dan ikon di atas kuning |

### Netral

| Nama | Nilai | Token | Peran |
|---|---|---|---|
| Tinta hangat | `#2B2620` | `--color-ink` | Judul, teks utama, ikon aktif |
| Tubuh | `#5F574B` | `--color-body` | Paragraf penjelas |
| Redup | `#6F6556` | `--color-muted` | Metadata, placeholder, caption — digelapkan dari `#8F8577` agar teks memenuhi kontras 4.5:1 di atas krem |
| Kanvas krem | `#FAF1E8` | `--color-canvas` | Latar layar |
| Permukaan kartu | `#FBF6EC` | `--color-surface` | Kartu, sheet, tab bar |
| Permukaan redup | `#F4EADE` | `--color-surface-muted` | Search field, track progres, segmented control |
| Hairline | `rgba(43,38,32,0.08)` | `--color-rule` | Garis pemisah dan border kartu |
| Scrim | `#F4EADE` | `--color-scrim` | Latar terang di belakang sheet/dialog |

### Status

| Nama | Nilai | Token | Peran |
|---|---|---|---|
| Segar | `#7E8B6F` | `--color-sage` | Bahan aman, hari tercukupi, tanda centang |
| Mendesak | `#E9B84E` | `--color-warn` | Peringatan ringan, mis. hari yang mendekati kekurangan stok |
| Butuh restock / hapus | `#A8442F` | `--color-danger` | Hari tidak tercukupi, rencana ditolak, aksi hapus — versi gelap dari `#C0553B` agar teks helper memenuhi kontras |
| Latar peringatan | `#F7E3DC` | `--color-danger-soft` | Banner dan chip peringatan |

Aturan pemakaian: satu aksi kuning per layar; terracotta hanya untuk peringatan; jangan memutihkan seluruh teks ke hitam pekat (`#000`) atau mendinginkan abu-abu menjadi slate.

Pengecualian kontras: sorotan kuning `#F2C96B` di atas krem `#FAF1E8` dan chip peringatan `#E9B84E` di atas `#FBE7B6` sengaja dipertahankan karena merupakan ciri visual `app.jpeg`. `design.audit` akan menandai keduanya sebagai `color.contrast` high; ini keputusan desain, bukan bug. Warna teks lain sudah disesuaikan agar lolos.

## Tipografi

Font:

- **Display serif** — target `Fraunces` (atau `Recoleta`). Di prototype gunakan **Georgia** sebagai fallback yang tersedia.
- **Sans UI** — target `Plus Jakarta Sans` (atau `Nunito` untuk kesan lebih membulat). Di prototype gunakan **Figtree** (font bawaan FigCraft), fallback `Segoe UI`.

| Resep | Font | Weight | Size / line | Tracking | Pemakaian |
|---|---|---|---|---|---|
| display | serif | 400 | 32 / 1.08 | -0.02em | Sapaan utama di beranda, satu kata di-highlight kuning |
| heading | serif | 400 | 22 / 1.15 | -0.015em | Judul section ("Resep populer", "Stok dapur") |
| card-title | serif | 400 | 18 / 1.2 | -0.01em | Judul resep di kartu unggulan |
| row-title | serif | 400 | 16.5 / 1.25 | -0.01em | Judul baris daftar |
| stat | serif | 400 | 28 / 1 | -0.02em | Jumlah bahan, angka tanggal |
| lead | sans | 400 | 15 / 1.5 | normal | Paragraf pembuka, deskripsi |
| body | sans | 400 | 14 / 1.5 | normal | Teks isi, penjelasan |
| button | sans | 600 | 14 / 1.4 | normal | Label tombol |
| label | sans | 500 | 12 / 1.4 | normal | Label field, chip, tab |
| metadata | sans | 500 | 11.5 / 1.4 | normal | Tanggal, jumlah porsi |
| eyebrow | sans | 700 | 10.5 / 1.4 | 0.12em, uppercase | Label section kecil |

Catatan: jangan memakai sans geometris tebal sebagai judul utama; judul tetap serif. Jangan menebalkan serif melebihi weight 500. Untuk angka di kartu ringkasan pakai serif `stat`, bukan sans.

## Layout

**Kepadatan:** lapang di antara kartu, rapat di dalam kartu. Jarak antar kartu 16px, antar section 32px.

### Spacing

| Nilai | Pemakaian |
|---|---|
| 4 | Jarak ikon ke teks kecil, padding di dalam chip |
| 8 | Stack metadata, jarak item tab |
| 12 | Jarak label ke field, jarak antar chip |
| 16 | Gap antar kartu, padding kartu daftar |
| 20 | Padding kartu unggulan, gap di dalam baris |
| 24 | Inset samping layar, padding sheet, jarak section ke konten |
| 32 | Jarak antar section |
| 40 | Atas konten setelah header |
| 48 | Tinggi kontrol utama (tombol, search) |
| 56 | Ruang bawah sebelum tab bar |

### Struktur layar

- Header layar: judul serif + aksi kanan (ikon bulat), tinggi 76px diukur dari tepi atas frame.
- Konten: satu kolom penuh, boleh ada baris chip yang di-scroll horizontal.
- Tab bar mengambang: inset 16px dari kiri/kanan dan 12px dari bawah, tinggi 68px, radius 32px.
- Sheet: menempel bawah, radius atas 28px, tinggi maksimal 86% layar, handle 36×4px di tengah atas.
- Dialog: lebar maksimal 320px, radius 24px, dua tombol di baris bawah.

### Grid prototype (kanvas FigCraft)

Frame 390×844 disusun dalam grid per section, jarak antar frame 120px horizontal dan 160px vertikal. Overlay dikumpulkan di kolom terpisah di kanan kanvas (x=3200), bertumpuk vertikal tiap 1004px, supaya tidak menutupi frame layar mana pun.

## Corner radius

| Elemen | Radius |
|---|---|
| Kartu, dialog | 24px |
| Media, thumbnail besar | 20px |
| Field kecil | 16px |
| Tombol, search, tab bar, badge | 9999px (pil) |
| Sheet | 28px di sudut atas |
| Tab bar mengambang | 32px |

## Permukaan & kedalaman

| Nama | Nilai | Pemakaian |
|---|---|---|
| Kartu timbul | `8px 8px 18px rgba(120,96,62,0.16), -8px -8px 18px rgba(255,255,255,0.85)` | Kartu resep, kartu stok |
| Kontrol timbul | `5px 5px 12px rgba(120,96,62,0.18), -5px -5px 12px rgba(255,255,255,0.9)` | Tombol ikon bulat, hati, segmented |
| Ditekan / inset | `inset 4px 4px 10px rgba(120,96,62,0.18), inset -4px -4px 10px rgba(255,255,255,0.9)` | Search field aktif, track segmented |
| Tab bar mengambang | `10px 12px 28px rgba(120,96,62,0.22), -6px -6px 18px rgba(255,255,255,0.7)` | Tab bar |
| Sheet | `0 -20px 60px -30px rgba(27,8,8,0.35)` | Bottom sheet |
| Scrim | `#F4EADE` | Latar terang di belakang sheet/dialog |

Desain ini memakai **neumorphism**. Kedalaman bukan berasal dari perbedaan warna surface atau hairline, melainkan dari bayangan ganda di atas kertas krem yang sama warnanya. Hairline 1px hanya untuk field input dan batas halus. Shadow hitam pekat dan neumorphism gelap tidak dipakai — permukaannya selalu terang. Foto tetap menjadi salah satu sumber kedalaman, bukan pengganti bayangan.

## Komponen

- **Tombol utama** — pil, tinggi 48, padding 0 20, fill `accent`, teks `on-accent` weight 600. State: hover `accent-strong`, pressed `scale(0.98)`, disabled/busy opacity 50% (spinner kecil saat `busy`).
- **Tombol sekunder** — pil, tinggi 44, fill `surface`, bayangan ganda kontrol timbul, teks `ink`. Dipakai untuk "Nanti" / aksi pendamping.
- **Tombol ikon bulat** — 44px, fill `surface`, ikon outline 20px. Contoh: back, tutup, filter. Tidak ada tombol bulat kuning; satu-satunya lingkaran aksen adalah tab aktif.
- **Search field** — tinggi 48, pil, fill `surface-muted`, bayangan inset (ditekan ke permukaan), ikon kiri 20px, placeholder `muted` 14px. Tidak ada ikon filter di kanan.
- **Chip kategori** — **dihapus** dari UI; fokus aplikasi adalah memasak dari bahan seadanya, bukan kategori makan atau filter stok.
- **Kartu media unggulan** — lebar penuh, padding 8, radius 24, fill `surface`. Foto 3:2 radius 20 (sementara; tiap resep punya foto sendiri). Di bawah foto: judul serif 18px tanpa baris meta waktu dan tanpa bookmark. Lingkaran kuning dekoratif dan dot indicator dihapus.
- **Kartu baris daftar** — tinggi 84, radius 20, fill `surface`, padding 12. Thumbnail 64×64 radius 14, judul row-title, meta 11.5 dengan ikon 14px, tombol hati 40px di kanan.
- **Baris stok** — seperti kartu baris, hanya nama + jumlah dan satuan. Chip status `Segera`/`Aman` **dihapus** karena konsep status stok masih dipikirkan. Bahan dengan ejaan atau spasi berbeda (`Madu`, `madu`, `M adu`) dikelompokkan dalam satu kartu; tiap satuan asli (mis. `7 mililiter` dan `3 botol`) tetap tampil berdampingan dengan hasil normalisasinya, tanpa mengubah satuan tanpa konversi ke satuan lain.
- **Tab bar** — mengambang, tinggi 68, radius 32, fill `surface`, bayangan ganda. Empat item; item aktif: lingkaran 40px `accent` + label 11px; item pasif: ikon outline + label `muted`.
- **FAB chef** — 56px bulat, fill `surface`, bayangan ganda kontrol timbul, ikon chef-hat 24px. Hanya di layar hub.
- **FAB plus** — dihapus. Menambah bahan memakai tombol utama atau FAB chef.
- **Field form** — label 12px di atas, kotak tinggi 52 radius 16 fill `surface` hairline, teks 14. Helper text 12px `muted` di bawah. Fokus: ring 2px `accent`.
- **Segmented control** — tinggi 44, pil, fill `surface-muted`, segmen aktif pil `accent`.
- **Stepper porsi** — pil, ikon − dan + 32px sejajar tanpa latar lingkaran kuning, angka di tengah.
- **Bottom sheet** — lihat Layout. Header: judul serif 20px + tombol tutup bulat.
- **Dialog** — judul serif 20px, body 14px, dua tombol.
- **Banner peringatan** — radius 16, fill `danger-soft`, ikon `danger`, teks 12.5, aksi teks.
- **Toast** — pil tinta gelap di atas tab bar, teks krem 13px, durasi 2.5 detik.
- **Empty state** — lingkaran ilustrasi 120px `accent-soft`, judul serif 20px, body 14px, tombol utama.
- **Progress** — track 6px `surface-muted`, fill `accent`.
- **Kartu hari planner** — radius 24, fill `surface`, header hari/tanggal + sisa stok, daftar menu mini, chip `Butuh restock` bila kurang.

## Ikon & imagery

- Ikon outline membulat, stroke 1.75px, ukuran 20/24px. Set bergaya Lucide: `cooking-pot`, `book-open`, `calendar-days`, `user-round`, `search`, `sliders-horizontal`, `bookmark`, `heart`, `clock`, `flame`, `chef-hat`, `arrow-left`, `plus`, `minus`, `check`, `alert-triangle`, `shopping-basket`, `leaf`.
- Ikon aktif boleh terisi penuh; ikon pasif selalu outline.
- Fotografi makanan: hangat, natural, piring keramik krem, latar kayu terang atau kain linen, cahaya jendela lembut. Hindari foto stok gelap atau glossy.
- Wallpaper `Splash`: satu foto nasi goreng penuh 390×844 (`https://images.unsplash.com/photo-1603133872878-684f208fb84b`, Unsplash License; salinan lokal `mobile/assets/images/splash_wallpaper.jpg`), memudar lewat scrim linear ke krem `#FAF1E8` mulai y≈300 dan penuh di y≈560 agar judul & tombol tetap memakai token warna `design.md`. Pengecualian satu-satunya dari kanvas krem polos; layar lain tidak memakai wallpaper. Ilustrasi panci tidak dipakai lagi.
- Thumbnail bahan: potongan sayur/bumbu di talenan kayu, 1:1.
- Daun dekoratif di tepi layar boleh ada, opacity maksimal 12%, tidak pernah menutupi teks atau tombol.
- Kalau foto tidak tersedia, pakai blok warna hangat dengan ikon bahan outline — bukan blob abstrak.

## Motion

- Durasi standar 240ms, easing `cubic-bezier(0.2, 0.7, 0.2, 1)`.
- Tekan kartu/tombol: `scale(0.98)` 120ms.
- Sheet naik/turun: 320ms, easing yang sama; scrim fade 200ms.
- Pindah tab: 200ms cross-fade konten, tab aktif bergerak dengan 260ms.
- Toggle hati (favorit): 180ms.

- **Pengingat rencana harian** — banner `sage` di `Rencana`: `Hari ini kamu ada jadwal masak. Jangan lupa masak, ya!`
- Hormati reduced motion: hilangkan slide, sisakan fade.

## Writing

Nada: hangat, jujur, ringkas, seperti teman yang paham dapur kos. Bahasa Indonesia sehari-hari, tanpa jargon pemasaran.

- Gunakan "kamu" untuk pengguna, "kami" untuk pembuat.
- Judul 3–8 kata. Contoh: "Masak dari yang kamu punya", "Stok aman, rencana jalan".
- Jelaskan keputusan sulit, bukan hanya kecepatan.
- Kata yang dipakai: stok, rencana, hemat, segar, ternormalisasi, cukup, restock.
- Hindari: revolusioner, mulus tanpa batas, ekosistem menyeluruh, sihir, 10x.
- Satuan dapur dipakai apa adanya (`butir`, `buah`, `iket`, `potong`, `genggam`, `sendok`); gram/kg hanya perkiraan opsional di belakang layar dan ditampilkan di samping nilai asli.

Contoh microcopy:

- Empty stok: "Dapur masih kosong. Tambahkan bahan pertamamu, nanti kami carikan resep yang cocok."
- Hint satuan: "3 buah tomat ≈ 300 g (perkiraan) · pakai satuan yang kamu lihat di dapur"
- Butuh restock: "Hari ini kurang 2 bahan. Lihat daftar belanja."
- Rencana ditolak: "Rencana 7 hari ini butuh lebih banyak stok daripada yang ada. Coba 3 hari dulu, atau lihat daftar belanja."
- Sudah masak: "Stok sudah dipotong sesuai porsi. Bisa dibatalkan dari riwayat."

## Do's & Don'ts

### Do

- Selalu mulai layar dari frame 390×844 dengan inset 24px.
- Bangun kedalaman dengan bayangan ganda neumorphism, bukan dengan mengubah warna surface.
- Pertahankan satu aksi kuning utama per layar.
- Gunakan serif untuk judul dan angka besar; sans untuk UI, form, dan label.
- Beri jarak lega antar section; rapatkan hanya di dalam kartu.
- Tampilkan foto makanan bila ada; kartu tanpa foto tetap harus terasa lengkap.
- Selalu tampilkan nilai asli + hasil normalisasi berdampingan.
- Tandai hari yang tidak tercukupi dengan terracotta dan daftar bahan kurang.

### Don't

- Jangan memakai lebih dari satu warna aksen solid di satu layar.
- Jangan memakai titik/nomor urut di nama layar prototype ("01 Stok" dilarang; cukup "Stok").
- Jangan memakai shadow hitam pekat atau bayangan satu arah yang membuat kartu tampak kotor; pakai bayangan hangat ganda.
- Jangan membuat tab bar transparan yang tenggelam di atas konten.
- Jangan menaruh teks di atas foto tanpa scrim.
- Jangan memakai terracotta untuk tombol aksi biasa.
- Jangan memadatkan seluruh form stok ke satu layar tanpa hierarki.
- Jangan menampilkan tanggal beli, tanggal pasti, atau estimasi kedaluwarsa; fitur itu sudah dihapus (23 Des 2026).

## Changelog

- 2026-12-20: bahasa visual diganti mengikuti `design/references/app.jpeg`; referensi plant-app dihapus. Rencana prototype, wiring, dan operasional FigCraft dipindah ke `design/flow.md`.
- 2026-12-20: `muted` dan `danger` digelapkan (`#6F6556`, `#A8442F`) setelah audit kontras; pengecualian untuk sorotan kuning dan chip peringatan didokumentasikan.
- 2026-12-20: bahasa visual dikoreksi — desain ini memakai **neumorphism**, sesuai `app.jpeg`. Larangan lama terhadap neumorphism dihapus; spesifikasi bayangan ganda, kontrol timbul, dan state inset ditambahkan.
- 2026-12-20: revisi alur — overlay memakai latar terang, tombol back tanpa lingkaran, bulatan kuning/FAB plus dihapus, baris meta waktu masak dan fitur kalori dihapus, teks "katalog" diganti "resep", panah Profil menghadap kanan, font dirapikan.
- 2026-12-21: komponen baru — dialog konfirmasi dua tombol untuk hapus rencana/undo catatan, baris aksi "Batalkan" pada riwayat, field profil, segmented aktif/nonaktif, dan toast teks. Semua memakai latar terang dan satu aksi kuning per layar.
- 2026-12-21: microcopy satuan diselaraskan dengan kode mobile — satuan dapur dipakai apa adanya, berat gram hanya perkiraan opsional yang ditampilkan di samping nilai asli.
- 2026-12-22: status bar & home indicator dihapus (disiagakan perangkat); field akun jadi placeholder; tiap resep punya foto sementara + langkah masak; normalisasi alias nama; hati/favorit tetap interaktif.
- 2026-12-22: hati/favorit di-wire di prototype (`variable favorit`), frame `Resep favorit` ditambahkan, dan kartu/seksi `Resep unggulan` menjadi hasil jumlah favorit global (Opsi B).
- 2026-12-22: tombol Simpan/bookmark, kategori makan, chip filter/status stok, dan ikon filter dihapus; banner pengingat jadwal masak harian ditambahkan di `Rencana`.
- 2026-12-23: estimasi kedaluwarsa dihapus dari copy dan komponen; `warn` tidak lagi dipakai untuk status bahan.
- 2026-12-28: semua tombol aksi (`Simpan`, `Tambah`, `Ubah`, `Hapus`, `Batal`) memakai pop-up in-page (`BottomDrawer`, `ConfirmDialog`, `SuccessToast`) dengan wrapper `Material` dan scrim hangat semi-transparan (`cInk` 24%) agar halaman induk tetap terlihat; `NeuButton` mendukung state `busy`/disabled anti klik ganda; `Profil` dirampingkan tanpa menu duplikat; kartu stok mengelompokkan nama kanonik dan mempertahankan satuan asli tanpa konversi paksa.
