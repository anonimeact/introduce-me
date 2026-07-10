import 'package:flutter/material.dart';

import 'showcase_look.dart';
import '../rendering/tooltip_layer.dart';
import '../widgets/tooltip_actions.dart';

/// Manual tooltip placement override.
enum TooltipPlacement {
  /// Automatically pick the best side based on available space.
  auto,

  /// Place the tooltip above the target.
  above,

  /// Place the tooltip below the target.
  below,

  /// Place the tooltip to the left of the target.
  left,

  /// Place the tooltip to the right of the target.
  right,
}

/// Immutable configuration for a single showcase step.
class ShowcaseStepConfig {
  const ShowcaseStepConfig({
    this.id,
    this.tourId,
    this.order,
    this.groupId,
    this.isPrimary = true,
    this.title,
    this.description,
    this.titleTextStyle,
    this.descTextStyle,
    this.titleTextAlign,
    this.descriptionTextAlign,
    this.titleAlignment,
    this.descriptionAlignment,
    this.titlePadding,
    this.descriptionPadding,
    this.textColor,
    this.tooltipBackgroundColor,
    this.tooltipBorderRadius,
    this.tooltipBorder,
    this.tooltipShadows,
    this.tooltipPadding,
    this.toolTipMargin,
    this.targetShapeBorder,
    this.targetBorderRadius,
    this.targetPadding = EdgeInsets.zero,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth = 0,
    this.targetTooltipGap = 12,
    this.showArrow = true,
    this.tooltipPlacement = TooltipPlacement.auto,
    this.overlayPadding = EdgeInsets.zero,
    this.overlayOpacity = 1.0,
    this.blurValue = 0,
    this.glassBlurSigma = divisor,
    this.enableGlassEffect = false,
    this.look,
    this.customTooltip,
    this.tooltipActions,
    this.tooltipActionConfig,
    this.floatingActionWidget,
    this.scrollLoadingWidget,
    this.onTargetClick,
    this.onTargetDoubleTap,
    this.onTargetLongPress,
    this.onTargetRectUpdate,
    this.onToolTipClick,
    this.onBarrierClick,
    this.onStart,
    this.onComplete,
    this.disableDefaultTargetGestures = false,
    this.disableBarrierInteraction = false,
    this.disposeOnTap = false,
    this.disableAnimation = false,
    this.disableMovingAnimation = true,
    this.disableScaleAnimation = true,
    this.animationDuration = const Duration(milliseconds: 300),
    this.movingAnimationDuration = const Duration(milliseconds: 500),
    this.scaleAnimationDuration = const Duration(milliseconds: 300),
    this.scaleAnimationCurve = Curves.easeOut,
    this.scaleAnimationAlignment,
    this.toolTipSlideEndDistance = 8,
    this.autoPlayDelay,
    this.scrollAlignment = 0.5,
    this.scrollDuration = const Duration(milliseconds: 300),
    this.enableAutoScroll,
    this.skipIfTargetNotPresent,
    this.enableSemantics,
  });

  static const double divisor = 0;

  /// Maximum number of targets that can share a single group highlight.
  static const int maxGroupSize = 8;

  /// Unique step identifier used for analytics and persistence keys.
  final String? id;

  /// Tour this step belongs to.
  final String? tourId;

  /// Sort order within the tour (lower runs first).
  final int? order;

  /// Optional group id for multi-target highlights in one step.
  final String? groupId;

  /// Whether this registration is the primary target in a group.
  final bool isPrimary;

  /// Tooltip headline text.
  final String? title;

  /// Tooltip body text.
  final String? description;

  /// Tooltip title style override.
  final TextStyle? titleTextStyle;

  /// Tooltip description style override.
  final TextStyle? descTextStyle;

  final TextAlign? titleTextAlign;
  final TextAlign? descriptionTextAlign;
  final AlignmentGeometry? titleAlignment;
  final AlignmentGeometry? descriptionAlignment;
  final EdgeInsets? titlePadding;
  final EdgeInsets? descriptionPadding;

  /// Default tooltip text color.
  final Color? textColor;

  /// Background color of the tooltip panel.
  final Color? tooltipBackgroundColor;
  final BorderRadius? tooltipBorderRadius;
  final BoxBorder? tooltipBorder;
  final List<BoxShadow>? tooltipShadows;
  final EdgeInsets? tooltipPadding;
  final EdgeInsets? toolTipMargin;
  final ShapeBorder? targetShapeBorder;
  final BorderRadius? targetBorderRadius;
  final EdgeInsets targetPadding;
  final Color? targetHighlightBorderColor;
  final double targetHighlightBorderWidth;
  final double targetTooltipGap;

  /// Whether to draw an arrow pointing at the target.
  final bool showArrow;

