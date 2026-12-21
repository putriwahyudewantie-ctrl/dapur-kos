import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

/// Folder UI khusus untuk dua daftar: resep disimpan (bookmark) dan favorit (hati).
final Map<String, ScreenSpec> savedScreens = {
  'Resep tersimpan': ScreenSpec(
    title: 'Resep tersimpan',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final tab = vm.draft('savedTab').isEmpty ? 'Disimpan' : vm.draft('savedTab');
      final names = tab == 'Disimpan' ? vm.savedRecipes : vm.favoriteRecipes;
      final recipes = vm.recipes.where((r) => names.contains(r.name)).toList();
      return [
        Segmented(
          options: const ['Disimpan', 'Favorit'],
          active: tab,
          onChanged: (v) => vm.setDraft('savedTab', v),
        ),
        gap(16),
        if (recipes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: metaText(
                tab == 'Disimpan' ? 'Belum ada resep disimpan.' : 'Belum ada resep favorit.',
                color: cMuted,
              ),
            ),
          )
        else
          ...recipes.map(
            (r) => ListRow(
              title: r.name,
              meta: r.scoreLabel,
              icon: tab == 'Disimpan' ? Icons.bookmark : Icons.favorite,
              iconFilled: true,
              iconColor: cAccentStrong,
              onIconTap: () => tab == 'Disimpan' ? vm.toggleSaved(r.name) : vm.toggleFavorite(r.name),
              onTap: () => Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan'),
            ),
          ),
      ];
    },
  ),
};
