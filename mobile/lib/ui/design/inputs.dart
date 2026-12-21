import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'scope.dart';

/// Search field dengan bayangan inset. Bisa diketik.
class SearchBox extends StatefulWidget {
  final String value;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;

  const SearchBox({super.key, this.value = '', this.hint = 'Cari', this.onChanged, this.onFilterTap});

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
            GestureDetector(
              onTap: widget.onFilterTap,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.tune, size: 20, color: cInk),
              ),
            ),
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
  final VoidCallback? onTrailingTap;

  const FormBox({
    super.key,
    required this.label,
    this.value = '',
    this.hint,
    this.error,
    this.onChanged,
    this.obscure = false,
    this.trailing,
    this.onTrailingTap,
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
                if (widget.trailing != null)
                  GestureDetector(onTap: widget.onTrailingTap, child: widget.trailing!),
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
  Widget build(BuildContext context) => Row(
        children: labels.map((label) {
          final on = label == active;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onTap?.call(label),
              child: Container(
                width: 76,
                height: 36,
                decoration: neuDecoration(color: on ? cAccent : cCanvas, radius: radiusChip),
                alignment: Alignment.center,
                child: Text(label, style: on ? AppTheme.chipActive : AppTheme.chip),
              ),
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
