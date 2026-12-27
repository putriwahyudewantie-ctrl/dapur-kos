import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'chrome.dart';
import 'spacing.dart';

class SelectOption<T> {
  final T value;
  final String label;

  const SelectOption(this.value, this.label);
}

class SelectBox<T> extends StatelessWidget {
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String? label;
  final String? hint;

  const SelectBox({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.label,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveValue = options.any((o) => o.value == value)
        ? value
        : (options.isEmpty ? null : options.first.value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          metaText(label!, color: cInk),
          gap(6),
        ],
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: neuDecoration(radius: 14, insetShadow: true),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: effectiveValue,
              hint: hint == null ? null : Text(hint!, style: AppTheme.hint),
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: cInk),
              dropdownColor: cSurface,
              borderRadius: BorderRadius.circular(14),
              style: AppTheme.body.copyWith(color: cInk),
              items: options
                  .map(
                    (o) => DropdownMenuItem<T>(
                      value: o.value,
                      child: Text(o.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: options.isEmpty
                  ? null
                  : (v) {
                      if (v != null) onChanged(v);
                    },
            ),
          ),
        ),
      ],
    );
  }
}
