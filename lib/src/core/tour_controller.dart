import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../analytics/tour_analytics.dart';
import '../persistence/tour_storage.dart';
import 'showcase_step.dart';
import 'tour_registry.dart';

/// Lifecycle state of an active tour.
enum TourStatus {
  /// No tour is running.
  idle,

  /// A tour is actively showing steps.
  running,

  /// Waiting for a target widget to mount before continuing.
  waitingForTarget,

  /// The tour finished all steps or was dismissed.
  completed,
}

/// Why an active tour was dismissed before completing all steps.
enum TourDismissReason {
  /// User tapped skip or the skip action button.
  skipped,

  /// User tapped the dimmed barrier.
  barrierTap,

  /// [IntroduceMeScopeWidget.enableShowcase] was set to false.
  disabledScope,

  /// App called [TourController.dismiss] or equivalent without a finer reason.
  programmatic,
}

/// Called every time the tour is about to advance to the next step, so app
/// code can redirect the tour based on custom (e.g. business/user-state)
/// logic instead of the default in-order flow.
///
/// [currentStep] is the step being left (`null` when the tour is about to
/// present its very first step), [currentIndex] is its index within
/// [steps] (`-1` for the first step), and [steps] is the full, current list
/// of resolved steps for the active tour.
///
/// Return the zero-based index (within [steps]) of the step the tour
/// should jump to next. Return `null` to fall back to the normal, in-order
/// flow. Returning an index that is negative or `>= steps.length` ends the
/// tour, same as running out of steps normally.
///
/// Example:
/// ```dart
/// onDetermineNextStep: (currentStep, currentIndex, steps) {
///   // If the user is a guest, skip straight to the "sign up" step
///   // instead of showing the "manage account" step next.
///   if (currentStep?.config.id == 'step_profile' && !userIsLoggedIn) {
///     return steps.indexWhere((s) => s.config.id == 'step_sign_up');
///   }
///   return null; // otherwise, run normally.
/// },
/// ```
typedef OnDetermineNextStep = FutureOr<int?> Function(
  ShowcaseRegistration? currentStep,
  int currentIndex,
  List<ShowcaseRegistration> steps,
);

/// Central tour state — isolated from the main widget tree rebuilds.
class TourController extends ChangeNotifier {
  /// Creates a controller bound to [registry].
  TourController({
    required this.registry,
    this.storage,
    this.analytics,
    this.onFinish,
    this.onDismiss,
    this.onDetermineNextStep,
    this.autoPlayDelay = Duration.zero,
    this.routeSettleDelay = const Duration(milliseconds: 300),
    this.missingTargetTimeout = const Duration(milliseconds: 640),
    this.enabled = true,
    this.enableAutoScroll = true,
    this.skipIfTargetNotPresent = false,
    this.enableSemantics = true,
  });

  final TourRegistry registry;
  final TourStorage? storage;
  final TourAnalytics? analytics;
  final VoidCallback? onFinish;
  final void Function(String tourId, TourDismissReason reason)? onDismiss;

  /// App-supplied branching logic consulted before every automatic advance.
  /// See [OnDetermineNextStep].
  OnDetermineNextStep? onDetermineNextStep;
  Duration autoPlayDelay;

  /// Extra pause after a route push/pop animation before presenting a
  /// cross-screen step, so target rects are measured on settled layout.
  Duration routeSettleDelay;

  /// How long to wait for a missing target before auto-skipping (when enabled).
  Duration missingTargetTimeout;

  bool enabled;
  bool enableAutoScroll;
  bool skipIfTargetNotPresent;
  bool enableSemantics;

  /// Called when the next step's target lives on a route covered by the
  /// current one (e.g. Home underneath a pushed Settings screen). Apps
  /// should pop the navigator so the tour can resume on the correct route.
  VoidCallback? onRequestPopRoute;

  /// Current high-level tour state.
  TourStatus status = TourStatus.idle;

  /// Id of the tour currently being shown, if any.
  String? activeTourId;
  List<ShowcaseRegistration> _steps = [];
  int _currentIndex = -1;
  ShowcaseRegistration? _activeRegistration;
  List<ShowcaseRegistration> _activeRegistrations = [];
  DateTime? _stepShownAt;
  DateTime? _tourStartedAt;

  /// Bumped every time a new step presentation begins, so a superseded
  /// in-flight presentation (e.g. an abandoned cross-screen wait) can detect
  /// it's stale and stop instead of acting on old state later.
  int _presentationEpoch = 0;

  /// Bumped when auto-play should be cancelled (step change / deactivate).
  int _autoPlayEpoch = 0;

