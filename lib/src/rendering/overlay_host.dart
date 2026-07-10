import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/introduce_me_theme.dart';
import '../core/showcase_step.dart';
import '../core/tour_controller.dart';
import 'position_tracker.dart';
import 'target_layer.dart';
import 'tooltip_layer.dart';

/// Single reusable overlay host — lean rendering core.
class OverlayHost extends StatefulWidget {
  const OverlayHost({
    super.key,
    required this.controller,
    required this.overlayController,
    required this.child,
    this.barrierColor,
    this.floatingActionWidget,
    this.scrollLoadingWidget,
  });

  final TourController controller;
  final OverlayPortalController overlayController;
  final Widget child;
  final Color? barrierColor;
  final Widget? floatingActionWidget;
  final Widget? scrollLoadingWidget;

  @override
  State<OverlayHost> createState() => _OverlayHostState();
}

class _OverlayHostState extends State<OverlayHost> {
  final FrameCoalescer _coalescer = FrameCoalescer();
  final List<PositionTracker> _trackers = [];
  bool _coalescedDirty = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTourChanged);
  }

  @override
  void didUpdateWidget(covariant OverlayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTourChanged);
      widget.controller.addListener(_onTourChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTourChanged);
    _disposeTrackers();
    super.dispose();
  }

  void _disposeTrackers() {
    for (final tracker in _trackers) {
      tracker.dispose();
    }
    _trackers.clear();
  }

  void _onTourChanged() {
    // Defer overlay mutations — notifyListeners can fire during build/unmount.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncOverlay();
    });
    // A ChangeNotifier's notifyListeners() does not itself request a new
    // frame the way setState() does — if nothing else is currently driving
    // frames (e.g. a route's push/pop transition just finished), the
    // callback above could sit queued indefinitely. Explicitly ensure a
    // frame is scheduled so it actually runs.
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _syncOverlay() {
    _disposeTrackers();

    final registrations = widget.controller.activeRegistrations;
    final isActive = widget.controller.isActive;
    final isWaiting = widget.controller.isWaiting;

    if (registrations.isNotEmpty && isActive) {
      for (final registration in registrations) {
        final tracker = PositionTracker(
          targetKey: registration.targetKey,
          layerLink: registration.layerLink,
          coalescer: _coalescer,
          onRectUpdate: registration.config.onTargetRectUpdate,
        )..addListener(_onPositionChanged);
        _trackers.add(tracker);
        tracker.forceUpdate();
      }
      widget.overlayController.show();
    } else if (isWaiting) {
      widget.overlayController.show();
    } else {
      widget.overlayController.hide();
    }

    if (mounted) setState(() {});
  }

  void _onPositionChanged() {
    _scheduleRebuild();
  }

  void _scheduleRebuild() {
    if (!mounted || _coalescedDirty) return;
    _coalescedDirty = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _coalescedDirty = false;
      if (mounted) setState(() {});
    });
    // See _onTourChanged — this can fire from within another frame's own
    // postFrameCallback phase (e.g. a PositionTracker rect update), when no
    // new frame is otherwise scheduled to flush the callback above.
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  List<Rect> get _targetRects => _trackers
      .map((t) => t.targetRect)
      .whereType<Rect>()
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final theme = IntroduceMeTheme.of(context);
    final config = widget.controller.activeConfig;
    final primary = widget.controller.activeRegistration;

    return OverlayPortal(
      controller: widget.overlayController,
      // Root overlay keeps the tour above routes pushed via Navigator
      // (e.g. Settings) while the scope lives on the home route.
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (context) {
        final waiting = widget.controller.isWaiting;
        final active = widget.controller.isActive;

        if (!waiting && (!active || config == null || primary == null)) {
          return const SizedBox.shrink();
        }

        final stepConfig = config;
        final barrierColor = theme.resolveBarrierColor(
          override: widget.barrierColor,
          opacityOverride: stepConfig?.overlayOpacity,
        );

        final rects = _targetRects;
        final primaryRect = _primaryTrackerRect(primary);

        final floating =
            stepConfig?.floatingActionWidget ?? widget.floatingActionWidget;
        final loading =
            stepConfig?.scrollLoadingWidget ?? widget.scrollLoadingWidget;

        final stackChildren = <Widget>[
          if (stepConfig != null)
            // Isolate barrier blur so BackdropFilter cannot affect tooltip.
            ClipRect(
              child: TargetLayer(
                targetRects: rects,
                barrierColor: barrierColor,
                targetPadding: stepConfig.effectiveTargetPadding,
                targetShapeBorder: stepConfig.targetShapeBorder,
                targetBorderRadius: stepConfig.targetBorderRadius,
                targetHighlightBorderColor:
                    stepConfig.targetHighlightBorderColor,
                targetHighlightBorderWidth:
                    stepConfig.targetHighlightBorderWidth,
                blurValue: stepConfig.cappedBlurValue,
                disableBarrierInteraction: stepConfig.disableBarrierInteraction,
                onBarrierTap: widget.controller.handleBarrierTap,
              ),
            ),
          ..._buildTargetHitAreas(stepConfig),
          if (waiting && loading != null)
            Center(
              child: Material(
                type: MaterialType.transparency,
                child: loading,
              ),
            )
          else if (stepConfig != null && primaryRect != null)
            TooltipLayer(
              config: stepConfig,
              targetRect: primaryRect,
              disableAnimation: stepConfig.disableAnimation,
              animationDuration: stepConfig.animationDuration,
              semanticsEnabled: stepConfig.enableSemantics ??
                  widget.controller.enableSemantics,
              onTap: widget.controller.handleTooltipTap,
              controller: TooltipController(
                stepIndex: widget.controller.currentIndex,
                totalSteps: widget.controller.totalSteps,
                onNext: widget.controller.next,
                onSkip: widget.controller.skip,
                onDismiss: () => widget.controller.dismiss(),
                onPrevious: widget.controller.previous,
              ),
            ),
          if (floating != null && (active || waiting))
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: floating,
                ),
              ),
            ),
        ];

        Widget overlay = Stack(
          fit: StackFit.expand,
          children: stackChildren,
        );

        if (_trackers.isNotEmpty) {
          overlay = PositionTrackerHost(
            trackers: _trackers,
            child: overlay,
          );
        }

        return overlay;
      },
      child: widget.child,
    );
  }

  Rect? _primaryTrackerRect(ShowcaseRegistration? primary) {
    if (primary == null) return null;
    for (final tracker in _trackers) {
      if (identical(tracker.targetKey, primary.targetKey) ||
          tracker.targetKey == primary.targetKey) {
        return tracker.targetRect;
      }
    }
    return _trackers.isNotEmpty ? _trackers.first.targetRect : null;
  }

  List<Widget> _buildTargetHitAreas(ShowcaseStepConfig? config) {
    if (config == null || config.disableDefaultTargetGestures) {
      return const [];
    }

    final widgets = <Widget>[];
    final registrations = widget.controller.activeRegistrations;

    for (var i = 0; i < _trackers.length; i++) {
      final rect = _trackers[i].targetRect;
      if (rect == null) continue;
      final registration = i < registrations.length ? registrations[i] : null;
      final isPrimary = registration == null ||
          registration.effectiveId ==
              widget.controller.activeRegistration?.effectiveId;

      widgets.add(
        Positioned.fromRect(
          rect: rect,
          child: _wrapHitAreaSemantics(
            config: config,
            isPrimary: isPrimary,
            child: GestureDetector(
              onTap: isPrimary ? widget.controller.handleTargetTap : null,
              onDoubleTap: config.onTargetDoubleTap == null
                  ? null
                  : widget.controller.handleTargetDoubleTap,
              onLongPress: config.onTargetLongPress == null
                  ? null
                  : widget.controller.handleTargetLongPress,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _wrapHitAreaSemantics({
    required ShowcaseStepConfig config,
    required bool isPrimary,
    required Widget child,
  }) {
    final enabled = config.enableSemantics ?? widget.controller.enableSemantics;
    if (!enabled) return child;

    final label = [config.title, config.description]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join('. ');
    if (label.isEmpty) return child;

    return Semantics(
      label: label,
      button: true,
      onTap: isPrimary ? widget.controller.handleTargetTap : null,
      child: child,
    );
  }
}
