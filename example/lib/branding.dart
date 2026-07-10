import 'package:flutter/material.dart';

/// Branding assets for package owner [anonimeact](https://github.com/anonimeact).
abstract final class AnonimeactBranding {
  static const appIcon = 'assets/branding/anonimeact.png';
  static const logoSmall = 'assets/branding/logo_anonimeact_small.png';

  /// Primary brand cyan from anonimeact identity.
  static const primaryCyan = Color(0xFF00BFFF);

  static Widget logoSmallImage({double height = 28}) {
    return Image.asset(
      logoSmall,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'anonimeact',
    );
  }
}