  /// Set when [handleTargetTap] fires [ShowcaseStepConfig.onTargetClick] that
  /// pushes a route whose showcases are not registered yet.
  bool _pendingAdvanceAfterTargetClick = false;
  Timer? _pendingTargetClickAdvanceTimer;

  ShowcaseRegistration? get activeRegistration => _activeRegistration;
  List<ShowcaseRegistration> get activeRegistrations =>
      List.unmodifiable(_activeRegistrations);

  /// Zero-based index of the current step, or -1 when idle.
  int get currentIndex => _currentIndex;

  /// Total number of resolved steps in the active tour.
  int get totalSteps => _steps.length;

  /// Whether a tour is actively presenting steps.
  bool get isActive => status == TourStatus.running;

  /// Whether the tour is paused waiting for a target to appear.
  bool get isWaiting => status == TourStatus.waitingForTarget;

  ShowcaseStepConfig? get activeConfig => _activeRegistration?.config;

  /// Immutable snapshot of steps in the active tour.
  List<ShowcaseRegistration> get steps => List.unmodifiable(_steps);

  /// Starts [tourId], optionally scoped to [keys] and persistence rules.
  Future<void> start(
    String tourId, {
    List<GlobalKey>? keys,
    bool skipPersistenceCheck = false,
    bool force = false,
  }) async {
    if (!enabled && !force) return;

    if (!skipPersistenceCheck && storage != null) {
      final completed = await storage!.isTourCompleted(tourId);
      if (completed) return;
    }

    _steps = _resolveSteps(tourId, keys);
    if (_steps.isEmpty) {
      if (skipIfTargetNotPresent) {
        activeTourId = tourId;
        _tourStartedAt = DateTime.now();
        await completeTour();
        return;
      }
      status = TourStatus.waitingForTarget;
      activeTourId = tourId;
      notifyListeners();
      return;
    }

    activeTourId = tourId;
    _currentIndex = -1;
    _tourStartedAt = DateTime.now();
    status = TourStatus.running;
    await _advance();
  }

  List<ShowcaseRegistration> _resolveSteps(
    String tourId,
    List<GlobalKey>? keys,
  ) {
    if (keys != null && keys.isNotEmpty) {
      return keys
          .map(
            (key) =>
                registry.findByTargetKey(key) ??
                _findByGlobalKey(key, tourId: tourId),
          )
          .whereType<ShowcaseRegistration>()
          .toList(growable: false);
    }
    return registry.uniqueStepsForTour(tourId);
  }

  ShowcaseRegistration? _findByGlobalKey(
    GlobalKey key, {
    String? tourId,
  }) {
    final resolvedTourId = tourId ?? activeTourId;
    if (resolvedTourId == null || resolvedTourId.isEmpty) return null;

    for (final registration in registry.registrationsForTour(resolvedTourId)) {
      if (identical(registration.globalKey, key) ||
          identical(registration.targetKey, key) ||
          registration.globalKey == key ||
          registration.targetKey == key) {
        return registration;
      }
    }
    return null;
  }

  Future<void> next() => _advance();

  /// Re-presents the step at [_currentIndex] after a route change resolved
  /// a cross-screen wait (see [_TourNavigatorObserver]).
  Future<void> resumeWaitingStep() async {
    if (!isWaiting || activeTourId == null) return;

    final waitingId = _currentIndex >= 0 && _currentIndex < _steps.length
        ? _steps[_currentIndex].effectiveId
        : null;
    _steps = registry.uniqueStepsForTour(activeTourId!);
    if (waitingId != null) {
      final idx = _steps.indexWhere((s) => s.effectiveId == waitingId);
      // The step we were presenting/waiting for is no longer registered
      // (e.g. its route was popped outside the tour's own advance flow via
      // [onTargetUnmounted], rather than via [_maybeRequestPopForCoveredTarget]
      // which keeps [_currentIndex] pointing at the already-resolved next
      // step). Bail instead of reusing [_currentIndex] as a raw array index
      // into the refreshed [_steps] — it may now point at an unrelated step.
      if (idx < 0) return;
      _currentIndex = idx;
    }

    if (_currentIndex < 0 || _currentIndex >= _steps.length) return;

    status = TourStatus.running;
    notifyListeners();
    await _presentStep(_steps[_currentIndex]);
  }

  Future<void> previous() async {
    if (_currentIndex <= 0) return;
    await _deactivateCurrent();
    _currentIndex--;
    await _activateStep(_steps[_currentIndex]);
  }

