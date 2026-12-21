import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../viewmodels/app_viewmodel.dart';

/// InheritedNotifier — View mendengar ViewModel (tetap MVVM, tanpa package).
class AppScope extends InheritedNotifier<AppViewModel> {
  const AppScope({super.key, required AppViewModel viewModel, required super.child})
      : super(notifier: viewModel);

  static AppViewModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

Widget gap(double height) => SizedBox(height: height);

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

/// Tombol pil: kuning (48/56) atau sekunder (44), dengan bayangan ganda.
class NeuButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final double height;
  final bool dangerText;
  final Color fill;
  final TextStyle? textStyle;

  const NeuButton(
    this.label, {
    super.key,
    this.onTap,
    this.primary = true,
    this.height = 48,
    this.dangerText = false,
    this.fill = cAccent,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: height,
        child: Material(
          color: primary ? fill : cCanvas,
          borderRadius: BorderRadius.circular(radiusPill),
          child: InkWell(
            borderRadius: BorderRadius.circular(radiusPill),
            onTap: onTap,
            child: Container(
              decoration: neuDecoration(color: primary ? fill : cCanvas, radius: radiusPill),
              alignment: Alignment.center,
              child: Text(
                label,
                style: textStyle ??
                    (primary
                        ? AppTheme.button
                        : AppTheme.buttonSecondary.copyWith(color: dangerText ? cDanger : cInk)),
              ),
            ),
          ),
        ),
      );
}

class NeuLink extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final TextAlign align;

  const NeuLink(this.label, {super.key, this.onTap, this.color = cBody, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(label, textAlign: align, style: AppTheme.link.copyWith(color: color)),
        ),
      );
}

/// Banner lembut: kuning (#FBE7B6), peringatan (#F7E3DC), atau sage.
class SoftBanner extends StatelessWidget {
  final String text;
  final SoftBannerKind kind;
  final VoidCallback? onTap;
  final double radius;

  const SoftBanner(this.text, {super.key, this.kind = SoftBannerKind.soft, this.onTap, this.radius = radiusChip});

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      SoftBannerKind.danger => cDangerSoft,
      SoftBannerKind.sage => cSoft,
      SoftBannerKind.soft => cSoft,
    };
    final textColor = switch (kind) {
      SoftBannerKind.danger => cDanger,
      SoftBannerKind.sage => cSage,
      SoftBannerKind.soft => cBody,
    };
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
        child: Text(text, style: AppTheme.sub.copyWith(color: textColor)),
      ),
    );
  }
}

enum SoftBannerKind { soft, danger, sage }

/// Chip status kecil di baris stok.
class StatusChip extends StatelessWidget {
  final String label;
  final StatusKind kind;

  const StatusChip(this.label, {super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      StatusKind.soon => cAccentStrong,
      StatusKind.danger => cDanger,
      StatusKind.safe => cSage,
    };
    final fill = kind == StatusKind.danger ? cDangerSoft : cSoft;
    return Container(
      width: 102,
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: neuDecoration(color: fill, radius: radiusPill),
      alignment: Alignment.center,
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

enum StatusKind { soon, danger, safe }

/// Badge kecil (mis. "Perkiraan · 2 hari lagi").
class SoftBadge extends StatelessWidget {
  final String label;
  const SoftBadge(this.label, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: neuDecoration(color: cSoft, radius: radiusPill),
        alignment: Alignment.center,
        child: Text(label, style: AppTheme.badge.copyWith(color: cAccentStrong)),
      );
}

/// Search field dengan bayangan inset. Bisa diketik.
class SearchBox extends StatefulWidget {
  final String value;
  final String hint;
  final ValueChanged<String>? onChanged;

  const SearchBox({super.key, this.value = '', this.hint = 'Cari', this.onChanged});

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 19),
        decoration: BoxDecoration(
          color: cCanvas,
          borderRadius: BorderRadius.circular(radiusPill),
          boxShadow: neuShadow(insetShadow: true),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: cInk),
            const SizedBox(width: 19),
            Expanded(
              child: TextField(
                controller: _c,
                onChanged: widget.onChanged,
                style: AppTheme.field,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppTheme.field.copyWith(color: cMuted),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            const Icon(Icons.tune, size: 20, color: cInk),
          ],
        ),
      );
}

/// Field form: label 12 semi-bold, kotak 52 radius 16, helper/error 12.
class FormBox extends StatefulWidget {
  final String label;
  final String value;
  final String? hint;
  final String? error;
  final ValueChanged<String>? onChanged;
  final bool obscure;
  final Widget? trailing;

  const FormBox({
    super.key,
    required this.label,
    this.value = '',
    this.hint,
    this.error,
    this.onChanged,
    this.obscure = false,
    this.trailing,
  });

  @override
  State<FormBox> createState() => _FormBoxState();
}

class _FormBoxState extends State<FormBox> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: AppTheme.label),
          gap(6),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: neuDecoration(radius: radiusChip),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _c,
                    obscureText: widget.obscure,
                    onChanged: widget.onChanged,
                    style: AppTheme.field,
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: AppTheme.field.copyWith(color: cMuted),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                if (widget.trailing != null) widget.trailing!,
              ],
            ),
          ),
          if (widget.error != null && widget.error!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(widget.error!, style: const TextStyle(fontSize: 12, color: cDanger)),
            ),
        ],
      );
}

/// Filter chip 36px radius 16; aktif kuning penuh.
class FilterChips extends StatelessWidget {
  final List<String> labels;
  final String active;
  final ValueChanged<String>? onTap;

