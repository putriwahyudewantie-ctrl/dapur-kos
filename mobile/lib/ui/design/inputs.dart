import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'spacing.dart';

/// Search field dengan tampilan inset. Jika [onTap] diisi, bertindak sebagai pemicu navigasi.
class SearchBox extends StatefulWidget {
  final String value;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Widget? innerTrailing;

  const SearchBox({
    super.key,
    this.value = '',
    this.hint = 'Cari',
    this.onChanged,
    this.onTap,
    this.trailing,
    this.innerTrailing,
  });

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant SearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && _c.text != widget.value) {
      _c.text = widget.value;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: neuDecoration(radius: radiusPill, insetShadow: true),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: cInk),
          const SizedBox(width: 14),
          Expanded(
            child: widget.onTap != null
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTap,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.value.isEmpty ? widget.hint : widget.value,
                        style: AppTheme.field.copyWith(color: widget.value.isEmpty ? cMuted : cInk),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                : TextField(
                    controller: _c,
                    onChanged: widget.onChanged,
                    style: AppTheme.field.copyWith(color: cInk),
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: AppTheme.field.copyWith(color: cMuted),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
          ),
          if (widget.onChanged != null && _c.text.isNotEmpty)
            Semantics(
              button: true,
              label: 'Hapus pencarian',
              child: IconButton(
                tooltip: 'Hapus pencarian',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: const Icon(Icons.close, size: 18, color: cMuted),
                onPressed: () {
                  _c.clear();
                  widget.onChanged?.call('');
                },
              ),
            ),
          if (widget.innerTrailing != null) widget.innerTrailing!,
        ],
      ),
    );

    if (widget.trailing == null) return field;
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: 12),
        widget.trailing!,
      ],
    );
  }
}

/// Field form: label 12 semi-bold, kotak 52 radius 16 (atau multiline), border merah saat error.
class FormBox extends StatefulWidget {
  final String label;
  final String value;
  final String? hint;
  final String? error;
  final ValueChanged<String>? onChanged;
  final bool obscure;
  final bool readOnly;
  final int maxLines;
  final TextInputType? keyboardType;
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
    this.readOnly = false,
    this.maxLines = 1,
    this.keyboardType,
    this.trailing,
    this.onTrailingTap,
  });

  @override
  State<FormBox> createState() => _FormBoxState();
}

class _FormBoxState extends State<FormBox> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant FormBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && _c.text != widget.value) {
      _c.text = widget.value;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null && widget.error!.isNotEmpty;
    final multiline = widget.maxLines > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTheme.label),
        gap(6),
        Container(
          constraints: BoxConstraints(minHeight: multiline ? 96 : 52),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: multiline ? 12 : 0),
          decoration: neuDecoration(
            radius: radiusChip,
            border: hasError ? cDanger : null,
            borderWidth: hasError ? 1.5 : 1,
          ),
          alignment: multiline ? Alignment.topLeft : Alignment.center,
          child: Row(
            crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: _c,
                  obscureText: widget.obscure,
                  readOnly: widget.readOnly,
                  maxLines: widget.obscure ? 1 : widget.maxLines,
                  keyboardType: widget.keyboardType,
                  onChanged: widget.onChanged,
                  style: AppTheme.field.copyWith(color: cInk),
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
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(widget.error!, style: const TextStyle(fontSize: 12, color: cDanger)),
          ),
      ],
    );
  }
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
        decoration: neuDecoration(color: cSurfaceMuted, radius: radiusPill, insetShadow: true),
        child: Row(
          children: options.map((o) {
            final on = o == active;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(o),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? cAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(radiusPill),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      o,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        color: on ? cOnAccent : cBody,
                        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                      ),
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
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(value > 1 ? value - 1 : 1),
            child: const SizedBox(width: 32, height: 32, child: Icon(Icons.remove, size: 20, color: cInk)),
          ),
          SizedBox(width: 28, child: Text('$value', textAlign: TextAlign.center, style: AppTheme.body)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(value + 1),
            child: const SizedBox(width: 32, height: 32, child: Icon(Icons.add, size: 20, color: cInk)),
          ),
        ],
      );
}