  Future<void> skip() async {
    final tourId = activeTourId;
    final stepId = _activeRegistration?.effectiveId;
    if (tourId != null && stepId != null) {
      analytics?.onStepSkipped?.call(tourId, stepId);
    }
    await dismiss(
      abandoned: true,
      skipped: true,
      reason: TourDismissReason.skipped,
    );
  }

  Future<void> dismiss({
    bool abandoned = true,
    bool skipped = false,
    TourDismissReason reason = TourDismissReason.programmatic,
  }) async {
    final tourId = activeTourId;
    await _deactivateCurrent(skipped: skipped);
    if (abandoned && tourId != null) {
      analytics?.onTourAbandoned?.call(
        tourId,
        _currentIndex + 1,
        _steps.length,
      );
      onDismiss?.call(tourId, reason);
    }
    _reset();
    notifyListeners();
  }

  Future<void> completeTour() async {
    final tourId = activeTourId;
    if (tourId != null) {
      await storage?.markTourCompleted(tourId);
      if (_tourStartedAt != null) {
        analytics?.onTourFinished?.call(
          tourId,
          DateTime.now().difference(_tourStartedAt!),
        );
      }
      onFinish?.call();
    }
    await dismiss(abandoned: false);
    status = TourStatus.completed;
    notifyListeners();
  }

  void onTargetMounted(ShowcaseRegistration registration) {
    if (activeTourId == null) return;

    if (status == TourStatus.waitingForTarget &&
        registration.config.tourId == activeTourId) {
      _steps = registry.uniqueStepsForTour(activeTourId!);
      if (_steps.isEmpty) return;

      if (_currentIndex < 0) {
        status = TourStatus.running;
        _currentIndex = -1;
        _advance();
        return;
      }

      // Only claim the waiting state (and hand off to [_presentStep]) when
      // the newly mounted target is actually the one being awaited. A
      // deferred cross-screen advance (see [handleTargetTap]) also sets
      // this status before [_currentIndex] has moved to the next step, so
      // an unrelated target mounting here must not flip status to
      // `running` and hide the waiting overlay prematurely.
      if (_currentIndex < _steps.length) {
        final expected = _steps[_currentIndex];
        if (_registrationMatchesStep(registration, expected)) {
          status = TourStatus.running;
          _presentStep(registration);
        }
      }
      return;
    }

    if (!isActive) return;

    if (_activeRegistration == null && _currentIndex >= 0) {
      final expected = _steps[_currentIndex];
      if (_registrationMatchesStep(registration, expected)) {
        _presentStep(registration);
      }
    } else if (_currentIndex >= 0 && _currentIndex < _steps.length) {
      final currentStep = _steps[_currentIndex];
      if (_registrationMatchesStep(registration, currentStep) &&
          !_activeRegistrations.any(
            (r) => r.effectiveId == registration.effectiveId,
          )) {
        _activeRegistrations = [..._activeRegistrations, registration];
        notifyListeners();
      }
    } else if (_currentIndex + 1 < _steps.length) {
      final nextStep = _steps[_currentIndex + 1];
      if (_registrationMatchesStep(registration, nextStep)) {
        // Target for next step just mounted — ready when user advances.
      }
    }
  }

  void onTargetUnmounted(ShowcaseRegistration registration) {
    if (!_activeRegistrations.any(
      (r) => r.effectiveId == registration.effectiveId,
    )) {
      return;
    }

    final wasPrimary =
        _activeRegistration?.effectiveId == registration.effectiveId;

    _activeRegistrations = _activeRegistrations
        .where((r) => r.effectiveId != registration.effectiveId)
        .toList();

    if (wasPrimary) {
      _activeRegistration = null;
      status = TourStatus.waitingForTarget;
    }

    notifyListeners();
  }

  bool isTargetRendered([String? id]) {
    final ShowcaseRegistration? registration;
    if (id == null) {
      registration = _activeRegistration;
    } else {
      registration = registry.findById(id);
    }
    if (registration == null) return false;
    final context = registration.targetKey.currentContext;
    return context != null && context.findRenderObject()?.attached == true;
  }

  Future<void> _advance({bool skipped = false}) async {
    final previousStep = _currentIndex >= 0 && _currentIndex < _steps.length
        ? _steps[_currentIndex]
        : null;

    await _deactivateCurrent(skipped: skipped);

    if (activeTourId != null) {
      _steps = registry.uniqueStepsForTour(activeTourId!);
    }

    await _goToResolvedNextStep(previousStep);
  }

