import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/introduce_me_theme.dart';
import '../core/showcase_look.dart';
import '../core/showcase_step.dart';
import '../widgets/showcase_config_builder.dart';
import '../widgets/tooltip_actions.dart';
import 'target_layer.dart';

/// Controller passed to custom tooltip builders.
class TooltipController {
  const TooltipController({
    required this.stepIndex,
    required this.totalSteps,
    required this.onNext,
    required this.onSkip,
    required this.onDismiss,
    this.onPrevious,
  });

  final int stepIndex;
  final int totalSteps;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onDismiss;
  final VoidCallback? onPrevious;

  bool get isLast => stepIndex >= totalSteps - 1;
  bool get isFirst => stepIndex <= 0;
}

/// Renders the tooltip with optional arrow and animations.
class TooltipLayer extends StatelessWidget {
  const TooltipLayer({
    super.key,
    required this.config,
    required this.controller,
    required this.targetRect,
    required this.onTap,
    this.disableAnimation = false,
    this.animationDuration = const Duration(milliseconds: 300),
    this.semanticsEnabled = true,
  });

  final ShowcaseStepConfig config;
  final TooltipController controller;
  final Rect? targetRect;
  final VoidCallback onTap;
  final bool disableAnimation;
  final Duration animationDuration;
  final bool semanticsEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = IntroduceMeTheme.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    if (targetRect == null) return const SizedBox.shrink();

    final placement = _resolvePlacement(screenSize, isRtl);
    final showArrow = config.showArrow && config.customTooltip == null;
    final actionConfig =
        config.tooltipActionConfig ?? const TooltipActionConfig();
    final panel = _buildPanel(context, theme, actionConfig);
    final outsideActions =
        actionConfig.position == TooltipActionPosition.outside
            ? _buildActions(context, actionConfig, outside: true)
            : null;

