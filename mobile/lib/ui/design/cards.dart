import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'chrome.dart';
import 'spacing.dart';

/// Progress bar tipis 6px sesuai design.md.
class ProgressBar extends StatelessWidget {
  final double value;
  final Color fillColor;
  final Color trackColor;
  final double height;

  const ProgressBar({
    super.key,
    required this.value,
    this.fillColor = cAccent,
    this.trackColor = cSurfaceMuted,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(radiusPill),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: clamped,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(radiusPill),
          ),
        ),
      ),
    );
  }
}

/// Baris stok 72px dengan thumbnail 56px hangat (tanpa chip status).
class PantryRow extends StatelessWidget {
  final String name;
  final String meta;
  final Color thumb;
  final IconData? leadingIcon;
  final VoidCallback? onTap;

  const PantryRow({
    super.key,
    required this.name,
    required this.meta,
    this.thumb = cSurfaceMuted,
    this.leadingIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Semantics(
          button: true,
          label: '$name, $meta',
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(8),
            decoration: neuDecoration(radius: radiusRow),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: thumb == cSurfaceMuted ? _ingredientTileColor(name) : thumb,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(leadingIcon ?? _ingredientIcon(name), size: 22, color: _ingredientIconColor(name)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name, style: AppTheme.rowTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      gap(2),
                      metaText(meta),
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

/// Satu kartu untuk satu bahan walaupun stoknya punya beberapa satuan asli
/// (mis. Madu 7 mililiter + 3 botol tetap tampil sebagai satu bahan).
class PantryGroupRow extends StatelessWidget {
  final String name;
  final List<String> lines;
  final VoidCallback? onTap;

  const PantryGroupRow({
    super.key,
    required this.name,
    required this.lines,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Semantics(
          button: true,
          label: '$name, ${lines.join(', ')}',
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.all(8),
              decoration: neuDecoration(radius: radiusRow),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _ingredientTileColor(name),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Icon(_ingredientIcon(name), size: 22, color: _ingredientIconColor(name)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(name, style: AppTheme.rowTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                        gap(2),
                        ...lines.map((line) => metaText(line)),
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

IconData _ingredientIcon(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('kangkung') || lower.contains('wortel') || lower.contains('bawang') || lower.contains('cabe')) {
    return Icons.eco_outlined;
  }
  if (lower.contains('telur')) return Icons.egg_outlined;
  if (lower.contains('ayam')) return Icons.lunch_dining_outlined;
  if (lower.contains('madu') || lower.contains('saus')) return Icons.local_drink_outlined;
  return Icons.kitchen_outlined;
}

Color _ingredientIconColor(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('kangkung') || lower.contains('cabe') || lower.contains('wortel')) {
    return cAccent;
  }
  if (lower.contains('telur') || lower.contains('ayam') || lower.contains('madu')) {
    return cBrown;
  }
  return cAccentStrong;
}

Color _ingredientTileColor(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('kangkung') || lower.contains('cabe') || lower.contains('wortel')) {
    return cLimeSoft;
  }
  if (lower.contains('telur') || lower.contains('ayam')) return cBluePale;
  if (lower.contains('madu')) return cSoft;
  return cBeige;
}

Widget recipeImage(
  String? url, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  IconData fallbackIcon = Icons.menu_book_outlined,
}) {
  if (url == null || url.isEmpty) {
    return Container(
      width: width,
      height: height,
      color: cSoft,
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 20, color: cBody),
    );
  }
  return Image.network(
    url,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, _, _) => Container(
      width: width,
      height: height,
      color: cSoft,
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 20, color: cBody),
    ),
  );
}

String? _recipeAsset(String title) => switch (title.trim().toLowerCase()) {
      'nasi goreng bawang' => 'assets/images/recipes/nasi_goreng_bawang.png',
      'telur dadar sayur' => 'assets/images/recipes/telur_dadar_sayur.png',
      'tumis tahu tomat' => 'assets/images/recipes/tumis_tahu_tomat.png',
      'pancake pisang madu' => 'assets/images/recipes/pancake_pisang_madu.png',
      _ => null,
    };

Widget recipeImageForTitle(
  String title,
  String? url, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  IconData fallbackIcon = Icons.menu_book_outlined,
}) {
  if (url != null && url.isNotEmpty) {
    return recipeImage(url, width: width, height: height, fit: fit, fallbackIcon: fallbackIcon);
  }
  final asset = _recipeAsset(title);
  if (asset == null) {
    return recipeImage(null, width: width, height: height, fit: fit, fallbackIcon: fallbackIcon);
  }
  return Image.asset(
    asset,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, _, _) => recipeImage(null, width: width, height: height, fit: fit, fallbackIcon: fallbackIcon),
  );
}

/// Baris resep/daftar dengan thumbnail foto/blok hangat, skor opsional, dan ikon kanan.
class ListRow extends StatelessWidget {
  final String title;
  final String meta;
  final String? photoUrl;
  final String? trailingText;
  final IconData? leadingIcon;
  final IconData? icon;
  final Color? iconColor;
  final bool iconFilled;
  final VoidCallback? onIconTap;
  final VoidCallback? onTap;

  const ListRow({
    super.key,
    required this.title,
    required this.meta,
    this.photoUrl,
    this.trailingText,
    this.leadingIcon,
    this.icon,
    this.iconColor,
    this.iconFilled = false,
    this.onIconTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          label: '$title, $meta',
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.all(8),
            decoration: neuDecoration(radius: radiusRow),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: recipeImageForTitle(
                          title,
                          photoUrl,
                          width: 52,
                          height: 52,
                          fallbackIcon: leadingIcon ?? Icons.menu_book_outlined,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppTheme.rowTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      gap(2),
                      metaText(meta),
                    ],
                  ),
                ),
                if (trailingText != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      trailingText!,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cBody),
                    ),
                  ),
                if (icon != null)
                  Semantics(
                    button: true,
                    label: icon == Icons.favorite
                        ? 'Hapus dari favorit'
                        : (icon == Icons.favorite_border ? 'Tambah ke favorit' : 'Aksi'),
                    child: InkWell(
                      onTap: onIconTap,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          icon,
                          size: 20,
                          color: iconFilled ? cAccentStrong : (iconColor ?? cInk),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ),
        ),
      );
}