  /// Resolves and presents the next step after [previousStep], consulting
  /// [onDetermineNextStep] (if set) before falling back to the normal
  /// in-order flow. Ends the tour when no valid next step is found.
  Future<void> _goToResolvedNextStep(
    ShowcaseRegistration? previousStep,
  ) async {
    final previousOrder = previousStep?.config.order ?? -1;
    final overrideIndex = await _resolveOverrideNextIndex(previousStep);
    final nextIndex = overrideIndex ?? _resolveNextStepIndex(previousOrder);

    if (nextIndex < 0 || nextIndex >= _steps.length) {
      await completeTour();
      return;
    }

    _currentIndex = nextIndex;
    await _presentStep(_steps[nextIndex]);
  }

  /// Asks [onDetermineNextStep] where the tour should go next, if a callback
  /// is set. Returns `null` when there is no callback or it defers to the
  /// normal in-order flow.
  Future<int?> _resolveOverrideNextIndex(
    ShowcaseRegistration? previousStep,
  ) async {
    final callback = onDetermineNextStep;
    if (callback == null) return null;

    final currentIndex = previousStep == null
        ? -1
        : _steps.indexWhere((s) => s.effectiveId == previousStep.effectiveId);

    return callback(previousStep, currentIndex, List.unmodifiable(_steps));
  }

  /// Next step by [order], not list index — cross-screen targets may register
  /// after the tour starts (e.g. on a pushed Settings route).
  int _resolveNextStepIndex(int previousOrder) {
    if (_steps.isEmpty) return -1;
    if (previousOrder < 0) return 0;

    for (var i = 0; i < _steps.length; i++) {
      if ((_steps[i].config.order ?? 0) > previousOrder) {
        return i;
      }
    }
    return -1;
  }

  /// Smallest registered [ShowcaseStepConfig.order] strictly greater than
  /// [previousOrder], or null when none exist.
  int? _smallestOrderAfter(int previousOrder) {
    int? smallest;
    for (final step in _steps) {
      final order = step.config.order ?? 0;
      if (order > previousOrder) {
        smallest = smallest == null ? order : math.min(smallest, order);
      }
    }
    return smallest;
  }

  void _scheduleDeferredTargetClickAdvance() {
    _pendingTargetClickAdvanceTimer?.cancel();
    _pendingAdvanceAfterTargetClick = true;
    // Fallback only — [onNavigatorRouteChanged] normally resolves this once
    // the pushed route's transition settles (see [waitForRouteSettle]),
    // which reliably finishes well before this fires. This guards setups
    // where the navigator observer isn't wired up to the pushed route.
    _pendingTargetClickAdvanceTimer = Timer(
      const Duration(seconds: 2),
      () {
        unawaited(_completePendingTargetClickAdvance());
      },
    );
  }

  Future<void> _completePendingTargetClickAdvance() async {
    _pendingTargetClickAdvanceTimer?.cancel();
    if (!_pendingAdvanceAfterTargetClick) return;
    _pendingAdvanceAfterTargetClick = false;
    // [_advance] (invoked by [next]) refreshes [_steps] itself right after
    // capturing the current step's order — refreshing here first would risk
    // [_currentIndex] drifting to the wrong entry if the registry order
    // shifts while cross-screen registration lands.
    await next();
  }

  /// Called by [_TourNavigatorObserver] after a route push/pop so cross-screen
  /// targets can register before the tour advances.
  Future<void> onNavigatorRouteChanged({
    Route<dynamic>? route,
    bool isPop = false,
  }) async {
    await waitForRouteSettle(route: route, isPop: isPop);

    if (_pendingAdvanceAfterTargetClick) {
      await _completePendingTargetClickAdvance();
      return;
    }

    if (isWaiting) {
      await resumeWaitingStep();
    }
  }

  /// Waits for [route]'s transition animation and a short layout settle
  /// period before measuring cross-screen targets.
  Future<void> waitForRouteSettle({
    Route<dynamic>? route,
    bool isPop = false,
  }) async {
    if (route != null) {
      await _waitForRouteAnimation(route, isPop: isPop);
    }

    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;

    if (routeSettleDelay > Duration.zero) {
      await Future<void>.delayed(routeSettleDelay);
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  Future<void> _waitForRouteAnimation(
    Route<dynamic> route, {
    required bool isPop,
  }) async {
    if (route is! ModalRoute) return;
    final animation = route.animation;
    if (animation == null) return;

    final targetStatus =
        isPop ? AnimationStatus.dismissed : AnimationStatus.completed;
    if (animation.status == targetStatus) return;

    final completer = Completer<void>();
    void listener(AnimationStatus status) {
      if (status == targetStatus) {
        animation.removeStatusListener(listener);
        if (!completer.isCompleted) completer.complete();
      }
    }

    animation.addStatusListener(listener);
    await completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        animation.removeStatusListener(listener);
      },
    );
  }

