import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

final Map<String, ScreenSpec> savedScreens = {
  'Resep favorit': ScreenSpec(
    title: 'Resep favorit',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final recipes = vm.favoriteRecipes;
      return [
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
        ],
      ];
    },
  ),
};
