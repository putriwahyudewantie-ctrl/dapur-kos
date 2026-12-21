import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'scope.dart';

/// Status bar FigCraft: 44px, jam 15:16 di x24, ikon di kanan.
class StatusBar extends StatelessWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 44,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: Row(
            children: [
              Text('15:16', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cInk)),
              Spacer(),
              Icon(Icons.circle, size: 9, color: cInk),
              SizedBox(width: 7),
              Icon(Icons.wifi, size: 13, color: cInk),
              SizedBox(width: 6),
              Icon(Icons.battery_full, size: 18, color: cInk),
            ],
          ),
        ),
      );
}

/// Header 76px: judul Georgia 18 terpusat, back panah polos, opsional FAB chef.
class AppHeader extends StatelessWidget {
  final String? title;
  final bool back;
  final bool wordmark;
  final bool chef;
  final VoidCallback? onBack;
  final VoidCallback? onChef;

  const AppHeader({super.key, this.title, this.back = false, this.wordmark = false, this.chef = false, this.onBack, this.onChef});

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
                Text(title!, style: AppTheme.header, textAlign: TextAlign.center),
              if (chef)
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: onChef ?? () => Navigator.of(context).pushNamed('Rekomendasi'),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: neuDecoration(radius: radiusPill),
                      child: const Icon(Icons.soup_kitchen, size: 20, color: cInk),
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

  const DisplayTitle(this.text, {super.key, this.highlight});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AppTheme.display),
          if (highlight != null) Text(highlight!, style: AppTheme.displayAccent),
        ],
      );
}

Widget metaText(String text, {Color color = cMuted, double size = 12.5}) =>
    Text(text, style: TextStyle(fontSize: size, color: color, height: 1.4));

Widget sectionTitle(String text) => Text(text, style: AppTheme.section);

/// Tab bar mengambang, 358×68, radius 32, bayangan ganda.
class FloatingTabBar extends StatelessWidget {
  final String active;
  final BuildContext rootContext;

  const FloatingTabBar({super.key, required this.active, required this.rootContext});

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (label: 'Dapur', route: 'Stok', icon: Icons.home),
      (label: 'Resep', route: 'Resep', icon: Icons.menu_book),
      (label: 'Rencana', route: 'Rencana', icon: Icons.calendar_month),
      (label: 'Profil', route: 'Profil', icon: Icons.person),
    ];
    return Positioned(
      left: 16,
      right: 16,
      bottom: 18,
      child: Container(
        height: 68,
        decoration: neuDecoration(radius: 32, strong: true),
        child: Row(
          children: tabs.map((t) {
            final on = t.label == active;
            return Expanded(
              child: GestureDetector(
                onTap: () => Navigator.of(rootContext).pushNamedAndRemoveUntil(t.route, (_) => false),
                child: Opacity(
                  opacity: on ? 1 : 0.55,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(t.icon, size: 20, color: cInk),
                      gap(3),
                      Text(t.label, style: const TextStyle(fontSize: 11, color: cInk, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class HomeIndicator extends StatelessWidget {
  const HomeIndicator({super.key});

  @override
  Widget build(BuildContext context) => const Positioned(
        left: 135,
        right: 135,
        bottom: 14,
        child: SizedBox(
          height: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(color: cInk, borderRadius: BorderRadius.all(Radius.circular(radiusPill))),
          ),
        ),
      );
}
