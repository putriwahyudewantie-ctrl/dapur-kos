import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'spacing.dart';

/// Header 76px: judul Georgia 18 terpusat, back panah polos, opsional FAB chef.
class AppHeader extends StatelessWidget {
  final String? title;
  final bool back;
  final bool wordmark;
  final bool chef;
  final VoidCallback? onBack;
  final VoidCallback? onChef;

  const AppHeader({
    super.key,
    this.title,
    this.back = false,
    this.wordmark = false,
    this.chef = false,
    this.onBack,
    this.onChef,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 76,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: inset),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (back)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Kembali',
                    icon: const Icon(Icons.arrow_back, size: 24, color: cInk),
                    onPressed: onBack ?? () => Navigator.of(context).pop(),
                  ),
                ),
              if (wordmark)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Dapur Kos', style: AppTheme.header),
                )
              else if (title != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 44),
                  child: Text(
                    title!,
                    style: AppTheme.header,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (chef)
                Align(
                  alignment: Alignment.centerRight,
                  child: Semantics(
                    button: true,
                    label: 'Lihat rekomendasi',
                    child: Tooltip(
                      message: 'Lihat rekomendasi',
                      child: GestureDetector(
                        onTap: onChef ?? () => Navigator.of(context).pushNamed('Rekomendasi'),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: neuDecoration(radius: radiusPill),
                          child: const Icon(Icons.soup_kitchen_outlined, size: 21, color: cInk),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}

/// Judul dua baris: baris pertama gelap, baris kedua kuning (Georgia 32).
class DisplayTitle extends StatelessWidget {
  final String text;
  final String? highlight;
  final Color highlightColor;

  const DisplayTitle(this.text, {super.key, this.highlight, this.highlightColor = cAccent});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AppTheme.display),
          if (highlight != null)
            Text(highlight!, style: AppTheme.displayAccent.copyWith(color: highlightColor)),
        ],
      );
}

Widget metaText(String text, {Color color = cMuted, double size = 12.5}) =>
    Text(text, style: TextStyle(fontSize: size, color: color, height: 1.4));

Widget sectionTitle(String text) => Text(text, style: AppTheme.section);

/// Tab bar mengambang, 358×68, radius 32, bayangan ganda.
/// Item aktif memakai lingkaran kuning madu sesuai design.md.
class FloatingTabBar extends StatelessWidget {
  final String active;
  final BuildContext rootContext;

  const FloatingTabBar({super.key, required this.active, required this.rootContext});

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (label: 'Beranda', route: 'Beranda', icon: Icons.home_outlined, activeIcon: Icons.home_outlined),
      (label: 'Resep', route: 'Resep', icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_outlined),
      (label: 'Rencana', route: 'Rencana', icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today_outlined),
      (label: 'Profil', route: 'Profil', icon: Icons.person_outline, activeIcon: Icons.person_outline),
    ];
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Positioned(
      left: 16,
      right: 16,
      bottom: 12 + bottomInset,
      child: Container(
        height: 68,
        decoration: neuDecoration(radius: 32, strong: true),
        child: Row(
          children: tabs.map((t) {
            final on = t.label == active;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(rootContext).pushNamedAndRemoveUntil(t.route, (_) => false),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: on ? cAccent : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        on ? t.activeIcon : t.icon,
                        size: 20,
                        color: on ? cOnAccent : cMuted,
                      ),
                    ),
                    gap(2),
                    Text(
                      t.label,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: on ? cInk : cMuted,
                        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
