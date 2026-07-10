import 'package:flutter/material.dart';

import '../core/introduce_me_theme.dart';
import '../core/showcase_look.dart';
import '../core/showcase_step.dart';
import '../core/tour_registry.dart';
import 'showcase_base.dart';
import 'showcase_config_builder.dart';
import 'tooltip_actions.dart';

/// Wraps a target widget with showcase highlight support.
///
/// Use [Showcase.auto] for zero-config auto-discovery, or
/// [Showcase.withWidget] for fully custom tooltips.
class Showcase extends StatefulWidget {
  const Showcase({
    super.key,
    required this.child,
    this.showcaseKey,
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
    this.tooltipPadding,
    this.toolTipMargin,
    this.targetShapeBorder,
    this.targetBorderRadius,
    this.targetPadding,
    this.targetTooltipGap = 12,
    this.showArrow = true,
    this.tooltipPlacement = TooltipPlacement.auto,
    this.overlayPadding = EdgeInsets.zero,
    this.overlayOpacity,
    this.blurValue,
    this.glassBlurSigma = 12,
    this.enableGlassEffect = false,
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
    this.look,
    this.enableAutoScroll,
    this.skipIfTargetNotPresent,
    this.enableSemantics,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth,
    ShowcaseStepConfig? config,
  })  : _config = config,
        _customTooltip = null,
        _isAuto = false;

  /// Auto-discovery constructor — registers by [id] and [order].
  const Showcase.auto({
    super.key,
    required this.child,
    required this.id,
    required this.order,
    required this.tourId,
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
    this.tooltipPadding,
    this.toolTipMargin,
    this.targetShapeBorder,
    this.targetBorderRadius,
    this.targetPadding,
    this.targetTooltipGap = 12,
    this.showArrow = true,
    this.tooltipPlacement = TooltipPlacement.auto,
    this.overlayPadding = EdgeInsets.zero,
    this.overlayOpacity,
    this.blurValue,
    this.glassBlurSigma = 12,
    this.enableGlassEffect = false,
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
    this.look,
    this.enableAutoScroll,
    this.skipIfTargetNotPresent,
    this.enableSemantics,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth,
  })  : showcaseKey = null,
        _config = null,
        _customTooltip = null,
        _isAuto = true;

  /// Custom tooltip container — full control over tooltip UI.
  const Showcase.withWidget({
    super.key,
    required this.child,
    required Widget Function(BuildContext context, dynamic controller)
        container,
    this.showcaseKey,
    this.id,
    this.tourId,
    this.order,
    this.groupId,
    this.isPrimary = true,
    this.targetShapeBorder,
    this.targetBorderRadius,
    this.targetPadding,
    this.targetTooltipGap = 12,
    this.overlayPadding = EdgeInsets.zero,
    this.overlayOpacity,
    this.blurValue,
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
    this.look,
    this.enableAutoScroll,
    this.skipIfTargetNotPresent,
    this.enableSemantics,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth,
  })  : title = null,
        description = null,
        titleTextStyle = null,
        descTextStyle = null,
        titleTextAlign = null,
        descriptionTextAlign = null,
        titleAlignment = null,
        descriptionAlignment = null,
        titlePadding = null,
        descriptionPadding = null,
        textColor = null,
        tooltipBackgroundColor = null,
        tooltipBorderRadius = null,
        tooltipPadding = null,
        toolTipMargin = null,
        showArrow = false,
        tooltipPlacement = TooltipPlacement.auto,
        glassBlurSigma = 12,
        enableGlassEffect = false,
        tooltipActions = null,
        tooltipActionConfig = null,
        _config = null,
        _customTooltip = container,
        _isAuto = false;

  final Widget child;
  final GlobalKey? showcaseKey;
  final String? id;
  final String? tourId;
  final int? order;
  final String? groupId;
  final bool isPrimary;
  final String? title;
  final String? description;
  final TextStyle? titleTextStyle;
  final TextStyle? descTextStyle;
  final TextAlign? titleTextAlign;
  final TextAlign? descriptionTextAlign;
  final AlignmentGeometry? titleAlignment;
  final AlignmentGeometry? descriptionAlignment;
  final EdgeInsets? titlePadding;
  final EdgeInsets? descriptionPadding;
  final Color? textColor;
  final Color? tooltipBackgroundColor;
  final BorderRadius? tooltipBorderRadius;
  final EdgeInsets? tooltipPadding;
  final EdgeInsets? toolTipMargin;
  final ShapeBorder? targetShapeBorder;
  final BorderRadius? targetBorderRadius;
  final EdgeInsets? targetPadding;
  final double targetTooltipGap;
  final bool showArrow;
  final TooltipPlacement tooltipPlacement;
  final EdgeInsets overlayPadding;
  final double? overlayOpacity;
  final double? blurValue;
  final double glassBlurSigma;
  final bool enableGlassEffect;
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
  final double scrollAlignment;
  final Duration scrollDuration;
  final ShowcaseLook? look;
  final bool? enableAutoScroll;
  final bool? skipIfTargetNotPresent;
  final bool? enableSemantics;
  final Color? targetHighlightBorderColor;
  final double? targetHighlightBorderWidth;

