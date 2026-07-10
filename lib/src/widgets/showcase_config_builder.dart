import 'package:flutter/material.dart';

import '../core/introduce_me_theme.dart';
import '../core/showcase_look.dart';
import '../core/showcase_step.dart';
import '../core/tour_controller.dart';
import '../rendering/tooltip_layer.dart';
import '../widgets/tooltip_actions.dart';

/// Builds a resolved [ShowcaseStepConfig] applying look preset precedence.
ShowcaseStepConfig buildShowcaseStepConfig({
  required BuildContext context,
  required IntroduceMeTheme theme,
  TourController? controller,
  String? id,
  String? tourId,
  int? order,
  String? groupId,
  bool isPrimary = true,
  String? title,
  String? description,
  TextStyle? titleTextStyle,
  TextStyle? descTextStyle,
  TextAlign? titleTextAlign,
  TextAlign? descriptionTextAlign,
  AlignmentGeometry? titleAlignment,
  AlignmentGeometry? descriptionAlignment,
  EdgeInsets? titlePadding,
  EdgeInsets? descriptionPadding,
  Color? textColor,
  Color? tooltipBackgroundColor,
  BorderRadius? tooltipBorderRadius,
  BoxBorder? tooltipBorder,
  List<BoxShadow>? tooltipShadows,
  EdgeInsets? tooltipPadding,
  EdgeInsets? toolTipMargin,
  ShapeBorder? targetShapeBorder,
  BorderRadius? targetBorderRadius,
  EdgeInsets? targetPadding,
  Color? targetHighlightBorderColor,
  double? targetHighlightBorderWidth,
  double targetTooltipGap = 12,
  bool showArrow = true,
  TooltipPlacement tooltipPlacement = TooltipPlacement.auto,
  EdgeInsets overlayPadding = EdgeInsets.zero,
  double? overlayOpacity,
  double? blurValue,
  double glassBlurSigma = 12,
  bool enableGlassEffect = false,
  ShowcaseLook? look,
  Widget Function(BuildContext context, TooltipController controller)?
      customTooltip,
  List<TooltipActionButton>? tooltipActions,
  TooltipActionConfig? tooltipActionConfig,
  Widget? floatingActionWidget,
  Widget? scrollLoadingWidget,
  VoidCallback? onTargetClick,
  VoidCallback? onTargetDoubleTap,
  VoidCallback? onTargetLongPress,
  ValueChanged<Rect>? onTargetRectUpdate,
  VoidCallback? onToolTipClick,
  VoidCallback? onBarrierClick,
  VoidCallback? onStart,
  VoidCallback? onComplete,
  bool disableDefaultTargetGestures = false,
  bool disableBarrierInteraction = false,
  bool disposeOnTap = false,
  bool disableAnimation = false,
  bool disableMovingAnimation = true,
  bool disableScaleAnimation = true,
  Duration animationDuration = const Duration(milliseconds: 300),
  Duration movingAnimationDuration = const Duration(milliseconds: 500),
  Duration scaleAnimationDuration = const Duration(milliseconds: 300),
  Curve scaleAnimationCurve = Curves.easeOut,
  Alignment? scaleAnimationAlignment,
  double toolTipSlideEndDistance = 8,
  Duration? autoPlayDelay,
  double scrollAlignment = 0.5,
  Duration scrollDuration = const Duration(milliseconds: 300),
  bool? enableAutoScroll,
  bool? skipIfTargetNotPresent,
  bool? enableSemantics,
}) {
  final effectiveLook = look ?? theme.look;
  final lookStyle = effectiveLook != null
      ? ShowcaseLookStyle.resolve(context, effectiveLook)
      : null;

  final defaultShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  final resolvedHighlightWidth = targetHighlightBorderWidth ??
      lookStyle?.targetHighlightBorderWidth ??
      0.0;

  return ShowcaseStepConfig(
    id: id,
    tourId: tourId,
    order: order,
    groupId: groupId,
    isPrimary: isPrimary,
    title: title,
    description: description,
    titleTextStyle: titleTextStyle ?? theme.titleTextStyle,
    descTextStyle: descTextStyle ?? theme.descriptionTextStyle,
    titleTextAlign: titleTextAlign,
    descriptionTextAlign: descriptionTextAlign,
    titleAlignment: titleAlignment,
    descriptionAlignment: descriptionAlignment,
    titlePadding: titlePadding,
    descriptionPadding: descriptionPadding,
    textColor: textColor ?? lookStyle?.textColor ?? theme.textColor,
    tooltipBackgroundColor: tooltipBackgroundColor ??
        lookStyle?.tooltipBackgroundColor ??
        theme.tooltipBackgroundColor,
    tooltipBorderRadius: tooltipBorderRadius ??
        lookStyle?.tooltipBorderRadius ??
        theme.tooltipBorderRadius,
    tooltipBorder: tooltipBorder ?? lookStyle?.tooltipBorder,
    tooltipShadows:
        tooltipShadows ?? lookStyle?.tooltipShadows ?? defaultShadow,
    tooltipPadding: tooltipPadding ?? theme.tooltipPadding,
    toolTipMargin: toolTipMargin ?? theme.toolTipMargin,
    targetShapeBorder: targetShapeBorder ?? theme.targetShapeBorder,
    targetBorderRadius: targetBorderRadius ??
        lookStyle?.targetBorderRadius ??
        theme.targetBorderRadius,
    targetPadding: targetPadding ?? theme.targetPadding,
    targetHighlightBorderColor:
        targetHighlightBorderColor ?? lookStyle?.targetHighlightBorderColor,
    targetHighlightBorderWidth: resolvedHighlightWidth,
    targetTooltipGap: targetTooltipGap,
    showArrow: showArrow,
    tooltipPlacement: tooltipPlacement,
    overlayPadding: overlayPadding,
    overlayOpacity: overlayOpacity ?? theme.overlayOpacity,
    blurValue: blurValue ?? theme.blurValue,
    glassBlurSigma: lookStyle?.glassBlurSigma ?? glassBlurSigma,
    enableGlassEffect:
        enableGlassEffect || (lookStyle?.enableGlassEffect ?? false),
    look: effectiveLook,
    customTooltip: customTooltip,
    tooltipActions: tooltipActions,
    tooltipActionConfig: tooltipActionConfig,
    floatingActionWidget: floatingActionWidget,
    scrollLoadingWidget: scrollLoadingWidget,
    onTargetClick: onTargetClick,
    onTargetDoubleTap: onTargetDoubleTap,
    onTargetLongPress: onTargetLongPress,
    onTargetRectUpdate: onTargetRectUpdate,
    onToolTipClick: onToolTipClick,
    onBarrierClick: onBarrierClick,
    onStart: onStart,
    onComplete: onComplete,
    disableDefaultTargetGestures: disableDefaultTargetGestures,
    disableBarrierInteraction: disableBarrierInteraction,
    disposeOnTap: disposeOnTap,
    disableAnimation: disableAnimation,
    disableMovingAnimation: disableMovingAnimation,
    disableScaleAnimation: disableScaleAnimation,
    animationDuration: animationDuration,
    movingAnimationDuration: movingAnimationDuration,
    scaleAnimationDuration: scaleAnimationDuration,
    scaleAnimationCurve: scaleAnimationCurve,
    scaleAnimationAlignment: scaleAnimationAlignment,
    toolTipSlideEndDistance: toolTipSlideEndDistance,
    autoPlayDelay: autoPlayDelay,
    scrollAlignment: scrollAlignment,
    scrollDuration: scrollDuration,
    enableAutoScroll: enableAutoScroll,
    skipIfTargetNotPresent: skipIfTargetNotPresent,
    enableSemantics: enableSemantics,
  );
}

/// Resolved button styling from look preset for default tooltip actions.
class ResolvedActionStyle {
  const ResolvedActionStyle({
    this.filledBackground,
    this.filledForeground,
    this.textForeground,
    this.shape,
    this.border,
  });

  final Color? filledBackground;
  final Color? filledForeground;
  final Color? textForeground;
  final OutlinedBorder? shape;
  final BoxBorder? border;

  static ResolvedActionStyle? fromLook(
    BuildContext context,
    ShowcaseLook? look,
  ) {
    if (look == null) return null;
    final style = ShowcaseLookStyle.resolve(context, look);
    return ResolvedActionStyle(
      filledBackground: style.filledButtonBackgroundColor,
      filledForeground: style.filledButtonForegroundColor,
      textForeground: style.textButtonForegroundColor,
      shape: style.buttonShape,
      border: style.buttonBorder,
    );
  }
}
