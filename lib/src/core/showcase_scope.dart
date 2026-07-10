import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../analytics/tour_analytics.dart';
import '../persistence/tour_storage.dart';
import '../rendering/overlay_host.dart';
import 'tour_controller.dart';
import 'tour_registry.dart';

/// Named scope handle for multiple independent tour contexts.
class IntroduceMeScopeHandle {
  IntroduceMeScopeHandle._({
    required this.controller,
    required this.registry,
    required this.overlayController,
    required this.scopeName,
    required this.navigatorObserver,
  });

  final TourController controller;
  final TourRegistry registry;
  final OverlayPortalController overlayController;
  final String scopeName;

  /// Attach to [Navigator.observers] so cross-screen tours resume after
  /// route push/pop.
  final NavigatorObserver navigatorObserver;

  Future<void> start(
    String tourId, {
    List<GlobalKey>? keys,
    bool skipPersistenceCheck = false,
    bool force = false,
  }) =>
      controller.start(
        tourId,
        keys: keys,
        skipPersistenceCheck: skipPersistenceCheck,
        force: force,
      );

  Future<void> next() => controller.next();
  Future<void> previous() => controller.previous();
  Future<void> skip() => controller.skip();
  Future<void> dismiss() => controller.dismiss();
  void setEnabled(bool enabled) => controller.setEnabled(enabled);

  /// App-supplied branching logic consulted before every automatic advance.
  /// See [OnDetermineNextStep].
  OnDetermineNextStep? get onDetermineNextStep => controller.onDetermineNextStep;
  set onDetermineNextStep(OnDetermineNextStep? value) =>
      controller.onDetermineNextStep = value;

  /// Whether the active (or [id]) showcase target is currently rendered.
  bool isTargetRendered([String? id]) => controller.isTargetRendered(id);

  bool get isActive => controller.isActive;
  String? get activeTourId => controller.activeTourId;
}

/// Global named scope registry (context-free access).
class IntroduceMeScope {
  IntroduceMeScope._();

  static final Map<String, IntroduceMeScopeHandle> _namedScopes = {};

  static IntroduceMeScopeHandle? getNamed(String name) => _namedScopes[name];

  static void registerNamed(String name, IntroduceMeScopeHandle handle) {
    _namedScopes[name] = handle;
  }

  static void unregisterNamed(String name) {
    _namedScopes.remove(name);
  }

  static IntroduceMeScopeHandle of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<IntroduceMeScopeInherited>();
    assert(inherited != null, 'IntroduceMeScope not found in widget tree');
    return inherited!.handle;
  }

  static IntroduceMeScopeHandle? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<IntroduceMeScopeInherited>()
        ?.handle;
  }

  /// The sole registered named scope, if exactly one exists.
  ///
  /// Used as a fallback for widgets (e.g. [Showcase]) that are not
  /// descendants of the [IntroduceMeScopeWidget] that owns their tour —
  /// for example, when they live on a route pushed via [Navigator] outside
  /// the subtree that established the [IntroduceMeScopeInherited] context.
  /// This only applies unambiguously when a single scope is active.
  static IntroduceMeScopeHandle? get defaultScope =>
      _namedScopes.length == 1 ? _namedScopes.values.first : null;
}

/// Main wrapper — context-free by design with named scope support.
class IntroduceMeScopeWidget extends StatefulWidget {
  const IntroduceMeScopeWidget({
    super.key,
    required this.child,
    this.scopeName,
    this.barrierColor,
    this.enableShowcase = true,
    this.autoPlayDelay = Duration.zero,
    this.routeSettleDelay = const Duration(milliseconds: 300),
    this.missingTargetTimeout = const Duration(milliseconds: 640),
    this.enableAutoScroll = true,
    this.skipIfTargetNotPresent = false,
    this.enableSemantics = true,
    this.storage,
    this.analytics,
    this.onFinish,
    this.onDismiss,
    this.onDetermineNextStep,
    this.navigatorObserver,
    this.floatingActionWidget,
    this.scrollLoadingWidget,
  });

  final Widget child;
  final String? scopeName;
  final Color? barrierColor;
  final bool enableShowcase;
  final Duration autoPlayDelay;
  final Duration routeSettleDelay;
  final Duration missingTargetTimeout;
  final bool enableAutoScroll;
  final bool skipIfTargetNotPresent;
  final bool enableSemantics;
  final TourStorage? storage;
  final TourAnalytics? analytics;
  final VoidCallback? onFinish;
  final void Function(String tourId, TourDismissReason reason)? onDismiss;

