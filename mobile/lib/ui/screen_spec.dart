import 'package:flutter/material.dart';

typedef BlockBuilder = Widget Function(BuildContext context);

/// Satu layar = satu frame di design/dapur-kos.figcraft.
class ScreenSpec {
  final String title;
  final String? highlight;
  final String? lead;
  final String? header;
  final String? back;
  final bool tabs;
  final String? tab;
  final List<BlockBuilder> blocks;

  const ScreenSpec(
    this.title, {
    this.highlight,
    this.lead,
    this.header,
    this.back,
    this.tabs = false,
    this.tab,
    this.blocks = const [],
  });
}
