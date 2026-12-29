import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'ui/common.dart';
import 'ui/routes.dart';
import 'viewmodels/app_viewmodel.dart';
import 'viewmodels/scope.dart';

class DapurKosApp extends StatefulWidget {
  final AppViewModel? viewModel;

  const DapurKosApp({super.key, this.viewModel});

  @override
  State<DapurKosApp> createState() => _DapurKosAppState();
}

class _DapurKosAppState extends State<DapurKosApp> with WidgetsBindingObserver {
  late final AppViewModel _viewModel = widget.viewModel ?? AppViewModel();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final Completer<void> _ready = Completer<void>();
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
      await _ready.future;
      await _handleAuthLink(uri);
    });
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      if (widget.viewModel == null && !results.contains(ConnectivityResult.none)) {
        unawaited(_viewModel.syncNow());
        unawaited(_viewModel.refreshCatalogSnapshot());
      }
    });
    _initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.viewModel == null) {
      unawaited(_viewModel.syncNow());
      unawaited(_viewModel.refreshCatalogSnapshot());
    }
  }

  Future<void> _initialize() async {
    _ready.complete();
    if (widget.viewModel == null) {
      await _viewModel.loadSnapshot();
      unawaited(_viewModel.refreshCatalogSnapshot());
    }
    if (await _viewModel.hasToken()) {
      unawaited(_viewModel.restoreSession());
    } else {
      unawaited(_viewModel.loadCatalog());
    }
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) await _handleAuthLink(initialLink);
    } catch (_) {}
  }

  Future<void> _handleAuthLink(Uri uri) async {
    final route = await _viewModel.handleAuthDeepLink(uri);
    if (route != null) _goTo(route);
  }

  void _goTo(String route) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(route, (_) => false);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _linkSubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      viewModel: _viewModel,
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Dapur Kos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.data,
        initialRoute: 'Splash',
        routes: appRoutes,
        builder: (context, child) => Stack(
          children: [
            child ?? const SizedBox.shrink(),
            ListenableBuilder(
              listenable: _viewModel,
              builder: (_, _) => Stack(
                children: [
                  SuccessToast(
                    message: _viewModel.toast,
                    onDismiss: _viewModel.clearToast,
                  ),
                  DomainErrorToast(
                    message: _viewModel.domainError,
                    onDismiss: _viewModel.clearDomainError,
                    onRetry: _viewModel.hasDomainRetry ? _viewModel.retryDomain : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