  /// Preferred tooltip placement relative to the target.
  final TooltipPlacement tooltipPlacement;

  /// Extra padding applied around the overlay barrier.
  final EdgeInsets overlayPadding;

  /// Opacity multiplier for the barrier color.
  final double overlayOpacity;

  /// Backdrop blur applied to the dimmed barrier.
  final double blurValue;
  final double glassBlurSigma;
  final bool enableGlassEffect;

  /// Visual preset for tooltip, buttons, and target highlight ring.
  final ShowcaseLook? look;

  final Widget Function(BuildContext context, TooltipController controller)?
      customTooltip;
  final List<TooltipActionButton>? tooltipActions;
  final TooltipActionConfig? tooltipActionConfig;
  final Widget? floatingActionWidget;
  final Widget? scrollLoadingWidget;
  final VoidCallback? onTargetClick;
  final VoidCallback? onTargetDoubleTap;
  final VoidCallback? onTargetLongPress;
  final ValueChanged<Rect>? onTargetRectUpdate;
  final VoidCallback? onToolTipClick;
  final VoidCallback? onBarrierClick;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final bool disableDefaultTargetGestures;
  final bool disableBarrierInteraction;
  final bool disposeOnTap;
  final bool disableAnimation;
  final bool disableMovingAnimation;
  final bool disableScaleAnimation;
  final Duration animationDuration;
  final Duration movingAnimationDuration;
  final Duration scaleAnimationDuration;
  final Curve scaleAnimationCurve;
  final Alignment? scaleAnimationAlignment;
  final double toolTipSlideEndDistance;
  final Duration? autoPlayDelay;

  /// Vertical alignment when auto-scrolling (0.0 top, 1.0 bottom).
  ///
  /// Only applies when [enableAutoScroll] resolves to `true` for this step;
  /// ignored otherwise.
  final double scrollAlignment;
  final Duration scrollDuration;

  /// When null, inherits scope default. When false, the tour waits for the
  /// app to scroll the target into view manually.
  final bool? enableAutoScroll;

  /// When null, inherits scope default. When true, missing targets are skipped.
  final bool? skipIfTargetNotPresent;

  /// When null, inherits scope default. When true, screen readers announce labels.
  final bool? enableSemantics;

  /// Combined hole inflate used by [TargetLayer].
  EdgeInsets get effectiveTargetPadding => EdgeInsets.only(
        left: overlayPadding.left + targetPadding.left,
        top: overlayPadding.top + targetPadding.top,
        right: overlayPadding.right + targetPadding.right,
        bottom: overlayPadding.bottom + targetPadding.bottom,
      );

  double get cappedBlurValue => blurValue.clamp(0.0, 16.0);