  /// App-supplied branching logic consulted before every automatic advance.
  /// See [OnDetermineNextStep].
  final OnDetermineNextStep? onDetermineNextStep;
  final NavigatorObserver? navigatorObserver;
  final Widget? floatingActionWidget;
  final Widget? scrollLoadingWidget;

  @override
  State<IntroduceMeScopeWidget> createState() => _IntroduceMeScopeWidgetState();
}

class _IntroduceMeScopeWidgetState extends State<IntroduceMeScopeWidget> {
  late final TourRegistry _registry;
  late final TourController _controller;
  late final OverlayPortalController _overlayController;
  late final IntroduceMeScopeHandle _handle;
  late final _TourNavigatorObserver _observer;

  @override
  void initState() {
    super.initState();
    _registry = TourRegistry();
    _controller = TourController(
      registry: _registry,
      storage: widget.storage,
      analytics: widget.analytics,
      onFinish: widget.onFinish,
      onDismiss: widget.onDismiss,
      onDetermineNextStep: widget.onDetermineNextStep,
      autoPlayDelay: widget.autoPlayDelay,
      routeSettleDelay: widget.routeSettleDelay,
      missingTargetTimeout: widget.missingTargetTimeout,
      enabled: widget.enableShowcase,
      enableAutoScroll: widget.enableAutoScroll,
      skipIfTargetNotPresent: widget.skipIfTargetNotPresent,
      enableSemantics: widget.enableSemantics,
    );
    _overlayController = OverlayPortalController();
    _observer = _TourNavigatorObserver(controller: _controller);
    _controller.onRequestPopRoute = _observer.popRouteIfNeeded;
    _handle = IntroduceMeScopeHandle._(
      controller: _controller,
      registry: _registry,
      overlayController: _overlayController,
      scopeName: widget.scopeName ?? 'default',
      navigatorObserver: _observer,
    );

    if (widget.scopeName != null) {
      IntroduceMeScope.registerNamed(widget.scopeName!, _handle);
    }
  }

  @override
  void didUpdateWidget(covariant IntroduceMeScopeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.setEnabled(widget.enableShowcase);
    _controller.autoPlayDelay = widget.autoPlayDelay;
    _controller.routeSettleDelay = widget.routeSettleDelay;
    _controller.missingTargetTimeout = widget.missingTargetTimeout;
    _controller.enableAutoScroll = widget.enableAutoScroll;
    _controller.skipIfTargetNotPresent = widget.skipIfTargetNotPresent;
    _controller.enableSemantics = widget.enableSemantics;
    _controller.onDetermineNextStep = widget.onDetermineNextStep;
  }

  @override
  void dispose() {
    if (widget.scopeName != null) {
      IntroduceMeScope.unregisterNamed(widget.scopeName!);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IntroduceMeScopeInherited(
      handle: _handle,
      registry: _registry,
      controller: _controller,
      child: OverlayHost(
        controller: _controller,
        overlayController: _overlayController,
        barrierColor: widget.barrierColor,
        floatingActionWidget: widget.floatingActionWidget,
        scrollLoadingWidget: widget.scrollLoadingWidget,
        child: widget.child,
      ),
    );
  }
}

class IntroduceMeScopeInherited extends InheritedWidget {
  const IntroduceMeScopeInherited({
    super.key,
    required this.handle,
    required this.registry,
    required this.controller,
    required super.child,
  });

  final IntroduceMeScopeHandle handle;
  final TourRegistry registry;
  final TourController controller;

  @override
  bool updateShouldNotify(IntroduceMeScopeInherited oldWidget) =>
      handle != oldWidget.handle;
}

/// Resumes cross-screen tours when routes change.
class _TourNavigatorObserver extends NavigatorObserver {
  _TourNavigatorObserver({required this.controller});

  final TourController controller;

  /// Pops the navigator when safe — used when the next tour step lives on
  /// the route underneath a pushed screen.
  void popRouteIfNeeded() {
    final navigator = this.navigator;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _onRouteChanged(route: route, isPop: false);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _onRouteChanged(route: route, isPop: true);
  }

  void _onRouteChanged({required Route<dynamic> route, required bool isPop}) {
    if (controller.activeTourId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        controller.onNavigatorRouteChanged(route: route, isPop: isPop),
      );
    });
    // Guard against the (unlikely) case of a route change with no other
    // frame pending — otherwise the callback above could sit queued
    // indefinitely instead of resuming the cross-screen tour.
    SchedulerBinding.instance.ensureVisualUpdate();
  }
}

/// Alias for [IntroduceMeScopeWidget].
typedef ShowcaseScope = IntroduceMeScopeWidget;

/// Alias for [IntroduceMeScopeWidget].
typedef ShowCaseWidget = IntroduceMeScopeWidget;