    Widget tooltip = panel;
    if (outsideActions != null) {
      tooltip = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          panel,
          const SizedBox(height: 8),
          outsideActions,
        ],
      );
    }

    if (semanticsEnabled && config.customTooltip == null) {
      final label = [config.title, config.description]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .join('. ');
      if (label.isNotEmpty) {
        tooltip = Semantics(
          container: true,
          liveRegion: true,
          label: label,
          child: tooltip,
        );
      }
    }

    Widget animatedTooltip = tooltip;
    final animOff = disableAnimation || config.disableAnimation;
    if (!animOff) {
      final slide = config.toolTipSlideEndDistance;
      final offset = switch (placement) {
        TooltipPlacement.above => Offset(0, slide),
        TooltipPlacement.below => Offset(0, -slide),
        TooltipPlacement.left => Offset(slide, 0),
        TooltipPlacement.right => Offset(-slide, 0),
        TooltipPlacement.auto => Offset(0, -slide),
      };

      Widget child = tooltip;
      if (!config.disableScaleAnimation) {
        child = TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.92, end: 1),
          duration: config.scaleAnimationDuration,
          curve: config.scaleAnimationCurve,
          builder: (context, value, c) => Transform.scale(
            scale: value,
            alignment: config.scaleAnimationAlignment ?? Alignment.center,
            child: c,
          ),
          child: child,
        );
      }

      animatedTooltip = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: animationDuration,
        curve: Curves.easeOutCubic,
        builder: (context, value, c) {
          final bounce = !config.disableMovingAnimation
              ? (1 - value) *
                  (config.movingAnimationDuration.inMilliseconds > 0 ? 1.0 : 0)
              : 1.0;
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: offset * (1 - value) * bounce,
              child: c,
            ),
          );
        },
        child: child,
      );
    }

    return _positionTooltip(
      tooltip: animatedTooltip,
      placement: placement,
      screenSize: screenSize,
      isRtl: isRtl,
      theme: theme,
      showArrow: showArrow,
    );
  }

  TooltipPlacement _resolvePlacement(Size screenSize, bool isRtl) {
    if (targetRect == null) return TooltipPlacement.below;

    final spaceAbove = targetRect!.top;
    final spaceBelow = screenSize.height - targetRect!.bottom;
    final spaceLeft = targetRect!.left;
    final spaceRight = screenSize.width - targetRect!.right;
    // Rough minimum needed to show a default tooltip panel.
    const minVertical = 140.0;
    const minHorizontal = 160.0;

    if (config.tooltipPlacement != TooltipPlacement.auto) {
      var placement = config.tooltipPlacement;
      if (isRtl) {
        if (placement == TooltipPlacement.left) {
          placement = TooltipPlacement.right;
        } else if (placement == TooltipPlacement.right) {
          placement = TooltipPlacement.left;
        }
      }

      // Prefer the requested side, but flip when it clearly cannot fit.
      switch (placement) {
        case TooltipPlacement.below:
          if (spaceBelow < minVertical && spaceAbove > spaceBelow) {
            return TooltipPlacement.above;
          }
        case TooltipPlacement.above:
          if (spaceAbove < minVertical && spaceBelow > spaceAbove) {
            return TooltipPlacement.below;
          }
        case TooltipPlacement.left:
          if (spaceLeft < minHorizontal && spaceRight > spaceLeft) {
            return TooltipPlacement.right;
          }
        case TooltipPlacement.right:
          if (spaceRight < minHorizontal && spaceLeft > spaceRight) {
            return TooltipPlacement.left;
          }
        case TooltipPlacement.auto:
          break;
      }
      return placement;
    }

    final best = [
      (TooltipPlacement.below, spaceBelow),
      (TooltipPlacement.above, spaceAbove),
      (TooltipPlacement.right, spaceRight),
      (TooltipPlacement.left, spaceLeft),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    return best.first.$1;
  }

  Widget _buildPanel(
    BuildContext context,
    IntroduceMeTheme theme,
    TooltipActionConfig actionConfig,
  ) {
    if (config.customTooltip != null) {
      return config.customTooltip!(context, controller);
    }

    final textColor = config.textColor ?? theme.textColor ?? Colors.white;
    final textScaler = MediaQuery.textScalerOf(context);
    final isIosLook = config.look == ShowcaseLook.ios;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final descriptionColor = isIosLook
        ? (isDark
            ? CupertinoColors.secondaryLabel.darkColor
            : CupertinoColors.secondaryLabel.color)
        : textColor.withValues(alpha: 0.7);

    final titleStyle = (config.titleTextStyle ??
            theme.titleTextStyle ??
            Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ))
        ?.copyWith(color: config.titleTextStyle?.color ?? textColor);
    final descStyle = (config.descTextStyle ??
            theme.descriptionTextStyle ??
            Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: descriptionColor,
                ))
        ?.copyWith(
      color: config.descTextStyle?.color ?? descriptionColor,
    );

    final backgroundColor =
        config.tooltipBackgroundColor ?? theme.tooltipBackgroundColor;
    final borderRadius =
        config.tooltipBorderRadius ?? theme.tooltipBorderRadius;
    final padding = config.tooltipPadding ?? theme.tooltipPadding;

    Widget? titleWidget;
    if (config.title != null) {
      titleWidget = Text(
        config.title!,
        style: titleStyle,
        textAlign: config.titleTextAlign ?? TextAlign.start,
        textScaler: textScaler,
      );
      if (config.titlePadding != null) {
        titleWidget =
            Padding(padding: config.titlePadding!, child: titleWidget);
      }
      if (config.titleAlignment != null) {
        titleWidget = Align(
          alignment: config.titleAlignment!,
          child: titleWidget,
        );
      }
    }

    Widget? descWidget;
    if (config.description != null) {
      descWidget = Text(
        config.description!,
        style: descStyle,
        textAlign: config.descriptionTextAlign ?? TextAlign.start,
        textScaler: textScaler,
      );
      if (config.descriptionPadding != null) {
        descWidget =
            Padding(padding: config.descriptionPadding!, child: descWidget);
      }
      if (config.descriptionAlignment != null) {
        descWidget = Align(
          alignment: config.descriptionAlignment!,
          child: descWidget,
        );
      }
    }

    final insideActions = actionConfig.position == TooltipActionPosition.inside
        ? _buildActions(context, actionConfig)
        : null;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titleWidget != null) titleWidget,
        if (titleWidget != null && descWidget != null)
          const SizedBox(height: 8),
        if (descWidget != null) descWidget,
        if (insideActions != null) ...[
          const SizedBox(height: 12),
          insideActions,
        ],
      ],
    );

    final child = Padding(padding: padding, child: content);

    final defaultShadow = [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.2),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];

    if (config.enableGlassEffect) {
      return GlassTooltipBackground(
        borderRadius: borderRadius,
        blurSigma: config.glassBlurSigma > 0
            ? config.glassBlurSigma
            : theme.glassBlurSigma,
        backgroundColor: backgroundColor,
        border: config.tooltipBorder,
        child: child,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        border: config.tooltipBorder,
        boxShadow: config.tooltipShadows ?? defaultShadow,
      ),
      child: child,
    );
  }

  Widget? _buildActions(
    BuildContext context,
    TooltipActionConfig actionConfig, {
    bool outside = false,
  }) {
    final buttons = (config.tooltipActions ??
            [
              const TooltipActionButton(
                label: 'Skip',
                type: TooltipActionType.skip,
              ),
              TooltipActionButton(
                label: controller.isLast
                    ? MaterialLocalizations.of(context).okButtonLabel
                    : MaterialLocalizations.of(context).continueButtonLabel,
                type: TooltipActionType.next,
                filled: true,
              ),
            ])
        .where((b) => b.hideWhen?.call(controller) != true)
        .toList(growable: false);

    if (buttons.isEmpty) return null;

    final lookStyle = ResolvedActionStyle.fromLook(context, config.look);

    final children = <Widget>[];
    for (var i = 0; i < buttons.length; i++) {
      if (i > 0) {
        children.add(
          actionConfig.axis == Axis.horizontal
              ? SizedBox(width: actionConfig.gap)
              : SizedBox(height: actionConfig.gap),
        );
      }
      children.add(_actionButton(context, buttons[i], lookStyle));
    }

    if (actionConfig.axis == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }

    return Row(
      mainAxisAlignment: actionConfig.alignment,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _actionButton(
    BuildContext context,
    TooltipActionButton action,
    ResolvedActionStyle? lookStyle,
  ) {
    void handle() {
      action.onTap?.call();
      switch (action.type) {
        case TooltipActionType.next:
          controller.onNext();
        case TooltipActionType.skip:
          controller.onSkip();
        case TooltipActionType.dismiss:
          controller.onDismiss();
        case TooltipActionType.custom:
          break;
      }
    }

    final shape = action.borderRadius != null
        ? RoundedRectangleBorder(borderRadius: action.borderRadius!)
        : lookStyle?.shape;

    if (action.filled) {
      return FilledButton(
        onPressed: handle,
        style: FilledButton.styleFrom(
          backgroundColor:
              action.backgroundColor ?? lookStyle?.filledBackground,
          foregroundColor: action.textColor ?? lookStyle?.filledForeground,
          textStyle: action.textStyle,
          padding: action.padding,
          shape: shape,
        ),
        child: Text(action.label),
      );
    }

    return TextButton(
      onPressed: handle,
      style: TextButton.styleFrom(
        foregroundColor: action.textColor ?? lookStyle?.textForeground,
        textStyle: action.textStyle,
        padding: action.padding,
        shape: shape,
      ),
      child: Text(action.label),
    );
  }

  Widget _positionTooltip({
    required Widget tooltip,
    required TooltipPlacement placement,
    required Size screenSize,
    required bool isRtl,
    required IntroduceMeTheme theme,
    required bool showArrow,
  }) {
    final margin = config.toolTipMargin ?? theme.toolTipMargin;
    final gap = config.targetTooltipGap;
    final arrowPad = showArrow ? _TooltipWithArrow._arrowShort : 0.0;
    final fullMaxWidth =
        (screenSize.width - margin.horizontal).clamp(0.0, double.infinity);
    final backgroundColor =
        config.tooltipBackgroundColor ?? theme.tooltipBackgroundColor;
    final target = targetRect!;
    final estimatedHeight = 120.0;

    // Side tooltips must fit in the remaining horizontal space beside the target.
    final spaceLeft =
        (target.left - gap - margin.left - arrowPad).clamp(0.0, fullMaxWidth);
    final spaceRight =
        (screenSize.width - target.right - gap - margin.right - arrowPad)
            .clamp(0.0, fullMaxWidth);

    final bool isSide = placement == TooltipPlacement.left ||
        placement == TooltipPlacement.right;

    final double tooltipWidth;
    switch (placement) {
      case TooltipPlacement.left:
        // Use remaining space; keep a small readable minimum when possible.
        tooltipWidth =
            spaceLeft > 0 ? spaceLeft : fullMaxWidth.clamp(0.0, 280.0);
      case TooltipPlacement.right:
        tooltipWidth =
            spaceRight > 0 ? spaceRight : fullMaxWidth.clamp(0.0, 280.0);
      case TooltipPlacement.above:
      case TooltipPlacement.below:
      case TooltipPlacement.auto:
        tooltipWidth = fullMaxWidth < 200
            ? fullMaxWidth
            : fullMaxWidth.clamp(200.0, fullMaxWidth);
    }

    double? top;
    double? bottom;
    double? left;
    double? right;

    switch (placement) {
      case TooltipPlacement.below:
        top = (target.bottom + gap).clamp(
          margin.top,
          screenSize.height - estimatedHeight - margin.bottom,
        );
        left = (target.center.dx - tooltipWidth / 2).clamp(
          margin.left,
          screenSize.width - tooltipWidth - margin.right,
        );
      case TooltipPlacement.above:
        bottom = (screenSize.height - target.top + gap).clamp(
          margin.bottom,
          screenSize.height - estimatedHeight - margin.top,
        );
        left = (target.center.dx - tooltipWidth / 2).clamp(
          margin.left,
          screenSize.width - tooltipWidth - margin.right,
        );
      case TooltipPlacement.left:
        // Place the fixed-width tooltip immediately left of the target.
        left = (target.left - gap - arrowPad - tooltipWidth)
            .clamp(margin.left, screenSize.width - margin.right);
        top = (target.center.dy - estimatedHeight / 2).clamp(
          margin.top,
          screenSize.height - estimatedHeight - margin.bottom,
        );
      case TooltipPlacement.right:
        left = (target.right + gap)
            .clamp(margin.left, screenSize.width - tooltipWidth - margin.right);
        top = (target.center.dy - estimatedHeight / 2).clamp(
          margin.top,
          screenSize.height - estimatedHeight - margin.bottom,
        );
      case TooltipPlacement.auto:
        top = (target.bottom + gap).clamp(
          margin.top,
          screenSize.height - estimatedHeight - margin.bottom,
        );
        left = (target.center.dx - tooltipWidth / 2).clamp(
          margin.left,
          screenSize.width - tooltipWidth - margin.right,
        );
    }

    if (isRtl &&
        (placement == TooltipPlacement.above ||
            placement == TooltipPlacement.below)) {
      right = screenSize.width - left - tooltipWidth;
      left = null;
    }

    final tooltipLeft = left ??
        (right != null ? screenSize.width - right - tooltipWidth : margin.left);

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: SizedBox(
        width: isSide ? tooltipWidth : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isSide ? tooltipWidth : fullMaxWidth,
          ),
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.deferToChild,
            child: _TooltipWithArrow(
              tooltip: tooltip,
              placement: placement,
              showArrow: showArrow,
              arrowColor: backgroundColor,
              targetCenter: target.center,
              tooltipOrigin: Offset(tooltipLeft, top ?? 0),
            ),
          ),
        ),
      ),
    );
  }
}

