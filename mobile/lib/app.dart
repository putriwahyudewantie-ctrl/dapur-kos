import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'ui/common.dart';
import 'ui/screens.dart';
import 'viewmodels/app_viewmodel.dart';

/// Entry point aplikasi — MVVM:
/// Model  : lib/data/models.dart + repository.dart
/// ViewModel: lib/viewmodels/app_viewmodel.dart
/// View   : lib/ui/screens.dart + common.dart
class DapurKosApp extends StatefulWidget {
  final AppViewModel? viewModel;

  const DapurKosApp({super.key, this.viewModel});

  @override
  State<DapurKosApp> createState() => _DapurKosAppState();
}

class _DapurKosAppState extends State<DapurKosApp> {
  late final AppViewModel _viewModel = widget.viewModel ?? AppViewModel();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      viewModel: _viewModel,
      child: MaterialApp(
        title: 'Dapur Kos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.data,
        initialRoute: 'Splash',
        routes: {
          for (final entry in screens.entries)
            entry.key: (_) => DapurKosScreen(route: entry.key, spec: entry.value),
        },
      ),
    );
  }
}
