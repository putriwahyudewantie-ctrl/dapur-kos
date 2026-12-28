# Dapur Kos — Mobile

Aplikasi Flutter yang mengikuti desain `design/dapur-kos.figcraft` dan `design/design.md`.
Struktur kode memakai **MVVM** tanpa paket state management tambahan.

## Struktur

```
lib/
├── main.dart                  entry point
├── app.dart                   MaterialApp + AppScope + global toast overlay
├── core/theme.dart            token warna/tipografi dari design/design.md
├── utils/format.dart          format jumlah, tanggal, dan meta resep
├── data/
│   ├── api_client.dart        Dio bersama, interceptor bearer, parser AppError
│   ├── auth_repository.dart   API auth dengan token di flutter_secure_storage
│   ├── domain_repository.dart Abstraksi + HTTP repository domain FastAPI
│   ├── models.dart            barrel model DTO
│   └── models/
│       ├── requests.dart      payload request snake_case
│       └── responses.dart     DTO response (Ingredient, PantryItem, Recipe, MealPlan, CookedLog, Profile)
├── viewmodels/
│   ├── app_viewmodel.dart     ChangeNotifier + guard aksi anti double-click
│   └── scope.dart             InheritedNotifier AppScope
└── ui/
    ├── common.dart            barrel design system (ekspor ui/design/*)
    ├── routes.dart            daftar route aktif
    ├── screen_shell.dart      shell responsif: header, loading bar, body, tab bar
    ├── design/                komponen reusable (actions, cards, chrome, drawer, feedback, inputs, overlays, select, spacing, illustrations)
    ├── overlays/              pop-up in-page (add_ingredient, pantry_overlays, planner_overlays, popups, profile_overlays)
    └── screens/               layar per fitur (auth, home, pantry, recipes, planner, profile)
```

- **Model** hanya data; tidak tahu widget.
- **ViewModel** satu-satunya yang mengubah repository; memberi `notifyListeners()`, menjalankan request paralel di `loadDomain()`, dan mencegah klik ganda lewat `_runExclusive`.
- **View** membaca state lewat `AppScope.of(context)` dan `ListenableBuilder`, lalu memanggil aksi ViewModel.

## Fitur interaksi terbaru

- **Pop-up in-page**: semua sheet & dialog memakai `Material(type: MaterialType.transparency)` dan scrim semi-transparan (`cInk` 24%) agar halaman induk tetap terlihat tanpa error `No Material widget found`.
- **Tambah bahan**: dilengkapi pencarian katalog inline berbasis kunci kanonik (`canonicalNameKey`) dan pilihan satuan konversi dari server (`available_units`, mis. `iket` untuk Kangkung, `sdm` untuk Madu).
- **Rencana vs Draf**: tab `Rencana` memiliki segmen `Aktif`, `Draf`, dan `Selesai`. `Simpan draf` menyimpan dengan `status: 'draft'` (`Draf tersimpan`), sedangkan `Simpan rencana` menyimpan/mempromosikan ke `status: 'active'` (`Rencana tersimpan`). Keduanya dilindungi dari klik berulang (`busy`).
- **Planner**: setiap baris menu memiliki kontrol porsi (debounce preview 350ms) dan tombol hapus menu. `Detail rencana` menyediakan `Tandai sudah dimasak` per menu.

## Menjalankan

```bash
flutter pub get
flutter run -d edge --dart-define=API_BASE_URL=http://localhost:8000
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

URL API default adalah `http://10.0.2.2:8000` untuk Android Emulator dan `http://localhost:8000` di web. Untuk perangkat fisik, ganti dengan alamat LAN komputer yang menjalankan server. Android debug mengizinkan HTTP lokal; gunakan HTTPS untuk build release.

Seluruh fitur auth maupun domain sudah terhubung ke endpoint FastAPI server. OTP hanya dipakai untuk verifikasi email saat registrasi atau saat perubahan email. Deep link reset password dan callback Google memakai skema `dapurkos://auth`.

Dependensi Flutter mencakup Dio, `flutter_secure_storage`, `app_links`, dan `url_launcher`; state management tetap memakai `ChangeNotifier` bawaan Flutter.

## Keselarasan desain

Tab bar 4 item: `Beranda · Resep · Rencana · Profil`; `Dapur` (`Stok`) dibuka dari `Beranda` lewat `Lihat semua stok ›`. Token warna, copy, dan alur klik disamakan dengan `design/design.md` dan `design/flow.md`.
