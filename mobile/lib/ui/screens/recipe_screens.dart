import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../overlays/planner_overlays.dart';
import '../screen_shell.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final byFavorites = _d(c, 'recipeSort', 'default') == 'favorit';
      final typed = _d(c, 'recipeQuery', '');
      final query = typed.trim().toLowerCase();
      final filtering = query.isNotEmpty;
      final listed = [...vm.recipes];
      if (byFavorites) {
        listed.sort((a, b) {
          final diff = b.favoriteCount.compareTo(a.favoriteCount);
          return diff == 0 ? a.title.compareTo(b.title) : diff;
        });
      }
      final shown = filtering
          ? listed.where((r) => r.title.toLowerCase().contains(query)).toList()
          : listed;
    return ScreenShell(
      wordmark: true,
      chef: true,
      tabs: true,
      activeTab: 'Resep',
      children: [
        const DisplayTitle('Resep untuk', highlight: 'kamu.'),
        gap(16),
        SearchBox(
          value: typed,
          hint: 'Cari resep...',
          onChanged: (v) => vm.setDraft('recipeQuery', v),
        ),
        gap(16),
        if (!filtering) ...[
          const RecipeFavoriteCarousel(),
          gap(10),
          NeuLink('Lihat resep favorit kamu ›', onTap: () => Navigator.of(c).pushNamed('Resep favorit')),
          gap(20),
        ],
        Row(
          children: [
            Text(filtering ? 'Hasil pencarian' : 'Semua resep', style: AppTheme.section),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => vm.setDraft('recipeSort', byFavorites ? 'default' : 'favorit'),
              child: metaText(byFavorites ? 'Urutan tersimpan ›' : 'Paling disukai ›', color: cBody),
            ),
          ],
        ),
        gap(10),
        if (filtering && shown.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: metaText('Tidak ada resep yang cocok dengan "${typed.trim()}".'),
          ),
          NeuLink('Hapus pencarian', onTap: () => vm.setDraft('recipeQuery', '')),
        ] else
          ...shown.map(
            (r) => ListRow(
              title: r.title,
              meta: '${r.servings} porsi · ${r.favoriteCount} favorit',
              photoUrl: r.primaryImageUrl,
              icon: r.isFavorite ? Icons.favorite : Icons.favorite_border,
              iconFilled: r.isFavorite,
              onIconTap: () => vm.toggleFavorite(r.id),
              onTap: () {
                vm.selectRecipe(r.id);
                Navigator.of(c).pushNamed('Detail resep');
              },
            ),
          ),],
    );
  }
}


class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final items = vm.recommendations;
      final top = items.firstOrNull;
    return ScreenShell(
      title: 'Rekomendasi',
      back: true,
      children: [
        const DisplayTitle('Masak dari yang', highlight: 'punya.'),
        gap(16),
        if (top != null)
          InfoCard(
            title: '${top.availableIngredients} dari ${top.totalIngredients} bahan ada di stok',
            subtitle: 'Urutan deterministik berdasarkan rasio stok kamu',
            fill: cCanvas,
            progress: top.totalIngredients == 0 ? 0 : top.score,
          ),
        gap(14),
        ...items.map(
          (r) => ListRow(
            title: r.title,
            meta: formatRecipeMatchMeta(r),
            photoUrl: r.primaryImageUrl,
            trailingText: '${r.availableIngredients}/${r.totalIngredients}',
            icon: r.isFavorite ? Icons.favorite : Icons.favorite_border,
            iconFilled: r.isFavorite,
            onIconTap: () => vm.toggleFavorite(r.id),
            onTap: () {
              vm.selectRecipe(r.id);
              Navigator.of(c).pushNamed('Detail resep');
            },
          ),
        ),
        gap(10),
        NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),],
    );
  }
}


Widget _metaPill(IconData icon, String label, {Color bg = cSoft, Color fg = cInk}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
          ),
        ],
      ),
    );

Widget _detailFolderTabs({
  required bool showSteps,
  required ValueChanged<bool> onSelect,
}) =>
    Row(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(false),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: !showSteps ? Colors.transparent : cSurfaceMuted,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: !showSteps ? cSage : cBorder,
                    width: !showSteps ? 2.5 : 1,
                  ),
                ),
              ),
              child: Text(
                'Bahan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: !showSteps ? FontWeight.w700 : FontWeight.w500,
                  color: !showSteps ? cInk : cMuted,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(true),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: showSteps ? Colors.transparent : cSurfaceMuted,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: showSteps ? cSage : cBorder,
                    width: showSteps ? 2.5 : 1,
                  ),
                ),
              ),
              child: Text(
                'Cara masak',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: showSteps ? FontWeight.w700 : FontWeight.w500,
                  color: showSteps ? cInk : cMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );

