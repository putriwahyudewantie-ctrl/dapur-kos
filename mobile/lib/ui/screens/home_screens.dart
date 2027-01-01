import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../overlays/add_ingredient.dart';
import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

void _openRecipe(BuildContext c, Recipe recipe) {
  final vm = AppScope.of(c);
  vm.selectRecipe(recipe.id);
  Navigator.of(c).pushNamed('Detail resep');
}

Widget _cookTodayList(BuildContext c, List<Recipe> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Masak hari ini', style: AppTheme.section),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(c).pushNamed('Rekomendasi'),
              child: metaText('Lihat semua ›', color: cBody),
            ),
          ],
        ),
        gap(10),
        ...items.map(
          (r) => ListRow(
            title: r.title,
            meta: formatRecipeMatchMeta(r),
            photoUrl: r.primaryImageUrl,
            trailingText: '${r.availableIngredients}/${r.totalIngredients}',
            onTap: () => _openRecipe(c, r),
          ),
        ),
      ],
    );

Widget _cookTodayEmpty(BuildContext c) => Container(
      padding: const EdgeInsets.all(16),
      decoration: neuDecoration(color: cSoft, radius: radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          metaText('Masak hari ini', color: cBody, size: 11.5),
          gap(8),
          const Text('Belum ada rekomendasi resep.', style: AppTheme.body),
          gap(12),
          NeuButton('Tambah bahan', primary: false, onTap: () => showAddIngredientDrawer(c)),
        ],
      ),
    );

Widget _homeBanner({
  required String title,
  String? highlight,
  required String subtitle,
  VoidCallback? onTap,
}) =>
    LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 342.0;
        final width = maxWidth > 840 ? 840.0 : maxWidth;
        final compact = width < 560;
        final imageWidth = compact ? width : (width * 0.36).clamp(240.0, 320.0).toDouble();
        final bannerHeight = compact
            ? (width * 0.82).clamp(230.0, 300.0).toDouble()
            : imageWidth / 0.75;
        final titleColor = cInk;
        final highlightColor = cAccent;
        final subtitleColor = cBody;
        final copy = Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RichText(
                maxLines: compact ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: AppTheme.display.copyWith(fontSize: compact ? 24 : 28, height: 1.15, color: titleColor),
                  children: [
                    TextSpan(text: title),
                    if (highlight != null)
                      TextSpan(
                        text: highlight,
                        style: AppTheme.displayAccent.copyWith(
                          fontSize: compact ? 24 : 28,
                          height: 1.15,
                          color: highlightColor,
                        ),
                      ),
                  ],
                ),
              ),
              gap(6),
              Text(
                subtitle,
                style: AppTheme.sub.copyWith(color: subtitleColor),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (onTap != null) ...[
                gap(10),
                NeuLink('Lihat resep ›', color: cAccent, onTap: onTap),
              ],
            ],
          ),
        );
        return Container(
          width: width,
          decoration: neuDecoration(radius: radiusCard, strong: true),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radiusCard),
            child: compact
                ? Column(
                    children: [
                      Container(
                        width: width,
                        height: bannerHeight,
                        color: cBluePale,
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/images/home_banner.jpg',
                          width: width,
                          height: bannerHeight,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Container(
                        width: width,
                        color: cSurfaceMuted,
                        alignment: Alignment.centerLeft,
                        child: copy,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Image.asset(
                        'assets/images/home_banner.jpg',
                        width: imageWidth,
                        height: bannerHeight,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                      ),
                      Expanded(
                        child: Container(
                          height: bannerHeight,
                          color: cSurfaceMuted,
                          alignment: Alignment.centerLeft,
                          child: copy,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final activeItems = vm.activePantry;
      final groups = vm.pantryGroups;
      if (activeItems.isEmpty) {
        final top = vm.recommendations.take(3).toList();
    return ScreenShell(
      wordmark: true,
      chef: true,
      tabs: true,
      activeTab: 'Beranda',
      children: [
          gap(6),
          _homeBanner(
            title: 'Dapur masih kosong.',
            subtitle: 'Tambahkan bahan untuk mulai memasak.',
            onTap: () => Navigator.of(c).pushNamed('Resep'),
          ),
          gap(20),
          if (top.isNotEmpty) _cookTodayList(c, top) else _cookTodayEmpty(c),
          gap(20),
          sectionTitle('Sisa stokmu'),
          gap(8),
          metaText('Belum ada stok.'),
          gap(20),
          NeuButton('Tambah bahan pertama', onTap: () => showAddIngredientDrawer(c)),
        ],
      );
      }
      final top = vm.recommendations.take(3).toList();
      return ScreenShell(
        wordmark: true,
        chef: true,
        tabs: true,
        activeTab: 'Beranda',
        children: [
        _homeBanner(
          title: 'Halo, ',
          highlight: '${vm.displayName}.',
          subtitle: '${groups.length} bahan tersimpan',
          onTap: () => Navigator.of(c).pushNamed('Resep'),
        ),
        gap(20),
        if (top.isNotEmpty) _cookTodayList(c, top) else _cookTodayEmpty(c),
        gap(20),
        Row(
          children: [
            sectionTitle('Sisa stokmu'),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(c).pushNamed('Stok'),
              child: metaText('Lihat semua stok ›', color: cBody),
            ),
          ],
        ),
        gap(12),
        ...groups.take(6).map(
          (g) => PantryGroupRow(
            name: g.name,
            lines: [
              for (final p in g.items)
                '${formatAmountUnit(p.quantity, p.unit)} · ${formatAmountUnit(p.quantityBase, p.baseUnit)}',
            ],
            onTap: () {
              vm.selectIngredient(g.items.first.id);
              Navigator.of(c).pushNamed('Detail bahan');
            },
          ),
        ),],
    );
  }
}



