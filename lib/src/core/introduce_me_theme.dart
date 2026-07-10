import 'package:flutter/material.dart';

import 'showcase_look.dart';

/// Theme extension for Introduce Me defaults (dark mode aware).
@immutable
class IntroduceMeTheme extends ThemeExtension<IntroduceMeTheme> {
  const IntroduceMeTheme({
    this.barrierColor = const Color(0x99000000),
    this.overlayOpacity = 1.0,
    this.blurValue = 0,
    this.tooltipBackgroundColor = const Color(0xFF1E1E2E),
    this.textColor,
    this.titleTextStyle,
    this.descriptionTextStyle,
    this.tooltipBorderRadius = const BorderRadius.all(Radius.circular(12)),
    this.tooltipPadding = const EdgeInsets.all(16),
    this.toolTipMargin = const EdgeInsets.all(14),
    this.targetTooltipGap = 12,
    this.targetPadding = EdgeInsets.zero,
    this.targetBorderRadius,
    this.showArrow = true,
    this.animationDuration = const Duration(milliseconds: 300),
    this.glassBlurSigma = 12,
    this.enableGlassEffect = false,
    this.targetShapeBorder,
    this.overlayPadding = EdgeInsets.zero,
    this.look,
  });

  final Color barrierColor;
  final double overlayOpacity;
  final double blurValue;
  final Color tooltipBackgroundColor;
  final Color? textColor;
  final TextStyle? titleTextStyle;
  final TextStyle? descriptionTextStyle;
  final BorderRadius tooltipBorderRadius;
  final EdgeInsets tooltipPadding;
  final EdgeInsets toolTipMargin;
  final double targetTooltipGap;
  final EdgeInsets targetPadding;
  final BorderRadius? targetBorderRadius;
  final bool showArrow;
  final Duration animationDuration;
  final double glassBlurSigma;
  final bool enableGlassEffect;
  final ShapeBorder? targetShapeBorder;
  final EdgeInsets overlayPadding;

  /// Global default visual preset for all steps in this theme.
  final ShowcaseLook? look;

  /// Reads [IntroduceMeTheme] from [context], falling back to defaults.
  static IntroduceMeTheme of(BuildContext context) {
    return Theme.of(context).extension<IntroduceMeTheme>() ??
        const IntroduceMeTheme();
  }

  Color resolveBarrierColor({Color? override, double? opacityOverride}) {
    final base = override ?? barrierColor;
    final opacity = (opacityOverride ?? overlayOpacity).clamp(0.0, 1.0);
    return base.withValues(alpha: base.a * opacity);
  }

  @override
  IntroduceMeTheme copyWith({
    Color? barrierColor,
    double? overlayOpacity,
    double? blurValue,
    Color? tooltipBackgroundColor,
    Color? textColor,
    TextStyle? titleTextStyle,
    TextStyle? descriptionTextStyle,
    BorderRadius? tooltipBorderRadius,
    EdgeInsets? tooltipPadding,
    EdgeInsets? toolTipMargin,
    double? targetTooltipGap,
    EdgeInsets? targetPadding,
    BorderRadius? targetBorderRadius,
    bool? showArrow,
    Duration? animationDuration,
    double? glassBlurSigma,
    bool? enableGlassEffect,
    ShapeBorder? targetShapeBorder,
    EdgeInsets? overlayPadding,
    ShowcaseLook? look,
  }) {
    return IntroduceMeTheme(
      barrierColor: barrierColor ?? this.barrierColor,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      blurValue: blurValue ?? this.blurValue,
      tooltipBackgroundColor:
          tooltipBackgroundColor ?? this.tooltipBackgroundColor,
      textColor: textColor ?? this.textColor,
      titleTextStyle: titleTextStyle ?? this.titleTextStyle,
      descriptionTextStyle: descriptionTextStyle ?? this.descriptionTextStyle,
      tooltipBorderRadius: tooltipBorderRadius ?? this.tooltipBorderRadius,
      tooltipPadding: tooltipPadding ?? this.tooltipPadding,
      toolTipMargin: toolTipMargin ?? this.toolTipMargin,
      targetTooltipGap: targetTooltipGap ?? this.targetTooltipGap,
      targetPadding: targetPadding ?? this.targetPadding,
      targetBorderRadius: targetBorderRadius ?? this.targetBorderRadius,
      showArrow: showArrow ?? this.showArrow,
      animationDuration: animationDuration ?? this.animationDuration,
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      enableGlassEffect: enableGlassEffect ?? this.enableGlassEffect,
      targetShapeBorder: targetShapeBorder ?? this.targetShapeBorder,
      overlayPadding: overlayPadding ?? this.overlayPadding,
      look: look ?? this.look,
    );
  }

  @override
  IntroduceMeTheme lerp(ThemeExtension<IntroduceMeTheme>? other, double t) {
    if (other is! IntroduceMeTheme) return this;
    return IntroduceMeTheme(
      barrierColor: Color.lerp(barrierColor, other.barrierColor, t)!,
      overlayOpacity:
          overlayOpacity + (other.overlayOpacity - overlayOpacity) * t,
      blurValue: blurValue + (other.blurValue - blurValue) * t,
      tooltipBackgroundColor: Color.lerp(
        tooltipBackgroundColor,
        other.tooltipBackgroundColor,
        t,
      )!,
      textColor: Color.lerp(textColor, other.textColor, t),
      titleTextStyle: TextStyle.lerp(titleTextStyle, other.titleTextStyle, t),
      descriptionTextStyle:
          TextStyle.lerp(descriptionTextStyle, other.descriptionTextStyle, t),
      tooltipBorderRadius: BorderRadius.lerp(
        tooltipBorderRadius,
        other.tooltipBorderRadius,
        t,
      )!,
      tooltipPadding: EdgeInsets.lerp(tooltipPadding, other.tooltipPadding, t)!,
      toolTipMargin: EdgeInsets.lerp(toolTipMargin, other.toolTipMargin, t)!,
      targetTooltipGap:
          targetTooltipGap + (other.targetTooltipGap - targetTooltipGap) * t,
      targetPadding: EdgeInsets.lerp(targetPadding, other.targetPadding, t)!,
      targetBorderRadius: BorderRadius.lerp(
        targetBorderRadius,
        other.targetBorderRadius,
        t,
      ),
      showArrow: t < 0.5 ? showArrow : other.showArrow,
      animationDuration: animationDuration,
      glassBlurSigma:
          glassBlurSigma + (other.glassBlurSigma - glassBlurSigma) * t,
      enableGlassEffect: t < 0.5 ? enableGlassEffect : other.enableGlassEffect,
      targetShapeBorder: t < 0.5 ? targetShapeBorder : other.targetShapeBorder,
      overlayPadding: EdgeInsets.lerp(overlayPadding, other.overlayPadding, t)!,
      look: t < 0.5 ? look : other.look,
    );
  }
}