Widget _ingredientChecklistRow(RecipeIngredient item) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            item.available ? Icons.check_circle : Icons.shopping_basket_outlined,
            size: 18,
            color: item.available ? cSage : cDanger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTheme.body.copyWith(color: item.available ? cInk : cDanger),
                children: [
                  TextSpan(
                    text: item.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' — ${formatAmountUnit(item.quantity, item.unit)}',
                    style: TextStyle(
                      color: item.available ? cBody : cDanger,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (!item.available)
                    TextSpan(
                      text: ' (stok: ${formatAmountUnit(item.availableQuantity, item.availableUnit)})',
                      style: const TextStyle(fontSize: 12, color: cDanger),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

Widget _cookingModeCard({
  required List<RecipeStep> steps,
  required int activeIndex,
  required VoidCallback? onPrev,
  required VoidCallback? onNext,
  VoidCallback? onOpenSteps,
  bool compactPreview = false,
}) {
  if (steps.isEmpty) return const SizedBox.shrink();
  final safeIndex = activeIndex.clamp(0, steps.length - 1);
  final step = steps[safeIndex];
  final progress = (safeIndex + 1) / steps.length;
  final percent = (progress * 100).round();
  return Container(
    width: double.infinity,
    decoration: neuDecoration(color: cSurface, radius: radiusCard),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpenSteps,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: cSage,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MODE MASAK',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: cCanvas,
                          ),
                        ),
                        gap(2),
                        Text(
                          'Langkah ${step.position} dari ${steps.length}',
                          style: TextStyle(fontSize: 12, color: cCanvas.withValues(alpha: 0.88)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: cCanvas.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      compactPreview ? Icons.play_arrow_rounded : Icons.restaurant_menu,
                      size: 19,
                      color: cCanvas,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LANGKAH ${step.position}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: cMuted,
                  ),
                ),
                gap(6),
                Text(
                  step.instruction,
                  style: AppTheme.body.copyWith(color: cInk, fontWeight: FontWeight.w500, height: 1.45),
                ),
                gap(12),
                Row(
                  children: [
                    Expanded(
                      child: ProgressBar(
                        value: progress,
                        fillColor: cSage,
                        trackColor: cSageSoft,
                        height: 6,
                      ),
                    ),
                    const SizedBox(width: 10),
                    metaText('$percent%', color: cSage, size: 11.5),
                  ],
                ),
                if (!compactPreview && steps.length > 1) ...[
                  gap(14),
                  Row(
                    children: [
                      Expanded(
                        child: NeuButton(
                          'Sebelumnya',
                          primary: false,
                          height: 40,
                          onTap: onPrev,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: NeuButton(
                          safeIndex == steps.length - 1 ? 'Selesai' : 'Berikutnya',
                          primary: true,
                          fill: cSage,
                          height: 40,
                          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: cCanvas),
                          onTap: onNext,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Galeri foto resep: geser jari, otomatis bergulir, tanpa tombol navigasi.
/// Foto ditampilkan utuh di dalam frame 4:3 yang menyesuaikan lebar layar.
class RecipeImageCarousel extends StatefulWidget {
  final String title;
  final List<RecipeImage> images;
  final double height;

  const RecipeImageCarousel({super.key, required this.title, required this.images, this.height = 200});

  @override
  State<RecipeImageCarousel> createState() => _RecipeImageCarouselState();
}

class _RecipeImageCarouselState extends State<RecipeImageCarousel> {
  final _pageController = PageController();
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    if (widget.images.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!_pageController.hasClients) return;
        final next = (_current + 1) % widget.images.length;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 620 ? 620.0 : constraints.maxWidth;
        final mediaHeight = (width * 0.75).clamp(widget.height, 420.0).toDouble();
        return Column(
          children: [
            Center(
              child: SizedBox(
                width: width,
                height: mediaHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radiusCard),
                  child: Container(
                    color: cSurfaceMuted,
                    child: widget.images.isEmpty
                        ? recipeImageForTitle(
                            widget.title,
                            null,
                            height: mediaHeight,
                            width: width,
                            fit: BoxFit.contain,
                            fallbackIcon: Icons.menu_book_outlined,
                          )
                        : PageView.builder(
                            controller: _pageController,
                            itemCount: widget.images.length,
                            onPageChanged: (i) => setState(() => _current = i),
                            itemBuilder: (_, i) => recipeImage(
                              widget.images[i].url,
                              height: mediaHeight,
                              width: width,
                              fit: BoxFit.contain,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            if (widget.images.length > 1) ...[
              gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                  (i) => Container(
                    width: _current == i ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: _current == i ? cAccentLime : cBlueLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Karusel 5 masakan terfavorit: foto, otomatis bergulir, geser jari,
/// tanpa tombol navigasi. Setiap kartu punya tombol favorit + masukkan ke rencana.
class RecipeFavoriteCarousel extends StatefulWidget {
  const RecipeFavoriteCarousel({super.key});

  @override
  State<RecipeFavoriteCarousel> createState() => _RecipeFavoriteCarouselState();
}

class _RecipeFavoriteCarouselState extends State<RecipeFavoriteCarousel> {
  final _pageController = PageController(viewportFraction: 0.82);
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pageController.hasClients) return;
      final count = AppScope.of(context).recipes.length.clamp(0, 5).toInt();
      if (count <= 1) return;
      final next = (_current + 1) % count;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final ranked = [...vm.recipes]
      ..sort((a, b) {
        final countOrder = b.favoriteCount.compareTo(a.favoriteCount);
        return countOrder == 0 ? a.title.compareTo(b.title) : countOrder;
      });
    final top5 = ranked.take(5).toList();
    if (top5.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Masakan terfavorit'),
        gap(10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth > 560 ? 560.0 : constraints.maxWidth;
            final imageHeight = (width * 0.82 * 0.72).clamp(200.0, 280.0).toDouble();
            return Center(
              child: SizedBox(
                width: width,
                height: imageHeight + 150,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: top5.length,
                  onPageChanged: (i) => setState(() => _current = i),
                  itemBuilder: (_, i) {
                    final r = top5[i];
                    final recipe = vm.recipeById(r.id);
                    return _FavoriteCarouselCard(
                      photoUrl: recipe?.primaryImageUrl,
                      imageHeight: imageHeight,
                      title: r.title,
                      favoriteCount: r.favoriteCount,
                      isFavorite: r.isFavorite,
                      recipeId: r.id,
                      onTap: () {
                        vm.selectRecipe(r.id);
                        Navigator.of(c).pushNamed('Detail resep');
                      },
                      onFavoriteTap: () => vm.toggleFavorite(r.id),
                      onPlanTap: () {
                        vm.selectRecipe(r.id);
                        showAddToPlanPopup(c);
                      },
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _FavoriteCarouselCard extends StatelessWidget {
  final String? photoUrl;
  final double imageHeight;
  final String title;
  final int favoriteCount;
  final bool isFavorite;
  final String recipeId;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onPlanTap;

  const _FavoriteCarouselCard({
    required this.photoUrl,
    required this.imageHeight,
    required this.title,
    required this.favoriteCount,
    required this.isFavorite,
    required this.recipeId,
    this.onTap,
    this.onFavoriteTap,
    this.onPlanTap,
  });

  @override
  Widget build(BuildContext c) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Semantics(
          button: true,
          label: title,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              decoration: neuDecoration(radius: radiusCard, strong: true),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(radiusCard),
                      topRight: Radius.circular(radiusCard),
                    ),
                    child: Container(
                      color: cSurfaceMuted,
                      child: recipeImageForTitle(
                        title,
                        photoUrl,
                        height: imageHeight,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  gap(10),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: AppTheme.cardTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
                              child: GestureDetector(
                                onTap: onFavoriteTap,
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: neuDecoration(color: cSurface, radius: radiusPill),
                                  child: Icon(
                                    isFavorite ? Icons.favorite : Icons.favorite_border,
                                    size: 20,
                                    color: isFavorite ? cAccentStrong : cInk,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        gap(4),
                        metaText('$favoriteCount favorit · klik untuk masak'),
                        gap(8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: NeuLink('Masukkan ke rencana', onTap: onPlanTap),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool _showSteps = false;
  int _activeStepIndex = 0;

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final recipe = vm.selectedRecipe;
    if (recipe == null) {
      return ScreenShell(
        title: 'Detail resep',
        back: true,
        children: [
          gap(60),
          metaText('Resep tidak ditemukan.'),
          gap(16),
          NeuButton('Kembali ke resep', primary: false, onTap: () => Navigator.of(c).pushNamed('Resep')),
        ],
      );
    }
    final avail = vm.availableIngredientsFor(recipe);
    final missing = vm.missingIngredientsFor(recipe);
    final needsRestock = recipe.missingIngredients.isNotEmpty;
    final steps = recipe.steps;
    if (_activeStepIndex >= steps.length && steps.isNotEmpty) {
      _activeStepIndex = 0;
    }

    return ScreenShell(
      title: 'Detail resep',
      back: true,
      children: [
        RecipeImageCarousel(
          title: recipe.title,
          images: recipe.images,
          height: 200,
        ),
        gap(14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(recipe.title, style: AppTheme.header.copyWith(fontSize: 23)),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: recipe.isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
              child: GestureDetector(
                onTap: () => vm.toggleFavorite(recipe.id),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: neuDecoration(color: cSurface, radius: radiusPill),
                  child: Icon(
                    recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                    color: recipe.isFavorite ? cAccentStrong : cInk,
                  ),
                ),
              ),
            ),
          ],
        ),
        gap(10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _metaPill(Icons.people_outline, '${recipe.servings} porsi'),
            _metaPill(
              needsRestock ? Icons.shopping_basket_outlined : Icons.check_circle_outline,
              needsRestock
                  ? 'Kurang ${missing.length} bahan'
                  : 'Siap masak (${recipe.availableIngredients}/${recipe.totalIngredients})',
              bg: needsRestock ? cDangerSoft : cSageSoft,
              fg: needsRestock ? cDanger : cSage,
            ),
          ],
        ),
        gap(16),
        _detailFolderTabs(
          showSteps: _showSteps,
          onSelect: (stepsTab) => setState(() => _showSteps = stepsTab),
        ),
        gap(16),
        if (!_showSteps) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'BAHAN — ${recipe.ingredients.length} item',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: cInk,
                  ),
                ),
              ),
              metaText(
                '${avail.length} ada · ${missing.length} kurang',
                color: missing.isEmpty ? cSage : cDanger,
                size: 12,
              ),
            ],
          ),
          gap(12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            decoration: neuDecoration(color: cSurface, radius: radiusCard),
            child: recipe.ingredients.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: metaText('Belum ada bahan tercatat.'),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: recipe.ingredients.map(_ingredientChecklistRow).toList(),
                  ),
          ),
        ] else ...[
          if (steps.isEmpty)
            metaText('Belum ada langkah memasak.')
          else ...[
            _cookingModeCard(
              steps: steps,
              activeIndex: _activeStepIndex,
              onPrev: _activeStepIndex > 0
                  ? () => setState(() => _activeStepIndex--)
                  : null,
              onNext: _activeStepIndex < steps.length - 1
                  ? () => setState(() => _activeStepIndex++)
                  : () => vm.notifyToast('Semua langkah selesai!'),
            ),
            gap(16),
            sectionTitle('Semua langkah'),
            gap(10),
            ...steps.asMap().entries.map((entry) {
              final idx = entry.key;
              final step = entry.value;
              final active = idx == _activeStepIndex;
              final done = idx < _activeStepIndex;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _activeStepIndex = idx),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: neuDecoration(
                      color: active ? cSageSoft : cSurface,
                      radius: radiusRow,
                      border: active ? cSage : cBorder,
                      borderWidth: active ? 1.5 : 1,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: done || active ? cSage : cSurfaceMuted,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: done
                              ? const Icon(Icons.check, size: 15, color: cCanvas)
                              : Text(
                                  '${step.position}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: active ? cCanvas : cInk,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            step.instruction,
                            style: AppTheme.body.copyWith(
                              color: active ? cInk : cBody,
                              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
        gap(20),
        if (needsRestock) ...[
          NeuButton('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
          gap(8),
          NeuButton('Tetap tambah ke rencana', primary: false, onTap: () {
            vm.selectRecipe(recipe.id);
            showAddToPlanPopup(c);
          }),
        ] else
          NeuButton('Tambah ke rencana', onTap: () => showAddToPlanPopup(c)),
      ],
    );
  }
}


class FavoriteRecipesScreen extends StatelessWidget {
  const FavoriteRecipesScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final recipes = vm.favoriteRecipes;
    return ScreenShell(
      title: 'Resep favorit',
      back: true,
      children: [
        const DisplayTitle('Menu yang kamu', highlight: 'sukai.'),
        gap(16),
        if (recipes.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(child: metaText('Belum ada resep favorit.', color: cMuted)),
          ),
          NeuButton('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
        ] else ...[
          ...recipes.map(
            (r) => ListRow(
              title: r.title,
              meta: 'Difavoritkan · ${r.servings} porsi',
              photoUrl: vm.recipeById(r.id)?.primaryImageUrl,
              icon: Icons.favorite,
              iconFilled: true,
              iconColor: cAccentStrong,
              onIconTap: () => vm.toggleFavorite(r.id),
              onTap: () {
                vm.selectRecipe(r.id);
                Navigator.of(c).pushNamed('Detail resep');
              },
            ),
          ),
          gap(12),
          NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
        ],],
    );
  }
}
