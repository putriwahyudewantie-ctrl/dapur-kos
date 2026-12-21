import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'chrome.dart';
import 'feedback.dart';
import 'scope.dart';

/// Baris stok 72px dengan thumbnail 56px dan chip status.
class PantryRow extends StatelessWidget {
  final String name;
  final String meta;
  final String status;
  final StatusKind kind;
  final Color thumb;
  final VoidCallback? onTap;

  const PantryRow({
    super.key,
    required this.name,
    required this.meta,
    required this.status,
    required this.kind,
    this.thumb = cSoft,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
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
                  decoration: neuDecoration(color: thumb, radius: 14),
                  alignment: Alignment.center,
                  child: Icon(kind == StatusKind.safe ? Icons.eco : Icons.restaurant, size: 20, color: cInk),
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
                StatusChip(status, kind: kind),
              ],
            ),
          ),
        ),
      );
}

/// Baris resep/daftar dengan thumbnail dan aksen kanan.
class ListRow extends StatelessWidget {
  final String title;
  final String meta;
  final IconData? icon;
  final Color? iconColor;
  final bool iconFilled;
  final VoidCallback? onIconTap;
  final VoidCallback? onTap;

  const ListRow({
    super.key,
    required this.title,
    required this.meta,
    this.icon,
    this.iconColor,
    this.iconFilled = false,
    this.onIconTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.all(8),
            decoration: neuDecoration(radius: radiusRow),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: neuDecoration(color: cSoft, radius: 12),
                  alignment: Alignment.center,
                  child: const Icon(Icons.restaurant, size: 20, color: cInk),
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
                if (icon != null)
                  GestureDetector(
                    onTap: onIconTap,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        icon,
                        size: 20,
                        color: iconFilled ? cAccentStrong : (iconColor ?? cInk),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// Kartu ringkasan kuning / kartu informasi dengan judul serif + sub + aksi.
class InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? action;
  final Color fill;
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
    this.fill = cSoft,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: neuDecoration(color: fill, radius: radiusRow),
          child: Row(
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
              if (action != null) Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cOnAccent)),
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