class _TooltipWithArrow extends StatelessWidget {
  const _TooltipWithArrow({
    required this.tooltip,
    required this.placement,
    required this.showArrow,
    required this.arrowColor,
    required this.targetCenter,
    required this.tooltipOrigin,
  });

  static const double _arrowLong = 16;
  static const double _arrowShort = 8;

  final Widget tooltip;
  final TooltipPlacement placement;
  final bool showArrow;
  final Color arrowColor;
  final Offset targetCenter;
  final Offset tooltipOrigin;

  @override
  Widget build(BuildContext context) {
    if (!showArrow) return tooltip;

    final horizontal = placement == TooltipPlacement.left ||
        placement == TooltipPlacement.right;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: placement == TooltipPlacement.below ? _arrowShort : 0,
            bottom: placement == TooltipPlacement.above ? _arrowShort : 0,
            left: placement == TooltipPlacement.right ? _arrowShort : 0,
            right: placement == TooltipPlacement.left ? _arrowShort : 0,
          ),
          child: tooltip,
        ),
        if (!horizontal)
          Positioned(
            top: placement == TooltipPlacement.below ? 0 : null,
            bottom: placement == TooltipPlacement.above ? 0 : null,
            left: (targetCenter.dx - tooltipOrigin.dx - _arrowLong / 2)
                .clamp(8.0, 1000.0),
            child: CustomPaint(
              size: const Size(_arrowLong, _arrowShort),
              painter: _TooltipArrowPainter(
                color: arrowColor,
                direction: placement == TooltipPlacement.below
                    ? AxisDirection.up
                    : AxisDirection.down,
              ),
            ),
          )
        else
          Positioned(
            left: placement == TooltipPlacement.right ? 0 : null,
            right: placement == TooltipPlacement.left ? 0 : null,
            top: (targetCenter.dy - tooltipOrigin.dy - _arrowLong / 2)
                .clamp(8.0, 1000.0),
            child: CustomPaint(
              size: const Size(_arrowShort, _arrowLong),
              painter: _TooltipArrowPainter(
                color: arrowColor,
                direction: placement == TooltipPlacement.right
                    ? AxisDirection.left
                    : AxisDirection.right,
              ),
            ),
          ),
      ],
    );
  }
}

class _TooltipArrowPainter extends CustomPainter {
  const _TooltipArrowPainter({
    required this.color,
    required this.direction,
  });

  final Color color;
  final AxisDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    switch (direction) {
      case AxisDirection.up:
        path
          ..moveTo(size.width / 2, 0)
          ..lineTo(0, size.height)
          ..lineTo(size.width, size.height);
      case AxisDirection.down:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width / 2, size.height);
      case AxisDirection.left:
        path
          ..moveTo(0, size.height / 2)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height);
      case AxisDirection.right:
        path
          ..moveTo(size.width, size.height / 2)
          ..lineTo(0, 0)
          ..lineTo(0, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TooltipArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.direction != direction;
}
