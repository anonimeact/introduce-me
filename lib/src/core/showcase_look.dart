import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Named visual preset for tooltip, action buttons, and target highlight.
enum ShowcaseLook {
  /// Material 3 — uses the host app's [ColorScheme].
  material,

  /// Cupertino-inspired frosted glass tooltip.
  ios,

  /// Glassmorphism with backdrop blur.
  glass,

  /// Soft-UI dual-shadow neumorphic panel.
  neumorphism,

  /// Bold flat colors with hard offset shadow.
  retro,

  /// Sharp corners, thick borders, high-contrast accents.
  neoBrutalism,
}

/// Resolved concrete styling for a [ShowcaseLook].
class ShowcaseLookStyle {
  const ShowcaseLookStyle({
    required this.tooltipBackgroundColor,
    required this.tooltipBorderRadius,
    this.tooltipBorder,
    required this.tooltipShadows,
    required this.textColor,
    this.enableGlassEffect = false,
    this.glassBlurSigma = 12,
    required this.filledButtonBackgroundColor,
    required this.filledButtonForegroundColor,
    required this.textButtonForegroundColor,
    required this.buttonShape,
    this.buttonBorder,
    this.targetBorderRadius,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth = 0,
  });

  final Color tooltipBackgroundColor;
  final BorderRadius tooltipBorderRadius;
  final BoxBorder? tooltipBorder;
  final List<BoxShadow> tooltipShadows;
  final Color textColor;
  final bool enableGlassEffect;
  final double glassBlurSigma;
  final Color filledButtonBackgroundColor;
  final Color filledButtonForegroundColor;
  final Color textButtonForegroundColor;
  final OutlinedBorder buttonShape;
  final BoxBorder? buttonBorder;
  final BorderRadius? targetBorderRadius;
  final Color? targetHighlightBorderColor;
  final double targetHighlightBorderWidth;

  /// Resolves styling for [look] using [context] (needed for [material]).
  static ShowcaseLookStyle resolve(BuildContext context, ShowcaseLook look) {
    final brightness = Theme.of(context).brightness;
    return switch (look) {
      ShowcaseLook.material => _material(context),
      ShowcaseLook.ios => _ios(brightness),
      ShowcaseLook.glass => _glass(),
      ShowcaseLook.neumorphism => _neumorphism(brightness),
      ShowcaseLook.retro => _retro(brightness),
      ShowcaseLook.neoBrutalism => _neoBrutalism(brightness),
    };
  }

