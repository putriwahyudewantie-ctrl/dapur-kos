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
      final recipes = vm.allSearchableRecipes.where((r) => vm.isFavorite(r.name)).toList();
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
              title: r.name,
              meta: 'Difavoritkan · ${r.scoreLabel}',
              photo: r.photo,
              icon: Icons.favorite,
              iconFilled: true,
              iconColor: cAccentStrong,
              onIconTap: () => vm.toggleFavorite(r.name),
              onTap: () {
                vm.selectRecipe(r.name);
                Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan');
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
