import 'package:flutter/material.dart';
import 'package:introduceme/introduceme.dart';

/// Shared app-level state for the example (theme mode, look preset, etc.).
final ValueNotifier<ThemeMode> exampleThemeMode = ValueNotifier(
  ThemeMode.system,
);

/// Global [ShowcaseLook] selected in Settings (null = no preset).
final ValueNotifier<ShowcaseLook?> exampleLook = ValueNotifier(null);

/// Invoked before replaying onboarding (switch Home tab + scroll to top).
VoidCallback? prepareOnboardingReplay;

/// Simulated membership flag driving the `branching-demo` tour's
/// `onDetermineNextStep` — see `screens/settings_screen.dart`.
final ValueNotifier<bool> exampleUserIsMember = ValueNotifier(false);