/// Baris menu bersih untuk Profil (sesuai FigCraft: tanpa thumbnail restoran, panah kanan →).
class ProfileMenuRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color titleColor;
  final VoidCallback? onTap;

  const ProfileMenuRow({
    super.key,
    required this.title,
    this.subtitle,
    this.titleColor = cInk,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          button: true,
          label: title,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: neuDecoration(radius: radiusRow),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppTheme.body.copyWith(color: titleColor, fontWeight: FontWeight.w500)),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        gap(2),
                        metaText(subtitle!, size: 11.5),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 18, color: cInk),
              ],
            ),
          ),
          ),
        ),
      );
}

/// Baris Riwayat masak sesuai FigCraft (ikon cek sage + aksi teks Batalkan merah).
class HistoryRow extends StatelessWidget {
  final String recipeName;
  final String date;
  final String detail;
  final bool undone;
  final VoidCallback? onUndo;

  const HistoryRow({
    super.key,
    required this.recipeName,
    required this.date,
    required this.detail,
    this.undone = false,
    this.onUndo,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: neuDecoration(radius: radiusRow),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: undone ? cSurfaceMuted : cSage,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  undone ? Icons.undo : Icons.check,
                  size: 16,
                  color: undone ? cMuted : cCanvas,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      undone ? '$recipeName (dibatalkan)' : recipeName,
                      style: AppTheme.rowTitle.copyWith(color: undone ? cMuted : cInk),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    gap(2),
                    metaText('$date · $detail', size: 11.5),
                  ],
                ),
              ),
              if (!undone)
                Semantics(
                  button: true,
                  label: 'Batalkan catatan masak $recipeName',
                  child: GestureDetector(
                    onTap: onUndo,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Text(
                        'Batalkan',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cDanger),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}

/// Kartu ringkasan / kartu rencana dengan progress bar & badge status opsional.
class InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? action;
  final double? progress;
  final String? progressLabel;
  final String? badgeText;
  final Color badgeColor;
  final Color badgeTextColor;
  final Color fill;
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
    this.progress,
    this.progressLabel,
    this.badgeText,
    this.badgeColor = cDangerSoft,
    this.badgeTextColor = cDanger,
    this.fill = cSoft,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: neuDecoration(color: fill, radius: radiusRow),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: AppTheme.section, maxLines: 1, overflow: TextOverflow.ellipsis),
                        gap(2),
                        metaText(subtitle),
                      ],
                    ),
                  ),
                  if (action != null)
                    Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cAccent)),
                ],
              ),
              if (progressLabel != null) ...[
                gap(12),
                metaText(progressLabel!, color: cBody, size: 12),
              ],
              if (progress != null) ...[
                gap(6),
                ProgressBar(value: progress!),
              ],
              if (badgeText != null) ...[
                gap(10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(radiusPill),
                    ),
                    child: Text(
                      badgeText!,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: badgeTextColor),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

/// Tabel dua/empat kolom dengan header redup.
class DataTableBlock extends StatelessWidget {
  final List<String> headers;
  final List<List<String>> rows;

  const DataTableBlock({super.key, required this.headers, required this.rows});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: neuDecoration(radius: radiusCard, strong: true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: headers.map((h) => Expanded(child: metaText(h))).toList()),
            const Divider(height: 20),
            ...rows.map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: r.map((c) => Expanded(child: metaText(c, color: cInk))).toList()),
              ),
            ),
          ],
        ),
      );
}
