import 'package:flutter/material.dart';

import '../../viewmodels/app_viewmodel.dart';

/// InheritedNotifier — View mendengar ViewModel (tetap MVVM, tanpa package).
class AppScope extends InheritedNotifier<AppViewModel> {
  const AppScope({super.key, required AppViewModel viewModel, required super.child})
      : super(notifier: viewModel);

  static AppViewModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

Widget gap(double height) => SizedBox(height: height);