  /// Returns a copy of this config with the given fields replaced.
  ShowcaseStepConfig copyWith({
    String? id,
    String? tourId,
    int? order,
    String? groupId,
    bool? isPrimary,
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
    double? targetTooltipGap,
    bool? showArrow,
    TooltipPlacement? tooltipPlacement,
    EdgeInsets? overlayPadding,
    double? overlayOpacity,
    double? blurValue,
    double? glassBlurSigma,
    bool? enableGlassEffect,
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
    bool? disableDefaultTargetGestures,
    bool? disableBarrierInteraction,
    bool? disposeOnTap,
    bool? disableAnimation,
    bool? disableMovingAnimation,
    bool? disableScaleAnimation,
    Duration? animationDuration,
    Duration? movingAnimationDuration,
    Duration? scaleAnimationDuration,
    Curve? scaleAnimationCurve,
    Alignment? scaleAnimationAlignment,
    double? toolTipSlideEndDistance,
    Duration? autoPlayDelay,
    double? scrollAlignment,
    Duration? scrollDuration,
    bool? enableAutoScroll,
    bool? skipIfTargetNotPresent,
    bool? enableSemantics,
  }) {
    return ShowcaseStepConfig(
      id: id ?? this.id,
      tourId: tourId ?? this.tourId,
      order: order ?? this.order,
      groupId: groupId ?? this.groupId,
      isPrimary: isPrimary ?? this.isPrimary,
      title: title ?? this.title,
      description: description ?? this.description,
      titleTextStyle: titleTextStyle ?? this.titleTextStyle,
      descTextStyle: descTextStyle ?? this.descTextStyle,
      titleTextAlign: titleTextAlign ?? this.titleTextAlign,
      descriptionTextAlign: descriptionTextAlign ?? this.descriptionTextAlign,
      titleAlignment: titleAlignment ?? this.titleAlignment,
      descriptionAlignment: descriptionAlignment ?? this.descriptionAlignment,
      titlePadding: titlePadding ?? this.titlePadding,
      descriptionPadding: descriptionPadding ?? this.descriptionPadding,
      textColor: textColor ?? this.textColor,
      tooltipBackgroundColor:
          tooltipBackgroundColor ?? this.tooltipBackgroundColor,
      tooltipBorderRadius: tooltipBorderRadius ?? this.tooltipBorderRadius,
      tooltipBorder: tooltipBorder ?? this.tooltipBorder,
      tooltipShadows: tooltipShadows ?? this.tooltipShadows,
      tooltipPadding: tooltipPadding ?? this.tooltipPadding,
      toolTipMargin: toolTipMargin ?? this.toolTipMargin,
      targetShapeBorder: targetShapeBorder ?? this.targetShapeBorder,
      targetBorderRadius: targetBorderRadius ?? this.targetBorderRadius,
      targetPadding: targetPadding ?? this.targetPadding,
      targetHighlightBorderColor:
          targetHighlightBorderColor ?? this.targetHighlightBorderColor,
      targetHighlightBorderWidth:
          targetHighlightBorderWidth ?? this.targetHighlightBorderWidth,
      targetTooltipGap: targetTooltipGap ?? this.targetTooltipGap,
      showArrow: showArrow ?? this.showArrow,
      tooltipPlacement: tooltipPlacement ?? this.tooltipPlacement,
      overlayPadding: overlayPadding ?? this.overlayPadding,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      blurValue: blurValue ?? this.blurValue,
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      enableGlassEffect: enableGlassEffect ?? this.enableGlassEffect,
      look: look ?? this.look,
      customTooltip: customTooltip ?? this.customTooltip,
      tooltipActions: tooltipActions ?? this.tooltipActions,
      tooltipActionConfig: tooltipActionConfig ?? this.tooltipActionConfig,
      floatingActionWidget: floatingActionWidget ?? this.floatingActionWidget,
      scrollLoadingWidget: scrollLoadingWidget ?? this.scrollLoadingWidget,
      onTargetClick: onTargetClick ?? this.onTargetClick,
      onTargetDoubleTap: onTargetDoubleTap ?? this.onTargetDoubleTap,
      onTargetLongPress: onTargetLongPress ?? this.onTargetLongPress,
      onTargetRectUpdate: onTargetRectUpdate ?? this.onTargetRectUpdate,
      onToolTipClick: onToolTipClick ?? this.onToolTipClick,
      onBarrierClick: onBarrierClick ?? this.onBarrierClick,
      onStart: onStart ?? this.onStart,
      onComplete: onComplete ?? this.onComplete,
      disableDefaultTargetGestures:
          disableDefaultTargetGestures ?? this.disableDefaultTargetGestures,
      disableBarrierInteraction:
          disableBarrierInteraction ?? this.disableBarrierInteraction,
      disposeOnTap: disposeOnTap ?? this.disposeOnTap,
      disableAnimation: disableAnimation ?? this.disableAnimation,
      disableMovingAnimation:
          disableMovingAnimation ?? this.disableMovingAnimation,
      disableScaleAnimation:
          disableScaleAnimation ?? this.disableScaleAnimation,
      animationDuration: animationDuration ?? this.animationDuration,
      movingAnimationDuration:
          movingAnimationDuration ?? this.movingAnimationDuration,
      scaleAnimationDuration:
          scaleAnimationDuration ?? this.scaleAnimationDuration,
      scaleAnimationCurve: scaleAnimationCurve ?? this.scaleAnimationCurve,
      scaleAnimationAlignment:
          scaleAnimationAlignment ?? this.scaleAnimationAlignment,
      toolTipSlideEndDistance:
          toolTipSlideEndDistance ?? this.toolTipSlideEndDistance,
      autoPlayDelay: autoPlayDelay ?? this.autoPlayDelay,
      scrollAlignment: scrollAlignment ?? this.scrollAlignment,
      scrollDuration: scrollDuration ?? this.scrollDuration,
      enableAutoScroll: enableAutoScroll ?? this.enableAutoScroll,
      skipIfTargetNotPresent:
          skipIfTargetNotPresent ?? this.skipIfTargetNotPresent,
      enableSemantics: enableSemantics ?? this.enableSemantics,
    );
  }
}

/// Runtime registration linking a step config to its target widget.
class ShowcaseRegistration {
  /// Creates a registration for a discovered showcase target.
  ShowcaseRegistration({
    required this.config,
    required this.layerLink,
    required this.targetKey,
    this.globalKey,
  });

  final ShowcaseStepConfig config;
  final LayerLink layerLink;
  final GlobalKey targetKey;
  final GlobalKey? globalKey;

  /// Resolved step id used for analytics and persistence.
  String get effectiveId =>
      config.id ?? globalKey?.toString() ?? targetKey.toString();
}