  int _activeOrder() {
    if (_currentIndex >= 0 && _currentIndex < _steps.length) {
      return _steps[_currentIndex].config.order ?? 0;
    }
    return _activeRegistration?.config.order ?? -1;
  }

  bool _effectiveAutoScroll(ShowcaseRegistration step) =>
      step.config.enableAutoScroll ?? enableAutoScroll;

  bool _effectiveSkip(ShowcaseRegistration step) =>
      step.config.skipIfTargetNotPresent ?? skipIfTargetNotPresent;

  int get _missingTargetMaxAttempts =>
      (missingTargetTimeout.inMilliseconds / 16).round().clamp(1, 10000);

  Future<void> _skipStepAndAdvance(
    ShowcaseRegistration registration, {
    required int epoch,
  }) async {
    if (epoch != _presentationEpoch) return;

    final tourId = activeTourId;
    if (tourId != null) {
      analytics?.onStepSkipped?.call(tourId, registration.effectiveId);
    }

    await _deactivateCurrent(skipped: true);

    if (activeTourId != null) {
      _steps = registry.uniqueStepsForTour(activeTourId!);
    }

    await _goToResolvedNextStep(registration);
  }

  /// Scrolls the target into a good viewport position, then activates the step.
  ///
  /// Bumps [_presentationEpoch] so any older in-flight presentation for a
  /// step that's since been superseded (e.g. by [onTargetMounted] resolving
  /// a cross-screen target sooner) stops retrying instead of acting on
  /// stale state once its target happens to become current again.
  Future<void> _presentStep(ShowcaseRegistration step) async {
    final epoch = ++_presentationEpoch;

    if (!_isTargetVisible(step)) {
      final popped = _maybeRequestPopForCoveredTarget(step);
      if (popped) {
        status = TourStatus.waitingForTarget;
        notifyListeners();
        return;
      }
      if (!_effectiveAutoScroll(step)) {
        status = TourStatus.waitingForTarget;
        notifyListeners();
        await _waitForTargetWithoutScroll(step, epoch);
        return;
      }
      await _scrollToTarget(step, epoch);
      return;
    }

    final inScrollable = _hasScrollableAncestor(step);

    if (inScrollable && !_isTargetWellVisible(step)) {
      if (!_effectiveAutoScroll(step)) {
        status = TourStatus.waitingForTarget;
        notifyListeners();
        await _waitForTargetWithoutScroll(step, epoch);
        return;
      }

      status = TourStatus.waitingForTarget;
      notifyListeners();

      final duration = step.config.scrollDuration;
      final context = step.targetKey.currentContext;
      if (context == null) {
        await _scrollToTarget(step, epoch);
        return;
      }

      await Scrollable.ensureVisible(
        context,
        alignment: step.config.scrollAlignment,
        duration: duration,
        curve: Curves.easeInOut,
      );
      await _waitForScrollToSettle(duration);
      if (epoch != _presentationEpoch) return;

      if (!_isTargetWellVisible(step)) {
        await _scrollToTarget(step, epoch);
        return;
      }
    }

    if (epoch != _presentationEpoch) return;
    await _activateStep(step);
  }

  bool _hasScrollableAncestor(ShowcaseRegistration registration) {
    final context = registration.targetKey.currentContext;
    if (context == null) return false;
    return Scrollable.maybeOf(context) != null;
  }