  final ShowcaseStepConfig? _config;
  final Widget Function(BuildContext context, dynamic controller)?
      _customTooltip;
  final bool _isAuto;

  @override
  State<Showcase> createState() => _ShowcaseState();
}

class _ShowcaseState extends ShowcaseBaseState<Showcase> {
  @override
  ShowcaseStepConfig buildConfig(IntroduceMeTheme theme) {
    if (widget._config != null) return widget._config!;

    return buildShowcaseStepConfig(
      context: context,
      theme: theme,
      controller: cachedController,
      id: widget.id,
      tourId: widget.tourId,
      order: widget.order,
      groupId: widget.groupId,
      isPrimary: widget.isPrimary,
      title: widget.title,
      description: widget.description,
      titleTextStyle: widget.titleTextStyle,
      descTextStyle: widget.descTextStyle,
      titleTextAlign: widget.titleTextAlign,
      descriptionTextAlign: widget.descriptionTextAlign,
      titleAlignment: widget.titleAlignment,
      descriptionAlignment: widget.descriptionAlignment,
      titlePadding: widget.titlePadding,
      descriptionPadding: widget.descriptionPadding,
      textColor: widget.textColor,
      tooltipBackgroundColor: widget.tooltipBackgroundColor,
      tooltipBorderRadius: widget.tooltipBorderRadius,
      tooltipPadding: widget.tooltipPadding,
      toolTipMargin: widget.toolTipMargin,
      targetShapeBorder: widget.targetShapeBorder,
      targetBorderRadius: widget.targetBorderRadius,
      targetPadding: widget.targetPadding,
      targetHighlightBorderColor: widget.targetHighlightBorderColor,
      targetHighlightBorderWidth: widget.targetHighlightBorderWidth,
      targetTooltipGap: widget.targetTooltipGap,
      showArrow: widget.showArrow,
      tooltipPlacement: widget.tooltipPlacement,
      overlayPadding: widget.overlayPadding,
      overlayOpacity: widget.overlayOpacity,
      blurValue: widget.blurValue,
      glassBlurSigma: widget.glassBlurSigma,
      enableGlassEffect: widget.enableGlassEffect,
      look: widget.look,
      customTooltip: widget._customTooltip != null
          ? (ctx, controller) => widget._customTooltip!(ctx, controller)
          : null,
      tooltipActions: widget.tooltipActions,
      tooltipActionConfig: widget.tooltipActionConfig,
      floatingActionWidget: widget.floatingActionWidget,
      scrollLoadingWidget: widget.scrollLoadingWidget,
      onTargetClick: widget.onTargetClick,
      onTargetDoubleTap: widget.onTargetDoubleTap,
      onTargetLongPress: widget.onTargetLongPress,
      onTargetRectUpdate: widget.onTargetRectUpdate,
      onToolTipClick: widget.onToolTipClick,
      onBarrierClick: widget.onBarrierClick,
      onStart: widget.onStart,
      onComplete: widget.onComplete,
      disableDefaultTargetGestures: widget.disableDefaultTargetGestures,
      disableBarrierInteraction: widget.disableBarrierInteraction,
      disposeOnTap: widget.disposeOnTap,
      disableAnimation: widget.disableAnimation,
      disableMovingAnimation: widget.disableMovingAnimation,
      disableScaleAnimation: widget.disableScaleAnimation,
      animationDuration: widget.animationDuration,
      movingAnimationDuration: widget.movingAnimationDuration,
      scaleAnimationDuration: widget.scaleAnimationDuration,
      scaleAnimationCurve: widget.scaleAnimationCurve,
      scaleAnimationAlignment: widget.scaleAnimationAlignment,
      toolTipSlideEndDistance: widget.toolTipSlideEndDistance,
      autoPlayDelay: widget.autoPlayDelay,
      scrollAlignment: widget.scrollAlignment,
      scrollDuration: widget.scrollDuration,
      enableAutoScroll: widget.enableAutoScroll,
      skipIfTargetNotPresent: widget.skipIfTargetNotPresent,
      enableSemantics: widget.enableSemantics,
    );
  }

  @override
  GlobalKey? get externalKey => widget.showcaseKey;

  @override
  bool get requiresAutoRegistration => widget._isAuto;

  @override
  Widget get showcaseChild => widget.child;
}

/// Internal inherited widget to pass registry down the tree.
class ShowcaseRegistryScope extends InheritedWidget {
  const ShowcaseRegistryScope({
    super.key,
    required this.registry,
    required super.child,
  });

  final TourRegistry registry;

  static TourRegistry? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ShowcaseRegistryScope>()
        ?.registry;
  }

  @override
  bool updateShouldNotify(ShowcaseRegistryScope oldWidget) =>
      registry != oldWidget.registry;
}
