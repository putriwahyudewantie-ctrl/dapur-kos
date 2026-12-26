import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import 'screen_spec.dart';

class DapurKosScreen extends StatelessWidget {
  final String route;
  final ScreenSpec spec;

  const DapurKosScreen({super.key, required this.route, required this.spec});

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => Scaffold(
        backgroundColor: cCanvas,
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final keyboard = MediaQuery.viewInsetsOf(context).bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: keyboard),
              child: SafeArea(
                top: spec.wallpaper == null,
                bottom: false,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (spec.overlay == OverlayKind.none)
                      _frame(context, bottomInset)
                    else
                      _overlay(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _frame(BuildContext context, double bottomInset) {
    final vm = AppScope.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: cCanvas),
        if (spec.wallpaper != null) ...[
          Positioned.fill(
            child: Image.asset(
              spec.wallpaper!,
              fit: BoxFit.cover,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00FAF1E8), cCanvas],
                  stops: [0.355, 0.663],
                ),
              ),
            ),
          ),
        ],
        Column(
          children: [
            if (spec.title != null || spec.back || spec.wordmark || spec.chef)
              AppHeader(
                title: spec.title,
                back: spec.back,
                wordmark: spec.wordmark,
                chef: spec.chef,
                onChef: spec.chefRoute == null
                    ? null
                    : () => Navigator.of(context).pushNamed(spec.chefRoute!),
              )
            else
              const SizedBox(height: 76),
            if (vm.domainLoading)
              const LinearProgressIndicator(minHeight: 3, color: cAccent, backgroundColor: cSurfaceMuted),
            if (vm.domainError != null && vm.domainError!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(inset, 0, inset, 8),
                child: SoftBanner(
                  '${vm.domainError!} · Ketuk untuk coba lagi.',
                  kind: SoftBannerKind.danger,
                  onTap: vm.retryDomain,
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(inset, 10, inset, (spec.tabs ? 100 : 24) + bottomInset),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: double.infinity),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: spec.body(context),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (spec.tabs) FloatingTabBar(active: spec.activeTab ?? 'Beranda', rootContext: context),
      ],
    );
  }

  Widget _overlay(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          Container(color: cCanvas),
          Positioned.fill(child: spec.body(context).first),
        ],
      );
}
