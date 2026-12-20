# Dapur Kos — Mobile

Aplikasi Flutter yang mengikuti prototype `design/dapur-kos.figcraft` (49 frame, 192 interaksi).
Struktur kode memakai **MVVM** tanpa paket state management tambahan.

## Struktur

```
lib/
├── main.dart                  entry point
├── app.dart                   MaterialApp + AppScope (ViewModel injection)
├── core/theme.dart            token warna/tipografi dari design/design.md
├── data/
│   ├── models.dart            Model: PantryItem, Recipe, MealPlan, CookedLog, UserProfile, Reminder
│   └── repository.dart        Repository mock (data contoh flow.md §6–§7)
├── viewmodels/
│   └── app_viewmodel.dart     ViewModel: ChangeNotifier + aksi (login, CRUD stok, undo, dll.)
└── ui/
    ├── common.dart            widget bersama + AppScope (InheritedNotifier)
    ├── screen_spec.dart       kontrak satu layar = satu ScreenSpec
    ├── dapur_kos_screen.dart  View shell: status bar, header, body, tab bar
    ├── screens.dart           barrel + daftar 49 route
    └── screens/               layar per fitur (auth, pantry, recipes, planner, profile)
```

- **Model** hanya data; tidak tahu widget.
- **ViewModel** satu-satunya yang mengubah repository; memberi `notifyListeners()`.
- **View** membaca state lewat `AppScope.of(context)` dan `ListenableBuilder`, lalu memanggil aksi ViewModel.

Ukuran file dijaga ±100–260 baris agar mudah dibaca.

## Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter run                 # pilih device yang tersedia
flutter run -d chrome       # Flutter web (folder web/ sudah ditambahkan)
flutter run -d emulator-5554
```

Prasyarat: Flutter 3.47+ / Dart 3.13+. Dependensi hanya Flutter SDK dan `cupertino_icons` (tidak ada Riverpod/Dio/go_router/material_ui).

## Keselarasan desain

Nama route persis mengikuti nama frame prototype (tanpa numbering). Token warna, copy, dan alur klik
disamakan dengan `design/flow.md`. Perubahan prototype harus diikuti oleh perubahan `ScreenSpec`
dan, bila ada state baru, oleh Model + ViewModel.
