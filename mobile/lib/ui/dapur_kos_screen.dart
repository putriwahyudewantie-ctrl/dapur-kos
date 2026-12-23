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
              child: SingleChildScrollView(
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Center(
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
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _frame(BuildContext context) => Stack(
        children: [
          Container(color: cCanvas),
          if (spec.wallpaper != null) ...[
            Positioned.fill(
              child: Image.asset(
                spec.wallpaper!,
                width: frameWidth,
                height: frameHeight,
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
              SizedBox(
                height: spec.tabs ? 682 : 768,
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
          if (spec.tabs) FloatingTabBar(active: spec.activeTab ?? 'Beranda', rootContext: context),
        ],
      );

  Widget _overlay(BuildContext context) => Stack(
        children: [
          Container(color: cCanvas),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            child: spec.body(context).first,
          ),
        ],
      );
}
