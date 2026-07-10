import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Coalesces multiple [PositionTracker] dirty marks into one notify per frame.
class FrameCoalescer {
  /// Creates a coalescer that batches callbacks until the next frame.
  FrameCoalescer();

  final Set<VoidCallback> _pending = {};
  bool _scheduled = false;

  /// Schedules [flush] to run once after the current frame.
  void schedule(VoidCallback flush) {
    _pending.add(flush);
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final callbacks = List<VoidCallback>.from(_pending);
      _pending.clear();
      for (final cb in callbacks) {
        cb();
      }
    });
    // A postFrameCallback alone doesn't request a new frame — if this is
    // called with no frame otherwise pending (e.g. right as a route's
    // transition finishes), it could sit queued indefinitely otherwise.
    SchedulerBinding.instance.ensureVisualUpdate();
  }
}

/// Tracks target position with throttled updates during scroll/resize.
class PositionTracker extends ChangeNotifier {
  /// Creates a tracker for the widget identified by [targetKey].
  PositionTracker({
    required this.targetKey,
    required this.layerLink,
    this.throttleDuration = const Duration(milliseconds: 16),
    this.onRectUpdate,
    this.coalescer,
  });

  final GlobalKey targetKey;
  final LayerLink layerLink;
  final Duration throttleDuration;
  final ValueChanged<Rect>? onRectUpdate;
  final FrameCoalescer? coalescer;

  Rect? _targetRect;
  Timer? _throttleTimer;
  bool _dirty = false;
  bool _disposed = false;

  /// Latest global rect of the tracked target, if laid out.
  Rect? get targetRect => _targetRect;

  /// Marks the target as dirty and schedules a throttled rect update.
  void markDirty() {
    if (_disposed) return;
    _dirty = true;
    _scheduleUpdate();
  }

  void _scheduleUpdate() {
    if (_disposed || (_throttleTimer?.isActive ?? false)) return;
    _throttleTimer = Timer(throttleDuration, () {
      if (_disposed || !_dirty) return;
      _dirty = false;
      if (coalescer != null) {
        coalescer!.schedule(_updateRect);
      } else {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!_disposed) _updateRect();
        });
        SchedulerBinding.instance.ensureVisualUpdate();
      }
    });
  }

  void _updateRect() {
    if (_disposed) return;

    final context = targetKey.currentContext;
    if (context == null) {
      if (_targetRect != null) {
        _targetRect = null;
        notifyListeners();
      }
      return;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final offset = renderObject.localToGlobal(Offset.zero);
    final size = renderObject.size;
    final rect = offset & size;

    if (_targetRect != rect) {
      _targetRect = rect;
      onRectUpdate?.call(rect);
      notifyListeners();
    }
  }

  /// Forces an immediate rect update on the next frame.
  void forceUpdate() {
    if (_disposed) return;
    _dirty = true;
    _throttleTimer?.cancel();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) _updateRect();
    });
    // Ensure that frame actually happens — notifyListeners()-driven callers
    // (e.g. right after a cross-screen route settles) may call this with no
    // frame otherwise pending.
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _disposed = true;
    _throttleTimer?.cancel();
    super.dispose();
  }
}

/// Listens for layout/scroll changes and notifies [PositionTracker]s.
class PositionTrackerHost extends StatefulWidget {
  const PositionTrackerHost({
    super.key,
    required this.trackers,
    required this.child,
  });

  /// Convenience for a single tracker.
  factory PositionTrackerHost.single({
    Key? key,
    required PositionTracker tracker,
    required Widget child,
  }) {
    return PositionTrackerHost(
      key: key,
      trackers: [tracker],
      child: child,
    );
  }

  final List<PositionTracker> trackers;
  final Widget child;

  @override
  State<PositionTrackerHost> createState() => _PositionTrackerHostState();
}

class _PositionTrackerHostState extends State<PositionTrackerHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final tracker in widget.trackers) {
        tracker.forceUpdate();
      }
    });
  }

  bool _onNotification(Notification notification) {
    if (notification is ScrollNotification ||
        notification is LayoutChangedNotification) {
      for (final tracker in widget.trackers) {
        tracker.markDirty();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<Notification>(
      onNotification: _onNotification,
      child: widget.child,
    );
  }
}
