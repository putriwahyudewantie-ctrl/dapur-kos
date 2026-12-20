import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../viewmodels/app_viewmodel.dart';

/// InheritedNotifier menggantikan provider package: View mendengar ViewModel.
class AppScope extends InheritedNotifier<AppViewModel> {
  const AppScope({
    super.key,
    required AppViewModel viewModel,
    required super.child,
  }) : super(notifier: viewModel);

  static AppViewModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

Widget textBlock(
  String text, {
  double size = 14,
  Color color = cBody,
  bool serif = false,
  bool bold = false,
  TextAlign align = TextAlign.left,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Text(
      text,
      textAlign: align,
      style: TextStyle(
        fontFamily: serif ? 'Georgia' : null,
        fontSize: size,
        color: color,
        fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
        height: 1.4,
      ),
    ),
  );
}

Widget fieldBlock(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        textBlock(label, size: 12, color: cInk, bold: true),
        const SizedBox(height: 6),
        Container(
          height: 52,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: cCanvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x142B2620)),
          ),
          child: Text(value, style: const TextStyle(fontSize: 14, color: cBody)),
        ),
      ],
    ),
  );
}

Widget buttonBlock(
  String label,
  String route, {
  bool primary = true,
  VoidCallback? action,
}) {
  return Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(
        width: double.infinity,
        height: primary ? 48 : 44,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary ? cAccent : cSurface,
            foregroundColor: primary ? cOnAccent : cInk,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusPill),
              side: primary ? BorderSide.none : const BorderSide(color: Color(0x142B2620)),
            ),
          ),
          onPressed: action ?? () => Navigator.of(context).pushNamed(route),
          child: Text(label, style: AppTheme.button),
        ),
      ),
    ),
  );
}

Widget linkBlock(
  String label,
  String route, {
  Color color = cBody,
  bool center = true,
  VoidCallback? action,
}) {
  return Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: action ?? () => Navigator.of(context).pushNamed(route),
        child: Text(
          label,
          textAlign: center ? TextAlign.center : TextAlign.left,
          style: TextStyle(fontSize: 12.5, color: color),
        ),
      ),
    ),
  );
}

Widget cardBlock(String title, String meta, String route) {
  return Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(route),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: cSurface,
            borderRadius: BorderRadius.circular(radiusCard),
            border: Border.all(color: const Color(0x0D2B2620)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTheme.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(meta, style: AppTheme.meta, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget chipsBlock(List<({String label, String route})> chips) {
  return Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        children: chips
            .map(
              (c) => ActionChip(
                label: Text(c.label, style: const TextStyle(fontSize: 12)),
                backgroundColor: cSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0x142B2620)),
                ),
                onPressed: () => Navigator.of(context).pushNamed(c.route),
              ),
            )
            .toList(),
      ),
    ),
  );
}

Widget bannerBlock(String text, {bool danger = false}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: danger ? cDangerSoft : cSoft,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(text, style: AppTheme.body.copyWith(fontSize: 12.5)),
  );
}

Widget tableBlock(List<String> headers, List<List<String>> rows) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: cSurface,
      borderRadius: BorderRadius.circular(radiusCard),
      border: Border.all(color: const Color(0x142B2620)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: headers
              .map((h) => Expanded(child: Text(h, style: const TextStyle(fontSize: 11, color: cMuted))))
              .toList(),
        ),
        const Divider(height: 20),
        ...rows.map(
          (r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: r
                  .map((cell) => Expanded(child: Text(cell, style: const TextStyle(fontSize: 12.5, color: cInk))))
                  .toList(),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget segmentedBlock(List<String> options, String active, String route) {
  return Builder(
    builder: (context) => Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: cSurfaceMuted, borderRadius: BorderRadius.circular(radiusPill)),
      child: Row(
        children: options
            .map(
              (o) => Expanded(
                child: InkWell(
                  onTap: () => Navigator.of(context).pushNamed(route),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: o == active ? cAccent : Colors.transparent,
                      borderRadius: BorderRadius.circular(radiusPill),
                    ),
                    child: Text(
                      o,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: o == active ? cOnAccent : cBody,
                        fontWeight: o == active ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    ),
  );
}
