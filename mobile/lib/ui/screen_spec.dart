import 'package:flutter/material.dart';

/// Satu spec = satu frame di design/dapur-kos.figcraft.
/// View hanya merender; semua perubahan state lewat AppViewModel.
enum OverlayKind { none, sheet, dialog, toast }

class ScreenSpec {
  /// Judul di header (Georgia 18). Kosong untuk Splash/frame tanpa header.
  final String? title;

  /// Back arrow polos di header.
  final bool back;

  /// Wordmark "Dapur Kos" di kiri header (hub).
  final bool wordmark;

  /// Tombol FAB chef di kanan header.
  final bool chef;

  /// Tujuan khusus saat FAB chef ditekan (default: Rekomendasi).
  final String? chefRoute;

  /// Tampilkan tab bar mengambang.
  final bool tabs;
  final String? activeTab;

  /// Jenis overlay untuk frame sheet/dialog/toast.
  final OverlayKind overlay;

  /// Foto latar penuh yang memudar ke krem di bagian bawah (Splash).
  final String? wallpaper;

  /// Isi konten frame (tanpa chrome status bar/header/tab bar).
  final List<Widget> Function(BuildContext context) body;

  const ScreenSpec({
    this.title,
    this.back = false,
    this.wordmark = false,
    this.chef = false,
    this.chefRoute,
    this.tabs = false,
    this.activeTab,
    this.overlay = OverlayKind.none,
    this.wallpaper,
    required this.body,
  });
}
