import 'package:flutter/material.dart';

/// Shared app-level state for the example (theme mode, etc.).
final ValueNotifier<ThemeMode> exampleThemeMode = ValueNotifier(
  ThemeMode.system,
);
