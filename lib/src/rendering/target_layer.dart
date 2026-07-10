import 'dart:ui';

import 'package:flutter/material.dart';

/// Renders a scoped barrier with cut-out highlight(s) around target(s).
class TargetLayer extends StatelessWidget {
  const TargetLayer({
    super.key,
    required this.targetRects,
    required this.barrierColor,
    this.targetPadding = EdgeInsets.zero,
    this.targetShapeBorder,
    this.targetBorderRadius,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth = 0,
    this.blurValue = 0,
    this.onBarrierTap,
    this.disableBarrierInteraction = false,
  });

  /// Single-target convenience — prefer [targetRects] for multi-showcase.
  factory TargetLayer.single({
    Key? key,
    required Rect? targetRect,
    required Color barrierColor,
    EdgeInsets targetPadding = EdgeInsets.zero,
    ShapeBorder? targetShapeBorder,
    BorderRadius? targetBorderRadius,
    double blurValue = 0,
    Color? targetHighlightBorderColor,
    double targetHighlightBorderWidth = 0,
    VoidCallback? onBarrierTap,
    bool disableBarrierInteraction = false,
  }) {
    return TargetLayer(
      key: key,
      targetRects: targetRect == null ? const [] : [targetRect],
      barrierColor: barrierColor,
      targetPadding: targetPadding,
      targetShapeBorder: targetShapeBorder,
      targetBorderRadius: targetBorderRadius,
      targetHighlightBorderColor: targetHighlightBorderColor,
      targetHighlightBorderWidth: targetHighlightBorderWidth,
      blurValue: blurValue,
      onBarrierTap: onBarrierTap,
      disableBarrierInteraction: disableBarrierInteraction,
    );
  }

  final List<Rect> targetRects;

  /// Color painted over the screen outside highlighted targets.
  final Color barrierColor;

  /// Extra padding applied around each target cut-out.
  final EdgeInsets targetPadding;

  /// Optional shape border used to clip the highlight hole.
  final ShapeBorder? targetShapeBorder;

  /// Fallback corner radius when [targetShapeBorder] is not set.
  final BorderRadius? targetBorderRadius;

  final Color? targetHighlightBorderColor;
  final double targetHighlightBorderWidth;

  /// Backdrop blur strength applied to the barrier (0 disables blur).
  final double blurValue;

  /// Called when the user taps the dimmed barrier area.
  final VoidCallback? onBarrierTap;

  /// When true, taps pass through the barrier without invoking [onBarrierTap].
  final bool disableBarrierInteraction;

  @override
  Widget build(BuildContext context) {
    final sigma = blurValue.clamp(0.0, 16.0);
    final painter = _TargetMaskPainter(
      targetRects: targetRects,
      barrierColor: barrierColor,
      targetPadding: targetPadding,
      shapeBorder: targetShapeBorder,
      targetBorderRadius: targetBorderRadius,
      targetHighlightBorderColor: targetHighlightBorderColor,
      targetHighlightBorderWidth: targetHighlightBorderWidth,
    );

    final barrierChild = disableBarrierInteraction
        ? const SizedBox.expand()
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBarrierTap,
            child: const SizedBox.expand(),
          );

    Widget child = CustomPaint(
      painter: painter,
      child: barrierChild,
    );

    if (sigma > 0) {
      // Clip blur to the barrier region only (exclude target holes) so it
      // cannot leak into sibling overlay layers such as the tooltip.
      child = Stack(
        fit: StackFit.expand,
        children: [
          ClipPath(
            clipper: _BarrierPathClipper(
              targetRects: targetRects,
              targetPadding: targetPadding,
              shapeBorder: targetShapeBorder,
              targetBorderRadius: targetBorderRadius,
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: const ColoredBox(color: Color(0x00000000)),
            ),
          ),
          CustomPaint(
            painter: painter,
            child: barrierChild,
          ),
        ],
      );
    }

    return RepaintBoundary(child: child);
  }
}

/// Clips to the dimmed barrier path (full screen minus target cut-outs).
class _BarrierPathClipper extends CustomClipper<Path> {
  _BarrierPathClipper({
    required this.targetRects,
    required this.targetPadding,
    this.shapeBorder,
    this.targetBorderRadius,
  });

  final List<Rect> targetRects;
  final EdgeInsets targetPadding;
  final ShapeBorder? shapeBorder;
  final BorderRadius? targetBorderRadius;

  @override
  Path getClip(Size size) {
    return _TargetMaskPainter.buildBarrierPath(
      size: size,
      targetRects: targetRects,
      targetPadding: targetPadding,
      shapeBorder: shapeBorder,
      targetBorderRadius: targetBorderRadius,
    );
  }

  @override
  bool shouldReclip(covariant _BarrierPathClipper oldClipper) {
    return oldClipper.targetPadding != targetPadding ||
        oldClipper.shapeBorder != shapeBorder ||
        oldClipper.targetBorderRadius != targetBorderRadius ||
        !_TargetMaskPainter.rectsEqual(oldClipper.targetRects, targetRects);
  }
}

class _TargetMaskPainter extends CustomPainter {
  _TargetMaskPainter({
    required this.targetRects,
    required this.barrierColor,
    required this.targetPadding,
    this.shapeBorder,
    this.targetBorderRadius,
    this.targetHighlightBorderColor,
    this.targetHighlightBorderWidth = 0,
  });

  final List<Rect> targetRects;
  final Color barrierColor;
  final EdgeInsets targetPadding;
  final ShapeBorder? shapeBorder;
  final BorderRadius? targetBorderRadius;
  final Color? targetHighlightBorderColor;
  final double targetHighlightBorderWidth;

