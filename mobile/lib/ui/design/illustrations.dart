import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Ilustrasi bulat generik untuk empty state.
Widget emptyIllustration(IconData icon) => Container(
      width: 120,
      height: 120,
      decoration: neuDecoration(color: cSoft, radius: radiusPill, strong: true),
      alignment: Alignment.center,
      child: Icon(icon, size: 48, color: cAccentStrong),
    );
