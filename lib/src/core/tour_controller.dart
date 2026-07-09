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

/// Central tour state — isolated from the main widget tree rebuilds.
class TourController extends ChangeNotifier {
  /// Creates a controller bound to [registry].
  TourController({
    required this.registry,
    this.storage,
    this.analytics,
    this.onFinish,
    this.autoPlayDelay = Duration.zero,
    this.enabled = true,
  });

  final TourRegistry registry;
  final TourStorage? storage;
  final TourAnalytics? analytics;
  final VoidCallback? onFinish;
  Duration autoPlayDelay;
  bool enabled;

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
          .map((key) => registry.findByTargetKey(key) ?? _findByGlobalKey(key))
          .whereType<ShowcaseRegistration>()
          .toList(growable: false);
    }
    return registry.uniqueStepsForTour(tourId);
  }

  ShowcaseRegistration? _findByGlobalKey(GlobalKey key) {
    for (final registration
        in registry.registrationsForTour(activeTourId ?? '')) {
      if (registration.globalKey == key || registration.targetKey == key) {
        return registration;
      }
    }
    return null;
  }

  Future<void> next() => _advance();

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
    await dismiss(abandoned: true, skipped: true);
  }

  Future<void> dismiss({bool abandoned = true, bool skipped = false}) async {
    await _deactivateCurrent(skipped: skipped);
    if (abandoned && activeTourId != null) {
      analytics?.onTourAbandoned?.call(
        activeTourId!,
        _currentIndex + 1,
        _steps.length,
      );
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
      if (_steps.isNotEmpty) {
        status = TourStatus.running;
        if (_currentIndex < 0) {
          _currentIndex = -1;
          _advance();
        } else {
          final expected = _steps[_currentIndex];
          if (_registrationMatchesStep(registration, expected)) {
            _activateStep(registration);
          }
        }
      }
      return;
    }

    if (!isActive) return;

    if (_activeRegistration == null && _currentIndex >= 0) {
      final expected = _steps[_currentIndex];
      if (_registrationMatchesStep(registration, expected)) {
        _activateStep(registration);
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
    await _deactivateCurrent(skipped: skipped);

    final nextIndex = _currentIndex + 1;
    if (nextIndex >= _steps.length) {
      await completeTour();
      return;
    }

    _currentIndex = nextIndex;
    final step = _steps[nextIndex];
    if (!_isTargetVisible(step)) {
      status = TourStatus.waitingForTarget;
      notifyListeners();
      await _scrollToTarget(step);
      return;
    }
    await _activateStep(step);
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
      await Future<void>.delayed(delay);
      if (_activeRegistration?.effectiveId == primary.effectiveId && isActive) {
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
    return context != null && context.findRenderObject()?.attached == true;
  }

  Future<void> _scrollToTarget(ShowcaseRegistration registration) async {
    final context = registration.targetKey.currentContext;
    if (context == null) return;

    await Scrollable.ensureVisible(
      context,
      alignment: registration.config.scrollAlignment,
      duration: registration.config.scrollDuration,
      curve: Curves.easeInOut,
    );

    // Deferred measurement after scroll settles.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (_currentIndex >= 0 &&
        _currentIndex < _steps.length &&
        _registrationMatchesStep(registration, _steps[_currentIndex])) {
      await _activateStep(registration);
    }
  }

  void handleTargetTap() {
    final config = activeConfig;
    config?.onTargetClick?.call();
    if (config?.disposeOnTap ?? false) {
      dismiss();
      return;
    }
    next();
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
    dismiss();
  }

  void setEnabled(bool value) {
    if (enabled == value) return;
    enabled = value;
    if (!value) dismiss(abandoned: true);
    notifyListeners();
  }

  void _reset() {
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