  final Paint _fillPaint = Paint();
  Path? _cachedCombined;
  Size? _cachedSize;
  List<Rect>? _cachedRects;
  EdgeInsets? _cachedPadding;
  ShapeBorder? _cachedShape;
  BorderRadius? _cachedBorderRadius;

  /// Shared helper for barrier path (full screen minus target holes).
  static Path buildBarrierPath({
    required Size size,
    required List<Rect> targetRects,
    required EdgeInsets targetPadding,
    ShapeBorder? shapeBorder,
    BorderRadius? targetBorderRadius,
  }) {
    final fullPath = Path()..addRect(Offset.zero & size);
    if (targetRects.isEmpty) return fullPath;

    Path holes = Path();
    for (final rect in targetRects) {
      final padded = Rect.fromLTRB(
        rect.left - targetPadding.left,
        rect.top - targetPadding.top,
        rect.right + targetPadding.right,
        rect.bottom + targetPadding.bottom,
      );
      holes = Path.combine(
        PathOperation.union,
        holes,
        _holePath(
          padded,
          shapeBorder: shapeBorder,
          targetBorderRadius: targetBorderRadius,
        ),
      );
    }
    return Path.combine(PathOperation.difference, fullPath, holes);
  }

  static Path _holePath(
    Rect rect, {
    ShapeBorder? shapeBorder,
    BorderRadius? targetBorderRadius,
  }) {
    if (shapeBorder is CircleBorder) {
      final radius = rect.shortestSide / 2;
      return Path()
        ..addOval(Rect.fromCircle(center: rect.center, radius: radius));
    }
    if (shapeBorder is RoundedRectangleBorder) {
      final border = shapeBorder;
      return Path()
        ..addRRect(
          border.borderRadius.resolve(TextDirection.ltr).toRRect(rect),
        );
    }
    final radius =
        targetBorderRadius ?? const BorderRadius.all(Radius.circular(8));
    return Path()..addRRect(radius.resolve(TextDirection.ltr).toRRect(rect));
  }

  static bool rectsEqual(List<Rect>? a, List<Rect> b) {
    if (a == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _fillPaint.color = barrierColor;

    if (targetRects.isEmpty) {
      canvas.drawRect(Offset.zero & size, _fillPaint);
      return;
    }

    final combined = _combinedPath(size);
    canvas.drawPath(combined, _fillPaint);

    if (targetHighlightBorderWidth > 0 && targetHighlightBorderColor != null) {
      final strokePaint = Paint()
        ..color = targetHighlightBorderColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = targetHighlightBorderWidth;
      for (final rect in targetRects) {
        final padded = Rect.fromLTRB(
          rect.left - targetPadding.left,
          rect.top - targetPadding.top,
          rect.right + targetPadding.right,
          rect.bottom + targetPadding.bottom,
        );
        canvas.drawPath(
          _holePath(
            padded,
            shapeBorder: shapeBorder,
            targetBorderRadius: targetBorderRadius,
          ),
          strokePaint,
        );
      }
    }
  }

  Path _combinedPath(Size size) {
    if (_cachedCombined != null &&
        _cachedSize == size &&
        rectsEqual(_cachedRects, targetRects) &&
        _cachedPadding == targetPadding &&
        _cachedShape == shapeBorder &&
        _cachedBorderRadius == targetBorderRadius) {
      return _cachedCombined!;
    }

    final combined = buildBarrierPath(
      size: size,
      targetRects: targetRects,
      targetPadding: targetPadding,
      shapeBorder: shapeBorder,
      targetBorderRadius: targetBorderRadius,
    );
    _cachedCombined = combined;
    _cachedSize = size;
    _cachedRects = List<Rect>.from(targetRects);
    _cachedPadding = targetPadding;
    _cachedShape = shapeBorder;
    _cachedBorderRadius = targetBorderRadius;
    return combined;
  }

  @override
  bool shouldRepaint(covariant _TargetMaskPainter oldDelegate) {
    return !rectsEqual(oldDelegate.targetRects, targetRects) ||
        oldDelegate.barrierColor != barrierColor ||
        oldDelegate.targetPadding != targetPadding ||
        oldDelegate.shapeBorder != shapeBorder ||
        oldDelegate.targetBorderRadius != targetBorderRadius ||
        oldDelegate.targetHighlightBorderColor != targetHighlightBorderColor ||
        oldDelegate.targetHighlightBorderWidth != targetHighlightBorderWidth;
  }
}

/// Glassmorphism backdrop behind tooltip content.
class GlassTooltipBackground extends StatelessWidget {
  /// Creates a frosted-glass container around [child].
  const GlassTooltipBackground({
    super.key,
    required this.child,
    required this.borderRadius,
    this.blurSigma = 12,
    this.backgroundColor,
    this.border,
  });

  /// Tooltip content rendered on top of the glass effect.
  final Widget child;

  /// Corner radius applied to the glass panel.
  final BorderRadius borderRadius;

  /// Gaussian blur strength for the backdrop filter.
  final double blurSigma;

  /// Tint color; when omitted uses semi-transparent white.
  final Color? backgroundColor;

  /// Optional hairline border (e.g. iOS-style edge).
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final tint = backgroundColor ?? Colors.white.withValues(alpha: 0.15);
    final edge =
        border ?? Border.all(color: Colors.white.withValues(alpha: 0.2));

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: borderRadius,
            border: edge,
          ),
          child: child,
        ),
      ),
    );
  }
}