  const FilterChips({super.key, required this.labels, required this.active, this.onTap});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: labels.map((label) {
          final on = label == active;
          return GestureDetector(
            onTap: () => onTap?.call(label),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: neuDecoration(color: on ? cAccent : cCanvas, radius: radiusChip),
              alignment: Alignment.center,
              child: Text(label, style: on ? AppTheme.chipActive : AppTheme.chip),
            ),
          );
        }).toList(),
      );
}

/// Segmented control 44px; perubahan benar-benar mengubah state via [onChanged].
class Segmented extends StatelessWidget {
  final List<String> options;
  final String active;
  final ValueChanged<String> onChanged;
  final double height;

  const Segmented({super.key, required this.options, required this.active, required this.onChanged, this.height = 44});

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: cSurfaceMuted, borderRadius: BorderRadius.circular(radiusPill)),
        child: Row(
          children: options.map((o) {
            final on = o == active;
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(o),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? cAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(radiusPill),
                  ),
                  child: Text(
                    o,
                    style: TextStyle(
                      fontSize: 12,
                      color: on ? cOnAccent : cBody,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
}

/// Stepper porsi − value +.
class PortionStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const PortionStepper({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () => onChanged(value > 1 ? value - 1 : 1),
            child: const SizedBox(width: 32, height: 32, child: Icon(Icons.remove, size: 20, color: cInk)),
          ),
          SizedBox(width: 28, child: Text('$value', textAlign: TextAlign.center, style: AppTheme.body)),
          GestureDetector(
            onTap: () => onChanged(value + 1),
            child: const SizedBox(width: 32, height: 32, child: Icon(Icons.add, size: 20, color: cInk)),
          ),
        ],
      );
}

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
  final VoidCallback? onTap;

  const ListRow({super.key, required this.title, required this.meta, this.icon, this.iconColor, this.onTap});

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
                if (icon != null) Icon(icon, size: 20, color: iconColor ?? cInk),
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

/// Sheet untuk overlay: latar terang, sheet radius atas 28, handle, header.
class SheetScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onClose;
  final double height;

  const SheetScaffold({super.key, required this.title, required this.children, this.onClose, this.height = 690});

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: Container(color: cScrim)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: height,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              decoration: const BoxDecoration(
                color: cCanvas,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(width: 36, height: 4, decoration: BoxDecoration(color: cSurfaceMuted, borderRadius: BorderRadius.circular(2))),
                  ),
                  gap(16),
                  SizedBox(
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(title, style: const TextStyle(fontFamily: 'Georgia', fontSize: 20, color: cInk)),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 20, color: cInk),
                            onPressed: onClose ?? () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  gap(16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

/// Dialog konfirmasi dua tombol.
class ConfirmDialog extends StatelessWidget {
  final String title;
  final String body;
  final String secondary;
  final String primary;
  final VoidCallback? onSecondary;
  final VoidCallback? onPrimary;
  final bool dangerPrimary;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.secondary,
    required this.primary,
    this.onSecondary,
    this.onPrimary,
    this.dangerPrimary = false,
  });

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: Container(color: cScrim)),
          Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(20),
              decoration: neuDecoration(radius: radiusCard, strong: true),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Georgia', fontSize: 20, color: cInk)),
                  gap(10),
                  metaText(body),
                  gap(20),
                  Row(
                    children: [
                      Expanded(child: NeuButton(secondary, primary: false, height: 44, onTap: onSecondary ?? () => Navigator.of(context).pop())),
                      const SizedBox(width: 10),
                      Expanded(child: NeuButton(primary, primary: false, height: 44, dangerText: dangerPrimary, onTap: onPrimary)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class ToastPill extends StatelessWidget {
  final String message;
  final VoidCallback? onDone;

  const ToastPill({super.key, required this.message, this.onDone});

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: Container(color: cScrim.withValues(alpha: 0.6))),
          Positioned(
            left: 24,
            right: 24,
            bottom: 100,
            child: GestureDetector(
              onTap: onDone ?? () => Navigator.of(context).pop(),
              child: Container(
                height: 44,
                decoration: BoxDecoration(color: cInk, borderRadius: BorderRadius.circular(radiusPill)),
                alignment: Alignment.center,
                child: Text(message, style: const TextStyle(fontSize: 13, color: cCanvas)),
              ),
            ),
          ),
        ],
      );
}

/// Ilustrasi bulat generik untuk empty state.
Widget emptyIllustration(IconData icon) => Container(
      width: 120,
      height: 120,
      decoration: neuDecoration(color: cSoft, radius: radiusPill, strong: true),
      alignment: Alignment.center,
      child: Icon(icon, size: 48, color: cAccentStrong),
    );

/// Ilustrasi Splash: lingkaran kuning, panci, tutup, dua daun.
class SplashIllustration extends StatelessWidget {
  const SplashIllustration({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        height: 160,
        child: Stack(
          children: [
            Positioned.fill(child: Container(decoration: neuDecoration(color: cSoft, radius: radiusPill))),
            Positioned(
              left: 35,
              top: 38,
              child: Container(
                width: 90,
                height: 66,
                decoration: neuDecoration(color: cAccent, radius: radiusPill),
              ),
            ),
            Positioned(
              left: 30,
              top: 28,
              child: Container(width: 100, height: 12, decoration: BoxDecoration(color: cOnAccent, borderRadius: BorderRadius.circular(radiusPill))),
            ),
            const Positioned(left: 0, top: 26, child: Icon(Icons.eco, size: 36, color: cSage)),
            const Positioned(right: 0, bottom: 12, child: Icon(Icons.eco, size: 36, color: cSage)),
          ],
        ),
      );
}
