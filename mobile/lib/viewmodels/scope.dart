import 'package:flutter/material.dart';

import 'app_viewmodel.dart';

class AppScope extends InheritedNotifier<AppViewModel> {
  const AppScope({super.key, required AppViewModel viewModel, required super.child})
      : super(notifier: viewModel);

  static AppViewModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
