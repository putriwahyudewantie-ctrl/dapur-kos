import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';
import 'screen_spec.dart';

/// View generik: satu layar = satu frame FigCraft 390×844.
/// Kanvas tetap dipakai supaya proporsi identik dengan prototype.
class DapurKosScreen extends StatelessWidget {
  final String route;
  final ScreenSpec spec;

  const DapurKosScreen({super.key, required this.route, required this.spec});

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => Scaffold(
        backgroundColor: cScrim,
        body: Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: frameWidth,
              height: frameHeight,
              child: spec.overlay == OverlayKind.none ? _frame(context) : _overlay(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame(BuildContext context) => Stack(
        children: [
          Container(color: cCanvas),
          Column(
            children: [
              const StatusBar(),
              if (spec.title != null || spec.back || spec.wordmark || spec.chef)
                AppHeader(
                  title: spec.title,
                  back: spec.back,
                  wordmark: spec.wordmark,
                  chef: spec.chef,
                )
              else
                const SizedBox(height: 76),
              SizedBox(
                height: spec.tabs ? 638 : 690,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: inset, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: spec.body(context),
                  ),
                ),
              ),
            ],
          ),
          if (spec.tabs) FloatingTabBar(active: spec.activeTab ?? 'Dapur', rootContext: context),
          const HomeIndicator(),
        ],
      );

  Widget _overlay(BuildContext context) => Stack(
        children: [
          Container(color: cCanvas),
          const StatusBar(),
          Positioned(
            top: 44,
            left: 0,
            right: 0,
            bottom: 0,
            child: spec.body(context).first,
          ),
          const HomeIndicator(),
        ],
      );
}