  Future<void> _waitForScrollToSettle(Duration scrollDuration) async {
    await Future<void>.delayed(
      scrollDuration + const Duration(milliseconds: 80),
    );
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _activateStep(ShowcaseRegistration registration) async {
    final tourId = activeTourId;
    final groupId = registration.config.groupId;

    if (groupId != null && tourId != null) {
      _activeRegistrations = registry.registrationsForGroup(
        tourId,
        registration.config.order ?? 0,
        groupId,
      );
      _activeRegistration = _resolvePrimary(_activeRegistrations);
    } else {
      _activeRegistrations = [registration];
      _activeRegistration = registration;
    }

    final primary = _activeRegistration!;
    status = TourStatus.running;
    _stepShownAt = DateTime.now();
    primary.config.onStart?.call();

    if (tourId != null) {
      analytics?.onStepShown?.call(
        tourId,
        primary.effectiveId,
        Duration.zero,
      );
    }

    notifyListeners();

    final delay = primary.config.autoPlayDelay ?? autoPlayDelay;
    if (delay > Duration.zero) {
      final playEpoch = _autoPlayEpoch;
      await Future<void>.delayed(delay);
      if (playEpoch == _autoPlayEpoch &&
          _activeRegistration?.effectiveId == primary.effectiveId &&
          isActive) {
        await next();
      }
    }
  }

  Future<void> _deactivateCurrent({bool skipped = false}) async {
    final primary = _activeRegistration;
    if (primary == null) return;

    primary.config.onComplete?.call();

    final tourId = activeTourId;
    final duration = _stepShownAt != null
        ? DateTime.now().difference(_stepShownAt!)
        : Duration.zero;

    if (tourId != null && !skipped) {
      analytics?.onStepCompleted?.call(
        tourId,
        primary.effectiveId,
        duration,
      );
    }

    _activeRegistration = null;
    _activeRegistrations = [];
    _stepShownAt = null;
    _autoPlayEpoch++;
  }

  ShowcaseRegistration _resolvePrimary(
      List<ShowcaseRegistration> registrations) {
    for (final registration in registrations) {
      if (registration.config.isPrimary) return registration;
    }
    return registrations.first;
  }

  bool _registrationMatchesStep(
    ShowcaseRegistration registration,
    ShowcaseRegistration step,
  ) {
    if (registration.effectiveId == step.effectiveId) return true;
    final groupId = step.config.groupId;
    if (groupId == null) return false;
    return registration.config.groupId == groupId &&
        (registration.config.order ?? 0) == (step.config.order ?? 0) &&
        registration.config.tourId == step.config.tourId;
  }

  bool _isTargetVisible(ShowcaseRegistration registration) {
    final context = registration.targetKey.currentContext;
    if (context == null || context.findRenderObject()?.attached != true) {
      return false;
    }
    // A target whose route is covered by another pushed route (e.g. the
    // previous screen sitting underneath a newly pushed Settings screen)
    // still reports an attached, stale RenderObject — treat it as not
    // visible so the tour waits and correctly resumes once its route is
    // current again (see _TourNavigatorObserver).
    return _isRouteCurrent(context);
  }

  /// Whether [context]'s nearest [ModalRoute] is the top of the navigator
  /// stack (or there is no enclosing route at all, e.g. no Navigator).
  bool _isRouteCurrent(BuildContext context) {
    return ModalRoute.of(context)?.isCurrent ?? true;
  }

  /// If [registration]'s target is attached but its route is covered by
  /// another pushed route, ask the host to pop back so the step can present.
  bool _maybeRequestPopForCoveredTarget(ShowcaseRegistration registration) {
    final context = registration.targetKey.currentContext;
    if (context == null) return false;
    if (context.findRenderObject()?.attached != true) return false;
    if (_isRouteCurrent(context)) return false;
    onRequestPopRoute?.call();
    return true;
  }

  /// Whether the target is substantially visible in the usable viewport.
  ///
  /// Uses the nearest [Scrollable]'s bounds when available (so bottom nav /
  /// app bars are excluded), and reserves room for the tooltip on the
  /// preferred side so a target tucked under a nav bar is not treated as ready.
  bool _isTargetWellVisible(ShowcaseRegistration registration) {
    final metrics = _targetViewportMetrics(registration);
    if (metrics == null) return false;

    final (:targetRect, :viewport) = metrics;
    final usable = _usableViewportForTooltip(
      viewport,
      registration.config.tooltipPlacement,
    );
    final visible = usable.intersect(targetRect);
    if (visible.width <= 0 || visible.height <= 0) return false;

    // Require most of the target height to be on-screen — a tiny sliver
    // at the edge is not enough to present the step.
    final heightFraction = visible.height / targetRect.height;
    if (heightFraction < 0.85) return false;

    final center = targetRect.center;
    return usable.contains(center);
  }

  /// Shrinks [viewport] to leave room for a default tooltip panel.
  Rect _usableViewportForTooltip(
    Rect viewport,
    TooltipPlacement placement,
  ) {
    // Approximate default tooltip + gap + arrow so targets near edges scroll
    // further into view before the step is shown.
    const tooltipRoom = 160.0;
    const edgeInset = 12.0;

    switch (placement) {
      case TooltipPlacement.below:
      case TooltipPlacement.auto:
        return Rect.fromLTRB(
          viewport.left + edgeInset,
          viewport.top + edgeInset,
          viewport.right - edgeInset,
          viewport.bottom - tooltipRoom,
        );
      case TooltipPlacement.above:
        return Rect.fromLTRB(
          viewport.left + edgeInset,
          viewport.top + tooltipRoom,
          viewport.right - edgeInset,
          viewport.bottom - edgeInset,
        );
      case TooltipPlacement.left:
        return Rect.fromLTRB(
          viewport.left + tooltipRoom,
          viewport.top + edgeInset,
          viewport.right - edgeInset,
          viewport.bottom - edgeInset,
        );
      case TooltipPlacement.right:
        return Rect.fromLTRB(
          viewport.left + edgeInset,
          viewport.top + edgeInset,
          viewport.right - tooltipRoom,
          viewport.bottom - edgeInset,
        );
    }
  }

  ({Rect targetRect, Rect viewport})? _targetViewportMetrics(
    ShowcaseRegistration registration,
  ) {
    final context = registration.targetKey.currentContext;
    if (context == null) return null;

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.hasSize ||
        !renderObject.attached) {
      return null;
    }

    final targetRect =
        renderObject.localToGlobal(Offset.zero) & renderObject.size;
    if (targetRect.width <= 0 || targetRect.height <= 0) return null;

    // Prefer the scrollable's painted bounds — this excludes Scaffold chrome
    // such as bottomNavigationBar that MediaQuery.size still includes.
    final scrollable = Scrollable.maybeOf(context);
    final scrollBox = scrollable?.context.findRenderObject();
    if (scrollBox is RenderBox && scrollBox.hasSize && scrollBox.attached) {
      final viewport = scrollBox.localToGlobal(Offset.zero) & scrollBox.size;
      return (targetRect: targetRect, viewport: viewport);
    }

    final mediaQuery = MediaQuery.maybeOf(context);
    if (mediaQuery == null) {
      final view = View.of(context);
      final size = view.physicalSize / view.devicePixelRatio;
      return (targetRect: targetRect, viewport: Offset.zero & size);
    }

    final padding = mediaQuery.padding;
    final viewPadding = mediaQuery.viewPadding;
    final size = mediaQuery.size;
    // Prefer viewPadding so system bars are excluded even when Scaffold
    // already consumed MediaQuery.padding.
    final top = math.max(padding.top, viewPadding.top);
    final bottom = math.max(padding.bottom, viewPadding.bottom);
    final left = math.max(padding.left, viewPadding.left);
    final right = math.max(padding.right, viewPadding.right);
    final viewport = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    return (targetRect: targetRect, viewport: viewport);
  }