  static ShowcaseLookStyle _material(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ShowcaseLookStyle(
      tooltipBackgroundColor: scheme.surfaceContainerHigh,
      tooltipBorderRadius: BorderRadius.circular(16),
      tooltipShadows: [
        BoxShadow(
          color: scheme.shadow.withValues(alpha: 0.15),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
      textColor: scheme.onSurface,
      filledButtonBackgroundColor: scheme.primary,
      filledButtonForegroundColor: scheme.onPrimary,
      textButtonForegroundColor: scheme.primary,
      buttonShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  static ShowcaseLookStyle _ios(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ShowcaseLookStyle(
      tooltipBackgroundColor: isDark
          ? const Color(0xD92C2C2E) // iOS elevated dark, ~85% opacity
          : const Color(0xF5FFFFFF), // frosted white, ~96% opacity
      tooltipBorderRadius: BorderRadius.circular(14),
      tooltipBorder: Border.all(
        color: isDark ? const Color(0x33FFFFFF) : const Color(0x1F000000),
        width: 0.5,
      ),
      tooltipShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
      textColor: isDark
          ? CupertinoColors.label.darkColor
          : CupertinoColors.label.color,
      enableGlassEffect: true,
      glassBlurSigma: 24,
      filledButtonBackgroundColor: CupertinoColors.activeBlue,
      filledButtonForegroundColor: Colors.white,
      textButtonForegroundColor: CupertinoColors.activeBlue,
      buttonShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      targetHighlightBorderColor: isDark
          ? Colors.white.withValues(alpha: 0.75)
          : Colors.white.withValues(alpha: 0.9),
      targetHighlightBorderWidth: 1.5,
    );
  }

  static ShowcaseLookStyle _glass() {
    return const ShowcaseLookStyle(
      tooltipBackgroundColor: Color(0x26FFFFFF),
      tooltipBorderRadius: BorderRadius.all(Radius.circular(20)),
      tooltipShadows: [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ],
      textColor: Colors.white,
      enableGlassEffect: true,
      glassBlurSigma: 16,
      filledButtonBackgroundColor: Color(0x1FFFFFFF),
      filledButtonForegroundColor: Colors.white,
      textButtonForegroundColor: Colors.white,
      buttonShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      buttonBorder: Border.fromBorderSide(
        BorderSide(color: Color(0x4DFFFFFF)),
      ),
      targetHighlightBorderColor: Color(0x80FFFFFF),
      targetHighlightBorderWidth: 1,
    );
  }

  static ShowcaseLookStyle _neumorphism(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF2E2E2E) : const Color(0xFFE0E5EC);
    final highlight =
        isDark ? const Color(0xFF3A3A3A) : const Color(0xFFFFFFFF);
    final shadow = isDark ? const Color(0xFF1A1A1A) : const Color(0xFFA3B1C6);
    return ShowcaseLookStyle(
      tooltipBackgroundColor: bg,
      tooltipBorderRadius: BorderRadius.circular(20),
      tooltipShadows: [
        BoxShadow(
            color: highlight, offset: const Offset(-6, -6), blurRadius: 12),
        BoxShadow(color: shadow, offset: const Offset(6, 6), blurRadius: 12),
      ],
      textColor: isDark ? Colors.white70 : const Color(0xFF4A5568),
      filledButtonBackgroundColor: bg,
      filledButtonForegroundColor:
          isDark ? Colors.white70 : const Color(0xFF4A5568),
      textButtonForegroundColor:
          isDark ? Colors.white54 : const Color(0xFF718096),
      buttonShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  static ShowcaseLookStyle _retro(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ShowcaseLookStyle(
      tooltipBackgroundColor:
          isDark ? const Color(0xFF2B1B4D) : const Color(0xFFFFF8E7),
      tooltipBorderRadius: BorderRadius.circular(2),
      tooltipBorder: Border.all(color: Colors.black, width: 2.5),
      tooltipShadows: const [
        BoxShadow(color: Colors.black, offset: Offset(6, 6), blurRadius: 0),
      ],
      textColor: isDark ? const Color(0xFFFFF8E7) : Colors.black87,
      filledButtonBackgroundColor:
          isDark ? const Color(0xFFFF6B6B) : const Color(0xFFFF6B6B),
      filledButtonForegroundColor: Colors.black,
      textButtonForegroundColor: Colors.black87,
      buttonShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
      ),
      buttonBorder: Border.all(color: Colors.black, width: 2),
      targetHighlightBorderColor: Colors.black,
      targetHighlightBorderWidth: 3,
    );
  }

  static ShowcaseLookStyle _neoBrutalism(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ShowcaseLookStyle(
      tooltipBackgroundColor:
          isDark ? const Color(0xFF1A1A1A) : const Color(0xFFFFE347),
      tooltipBorderRadius: BorderRadius.zero,
      tooltipBorder: Border.all(color: Colors.black, width: 3),
      tooltipShadows: const [
        BoxShadow(color: Colors.black, offset: Offset(8, 8), blurRadius: 0),
      ],
      textColor: isDark ? const Color(0xFFFFE347) : Colors.black,
      filledButtonBackgroundColor:
          isDark ? const Color(0xFFFF6B9D) : const Color(0xFF4D96FF),
      filledButtonForegroundColor: Colors.black,
      textButtonForegroundColor: Colors.black,
      buttonShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      buttonBorder: Border.all(color: Colors.black, width: 3),
      targetHighlightBorderColor: Colors.black,
      targetHighlightBorderWidth: 4,
    );
  }
}
