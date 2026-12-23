# Dapur Kos — Mobile

Aplikasi Flutter yang mengikuti prototype `design/dapur-kos.figcraft` (50 frame, 193 interaksi).
Struktur kode memakai **MVVM** tanpa paket state management tambahan.

## Struktur

```
lib/
├── main.dart                  entry point
├── app.dart                   MaterialApp + AppScope (ViewModel injection)
├── core/theme.dart            token warna/tipografi dari design/design.md
├── data/
│   ├── models.dart            Model: PantryItem, Recipe, MealPlan, CookedLog, UserProfile, Reminder
│   ├── repository.dart        Repository mock untuk domain non-auth (data contoh flow.md §6–§7)
│   └── auth_repository.dart   API auth dengan Dio dan token di secure storage
├── viewmodels/
│   └── app_viewmodel.dart     ViewModel: ChangeNotifier + aksi (login, CRUD stok, undo, dll.)
└── ui/
    ├── common.dart            barrel design system (ekspor ui/design/*)
    ├── screen_spec.dart       kontrak satu layar = satu ScreenSpec
    ├── dapur_kos_screen.dart  View shell: header, body, tab bar
    ├── screens.dart           barrel + daftar route
    ├── drawers/               drawer form (tambah bahan, tambah bahan pribadi)
    └── screens/               layar per fitur (auth, home, pantry, recipes, planner, profile, saved)
```

- **Model** hanya data; tidak tahu widget.
- **ViewModel** satu-satunya yang mengubah repository; memberi `notifyListeners()`.
- **View** membaca state lewat `AppScope.of(context)` dan `ListenableBuilder`, lalu memanggil aksi ViewModel.

Ukuran file dijaga ±100–260 baris agar mudah dibaca.

## Menjalankan

```bash
flutter pub get
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

URL API default adalah `http://10.0.2.2:8000` untuk Android Emulator. Untuk perangkat fisik, ganti dengan alamat LAN komputer yang menjalankan server. Android debug mengizinkan HTTP lokal; gunakan HTTPS untuk server yang diakses dari build release.

Autentikasi memakai endpoint server `/auth/*`. Login memakai email/password atau Google OAuth. OTP hanya memverifikasi email saat registrasi atau saat pengguna belum terverifikasi. Lupa password mengirim tautan sekali pakai yang membuka form password baru di app. Deep link reset password dan callback Google memakai skema `dapurkos://auth`. Google OAuth memerlukan konfigurasi `GOOGLE_*` di server; pengiriman email memerlukan backend email yang dikonfigurasi. Katalog dan fitur domain mobile masih memakai repository mock.

Dependensi Flutter mencakup Dio, `flutter_secure_storage`, `app_links`, dan `url_launcher`; state management tetap memakai `ChangeNotifier` bawaan Flutter.

## Keselarasan desain

Nama route persis mengikuti nama frame prototype (tanpa numbering), ditambah `Beranda` (`ui/screens/home.dart`).
Tab bar 4 item: `Beranda · Resep · Rencana · Profil`; `Dapur` (`Stok`) dibuka dari `Beranda` lewat `Lihat semua stok ›`.
Token warna, copy, dan alur klik disamakan dengan `design/flow.md`. Perubahan prototype harus diikuti oleh
perubahan `ScreenSpec` dan, bila ada state baru, oleh Model + ViewModel.