  Future<void> _waitForTargetWithoutScroll(
    ShowcaseRegistration registration,
    int epoch,
  ) async {
    final maxAttempts = _missingTargetMaxAttempts;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (epoch != _presentationEpoch) return;

      if (_isTargetVisible(registration) &&
          _isTargetWellVisible(registration) &&
          _currentIndex >= 0 &&
          _currentIndex < _steps.length &&
          _registrationMatchesStep(registration, _steps[_currentIndex])) {
        await _activateStep(registration);
        return;
      }

      if (attempt == maxAttempts - 1 && _effectiveSkip(registration)) {
        await _skipStepAndAdvance(registration, epoch: epoch);
        return;
      }

      await Future<void>.delayed(const Duration(milliseconds: 16));
    }

    if (_effectiveSkip(registration) && epoch == _presentationEpoch) {
      await _skipStepAndAdvance(registration, epoch: epoch);
    }
  }

  Future<void> _scrollToTarget(
    ShowcaseRegistration registration,
    int epoch,
  ) async {
    status = TourStatus.waitingForTarget;
    notifyListeners();

    final maxAttempts = _missingTargetMaxAttempts;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      // A newer presentation (e.g. a cross-screen target resolved via
      // onTargetMounted) has taken over — stop instead of possibly scrolling
      // or activating a step that's no longer the one being presented.
      if (epoch != _presentationEpoch) return;

      final context = registration.targetKey.currentContext;

      // A context whose route is covered by another pushed route (e.g. the
      // previous screen sitting underneath a newly pushed one) is treated
      // like a target that hasn't mounted yet — scrolling it directly would
      // move a screen the user can't see instead of waiting for its route
      // to become current again.
      if (context != null && context.mounted && _isRouteCurrent(context)) {
        final duration = registration.config.scrollDuration;
        await Scrollable.ensureVisible(
          context,
          alignment: registration.config.scrollAlignment,
          duration: duration,
          curve: Curves.easeInOut,
        );

        await _waitForScrollToSettle(duration);
        if (epoch != _presentationEpoch) return;

        if (_isTargetWellVisible(registration) &&
            _currentIndex >= 0 &&
            _currentIndex < _steps.length &&
            _registrationMatchesStep(registration, _steps[_currentIndex])) {
          await _activateStep(registration);
          return;
        }
      } else {
        await _revealOffscreenTarget(registration);
        await WidgetsBinding.instance.endOfFrame;
      }

      await Future<void>.delayed(const Duration(milliseconds: 16));
    }

    if (_effectiveSkip(registration) && epoch == _presentationEpoch) {
      await _skipStepAndAdvance(registration, epoch: epoch);
    }
  }

  /// Nudges the nearest scrollable so an off-screen target can mount.
  Future<void> _revealOffscreenTarget(
    ShowcaseRegistration registration,
  ) async {
    final scrollable = _findScrollableForActiveTour();
    if (scrollable == null) return;

    final position = scrollable.position;
    if (!position.hasPixels) return;

    final viewport = position.viewportDimension;
    if (viewport <= 0) return;

    final duration = registration.config.scrollDuration;
    final curve = Curves.easeInOut;
    final delta = viewport * 0.8;

    // Prefer scrolling down while not at the end, then scroll up from the end.
    // This handles both targets below (lazy list) and above (returning after
    // a deep scroll) without reversing direction mid-search.
    if (position.pixels < position.maxScrollExtent) {
      await position.animateTo(
        (position.pixels + delta).clamp(0.0, position.maxScrollExtent),
        duration: duration,
        curve: curve,
      );
      return;
    }

    if (position.pixels > 0) {
      await position.animateTo(
        (position.pixels - delta).clamp(0.0, position.maxScrollExtent),
        duration: duration,
        curve: curve,
      );
    }
  }

  ScrollableState? _findScrollableForActiveTour() {
    final tourId = activeTourId;
    if (tourId == null) return null;

    ScrollableState? search(Iterable<ShowcaseRegistration> registrations) {
      for (final registration in registrations) {
        final context = registration.targetKey.currentContext;
        if (context == null) continue;
        // Ignore scrollables that belong to a route currently covered by
        // another pushed route (e.g. Home's list sitting underneath
        // Settings) — nudging them would scroll a screen the user can't
        // even see instead of the one that actually holds the target.
        if (!_isRouteCurrent(context)) continue;
        final scrollable = Scrollable.maybeOf(context);
        if (scrollable != null) return scrollable;
      }
      return null;
    }

    return search(registry.registrationsForTour(tourId)) ?? search(_steps);
  }

  Future<void> handleTargetTap() async {
    final config = activeConfig;
    if (config?.onTargetClick != null) {
      final previousOrder = _activeOrder();
      config!.onTargetClick!();

      if (config.disposeOnTap) {
        await dismiss();
        return;
      }

      if (activeTourId != null) {
        _steps = registry.uniqueStepsForTour(activeTourId!);
      }

      // When a higher-order step is already registered but there is a gap
      // (e.g. order 7 on Home while order 5 lives on a route not pushed yet),
      // wait for [onTargetClick]'s navigation to mount the missing target.
      final smallestNext = _smallestOrderAfter(previousOrder);
      if (smallestNext != null && smallestNext <= previousOrder + 1) {
        await next();
        return;
      }

      // The next step likely lives on a route [onTargetClick] just navigated
      // to. Hide this tooltip now instead of leaving it stuck over the
      // outgoing route — [onNavigatorRouteChanged] resolves the actual
      // advance once that route settles (see [waitForRouteSettle]).
      await _deactivateCurrent();
      status = TourStatus.waitingForTarget;
      notifyListeners();
      _scheduleDeferredTargetClickAdvance();
      return;
    }

    if (config?.disposeOnTap ?? false) {
      await dismiss();
      return;
    }
    await next();
  }

  void handleTargetDoubleTap() {
    activeConfig?.onTargetDoubleTap?.call();
  }

  void handleTargetLongPress() {
    activeConfig?.onTargetLongPress?.call();
  }

  void handleTooltipTap() {
    activeConfig?.onToolTipClick?.call();
    next();
  }

  void handleBarrierTap() {
    activeConfig?.onBarrierClick?.call();
    dismiss(reason: TourDismissReason.barrierTap);
  }

  void setEnabled(bool value) {
    if (enabled == value) return;
    enabled = value;
    if (!value) {
      dismiss(reason: TourDismissReason.disabledScope);
    }
    notifyListeners();
  }

  void _reset() {
    _presentationEpoch++;
    _pendingAdvanceAfterTargetClick = false;
    _pendingTargetClickAdvanceTimer?.cancel();
    _pendingTargetClickAdvanceTimer = null;
    status = TourStatus.idle;
    activeTourId = null;
    _steps = [];
    _currentIndex = -1;
    _activeRegistration = null;
    _activeRegistrations = [];
    _stepShownAt = null;
    _tourStartedAt = null;
  }

  @override
  void dispose() {
    _reset();
    super.dispose();
  }
}
