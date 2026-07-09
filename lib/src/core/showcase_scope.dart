import 'package:flutter/material.dart';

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
  });

  final TourController controller;
  final TourRegistry registry;
  final OverlayPortalController overlayController;
  final String scopeName;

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
    this.storage,
    this.analytics,
    this.onFinish,
    this.navigatorObserver,
    this.floatingActionWidget,
    this.scrollLoadingWidget,
  });

  final Widget child;
  final String? scopeName;
  final Color? barrierColor;
  final bool enableShowcase;
  final Duration autoPlayDelay;
  final TourStorage? storage;
  final TourAnalytics? analytics;
  final VoidCallback? onFinish;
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
      autoPlayDelay: widget.autoPlayDelay,
      enabled: widget.enableShowcase,
    );
    _overlayController = OverlayPortalController();
    _handle = IntroduceMeScopeHandle._(
      controller: _controller,
      registry: _registry,
      overlayController: _overlayController,
      scopeName: widget.scopeName ?? 'default',
    );
    _observer = _TourNavigatorObserver(controller: _controller);

    if (widget.scopeName != null) {
      IntroduceMeScope.registerNamed(widget.scopeName!, _handle);
    }
  }

  @override
  void didUpdateWidget(covariant IntroduceMeScopeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.setEnabled(widget.enableShowcase);
    _controller.autoPlayDelay = widget.autoPlayDelay;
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
        child: widget.navigatorObserver != null
            ? _NavigatorInjector(
                observer: widget.navigatorObserver!,
                tourObserver: _observer,
                child: widget.child,
              )
            : widget.child,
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

class _NavigatorInjector extends StatelessWidget {
  const _NavigatorInjector({
    required this.observer,
    required this.tourObserver,
    required this.child,
  });

  final NavigatorObserver observer;
  final _TourNavigatorObserver tourObserver;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// Resumes cross-screen tours when routes change.
class _TourNavigatorObserver extends NavigatorObserver {
  _TourNavigatorObserver({required this.controller});

  final TourController controller;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _resumeIfWaiting();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _resumeIfWaiting();
  }

  void _resumeIfWaiting() {
    if (!controller.isWaiting || controller.activeTourId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final steps = controller.steps;
      if (steps.isNotEmpty && controller.isWaiting) {
        controller.next();
      }
    });
  }
}

/// Alias for [IntroduceMeScopeWidget].
typedef ShowcaseScope = IntroduceMeScopeWidget;

/// Alias for [IntroduceMeScopeWidget].
typedef ShowCaseWidget = IntroduceMeScopeWidget;
