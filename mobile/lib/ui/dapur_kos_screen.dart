import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import 'screen_spec.dart';

/// View generik: satu layar = satu ScreenSpec. Mendengar AppViewModel.
class DapurKosScreen extends StatelessWidget {
  final String route;
  final ScreenSpec spec;

  const DapurKosScreen({super.key, required this.route, required this.spec});

  @override
  Widget build(BuildContext context) {
    final viewModel = AppScope.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Scaffold(
        backgroundColor: cCanvas,
        body: SafeArea(
          child: Column(
            children: [
              _statusBar(),
              _header(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: inset, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spec.title, style: AppTheme.display),
                      if (spec.highlight != null) Text(spec.highlight!, style: AppTheme.displayAccent),
                      if (spec.lead != null) ...[const SizedBox(height: 10), textBlock(spec.lead!)],
                      const SizedBox(height: 14),
                      ...spec.blocks.map((b) => b(context)),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
              if (spec.tabs) _tabBar(context, spec.tab),
              _homeIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBar() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
      child: Row(
        children: [
          Text('15:16', style: TextStyle(fontSize: 12, color: cInk)),
          Spacer(),
          Icon(Icons.signal_cellular_4_bar, size: 13, color: cInk),
          SizedBox(width: 4),
          Icon(Icons.wifi, size: 13, color: cInk),
          SizedBox(width: 4),
          Icon(Icons.battery_full, size: 15, color: cInk),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final title = spec.header ?? (spec.back != null ? route : null);
    if (title == null && spec.back == null) return const SizedBox(height: 12);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (spec.back != null)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, size: 20),
                  color: cInk,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            if (title != null) Text(title, style: AppTheme.header),
          ],
        ),
      ),
    );
  }

  Widget _tabBar(BuildContext context, String? active) {
    const tabs = [
      (label: 'Dapur', route: 'Stok', icon: Icons.home),
      (label: 'Resep', route: 'Resep', icon: Icons.menu_book),
      (label: 'Rencana', route: 'Rencana', icon: Icons.calendar_month),
      (label: 'Profil', route: 'Profil', icon: Icons.person),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 68,
      decoration: BoxDecoration(
        color: cSurface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0x142B2620)),
      ),
      child: Row(
        children: tabs
            .map(
              (t) => Expanded(
                child: InkWell(
                  onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(t.route, (_) => false),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(t.icon, size: 20, color: active == t.label ? cInk : cMuted),
                      const SizedBox(height: 3),
                      Text(t.label, style: TextStyle(fontSize: 11, color: active == t.label ? cInk : cMuted)),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _homeIndicator() {
    return Container(
      width: 120,
      height: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: cInk.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(radiusPill),
      ),
    );
  }
}
