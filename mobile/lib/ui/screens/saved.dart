import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

/// Folder UI khusus untuk resep favorit (hati).
final Map<String, ScreenSpec> savedScreens = {
  'Resep favorit': ScreenSpec(
    title: 'Resep favorit',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final recipes = vm.recipes.where((r) => vm.isFavorite(r.name)).toList();
      return [
        if (recipes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(child: metaText('Belum ada resep favorit.', color: cMuted)),
          )
        else
          ...recipes.map(
            (r) => ListRow(
              title: r.name,
              meta: r.scoreLabel,
              icon: Icons.favorite,
              iconFilled: true,
              iconColor: cAccentStrong,
              onIconTap: () => vm.toggleFavorite(r.name),
              onTap: () => Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan'),
            ),
          ),
      ];
    },
  ),
};
