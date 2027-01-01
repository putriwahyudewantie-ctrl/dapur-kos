import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import 'overlays/popups.dart';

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
                  colors: [Color(0x00FAF8F2), cCanvas],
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
            if (vm.syncStatusText != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: inset),
                child: metaText(vm.syncStatusText!, size: 11),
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
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final contentWidth = constraints.maxWidth > 1120 ? 1120.0 : constraints.maxWidth;
                    return Center(
                      child: SizedBox(
                        width: contentWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: children,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        if (tabs) FloatingTabBar(active: activeTab ?? 'Beranda', rootContext: context),
        const AuthRouteWatcher(),
      ],
    );
  }

}

class AuthRouteWatcher extends StatefulWidget {
  const AuthRouteWatcher({super.key});

  @override
  State<AuthRouteWatcher> createState() => _AuthRouteWatcherState();
}

class _AuthRouteWatcherState extends State<AuthRouteWatcher> {
  static const _authRoutes = {
    'Masuk',
    'Daftar',
    'Masuk — email belum terdaftar',
    'Daftar — email sudah dipakai',
    'Lupa kata sandi',
    'Verifikasi email',
    'Atur ulang kata sandi',
  };

  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final routeName = ModalRoute.of(context)?.settings.name;
        if (vm.authRoutePending && !_open && !_authRoutes.contains(routeName)) {
          _open = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            final navigator = Navigator.of(context);
            final goLogin = await showAppPopup<bool>(
              context,
              builder: (dialogContext) => ConfirmDialog(
                title: 'Masuk dulu yuk',
                body:
                    'Untuk menyimpan perubahan seperti stok, rencana, atau favorit, kamu perlu masuk atau daftar akun dulu.',
                secondary: 'Nanti saja',
                primary: 'Masuk',
                primaryAccent: true,
                onSecondary: () => Navigator.of(dialogContext).pop(false),
                onPrimary: () => Navigator.of(dialogContext).pop(true),
              ),
            );
            if (!mounted) return;
            if (goLogin == true) {
              await navigator.pushNamed('Masuk');
              if (!mounted) return;
            }
            _open = false;
            if (vm.authRoutePending && !vm.loggedIn) vm.cancelAuthRoute();
          });
        }
        return const SizedBox.shrink();
      },
    );
  }
}
