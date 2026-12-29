import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import 'overlays/auth_gate.dart';
import '../viewmodels/scope.dart';

class ScreenShell extends StatelessWidget {
  final String? title;
  final bool back;
  final bool wordmark;
  final bool chef;
  final String? chefRoute;
  final bool tabs;
  final String? activeTab;
  final String? wallpaper;
  final List<Widget> children;

  const ScreenShell({
    super.key,
    this.title,
    this.back = false,
    this.wordmark = false,
    this.chef = false,
    this.chefRoute,
    this.tabs = false,
    this.activeTab,
    this.wallpaper,
    required this.children,
  });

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
                top: wallpaper == null,
                bottom: false,
                child: _frame(context, bottomInset),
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
        if (wallpaper != null) ...[
          Positioned.fill(
            child: Image.asset(
              wallpaper!,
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
            if (title != null || back || wordmark || chef)
              AppHeader(
                title: title,
                back: back,
                wordmark: wordmark,
                chef: chef,
                onChef: chefRoute == null
                    ? null
                    : () => Navigator.of(context).pushNamed(chefRoute!),
              )
            else
              const SizedBox(height: 76),
            if (vm.sessionRestorePending)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: inset),
                child: metaText('Belum tersinkron', size: 11),
              ),
            if (vm.domainLoading)
              const LinearProgressIndicator(
                minHeight: 3,
                color: cAccent,
                backgroundColor: cSurfaceMuted,
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  inset,
                  10,
                  inset,
                  (tabs ? 100 : 24) + bottomInset,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: double.infinity),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (tabs) FloatingTabBar(active: activeTab ?? 'Beranda', rootContext: context),
        const AuthGateWatcher(),
      ],
    );
  }

}

class AuthGateWatcher extends StatefulWidget {
  const AuthGateWatcher({super.key});

  @override
  State<AuthGateWatcher> createState() => _AuthGateWatcherState();
}

class _AuthGateWatcherState extends State<AuthGateWatcher> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.needsAuthGate && !_open) {
          _open = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            await showAuthGatePopup(context);
            if (!mounted) return;
            _open = false;
            vm.dismissAuthGate();
          });
        }
        return const SizedBox.shrink();
      },
    );
  }
}
