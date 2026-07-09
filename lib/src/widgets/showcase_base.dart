import 'package:flutter/material.dart';

import '../core/introduce_me_theme.dart';
import '../core/showcase_scope.dart';
import '../core/showcase_step.dart';
import '../core/tour_controller.dart';
import '../core/tour_registry.dart';
import 'showcase.dart';

/// Shared state logic for [Showcase] variants.
abstract class ShowcaseBaseState<T extends StatefulWidget> extends State<T> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  ShowcaseRegistration? _registration;
  TourRegistry? _cachedRegistry;
  TourController? _cachedController;

  ShowcaseStepConfig buildConfig(IntroduceMeTheme theme);
  GlobalKey? get externalKey;
  bool get requiresAutoRegistration => false;
  Widget get showcaseChild;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cachedRegistry = context
        .findAncestorWidgetOfExactType<IntroduceMeScopeInherited>()
        ?.registry;
    _cachedController = context
        .findAncestorWidgetOfExactType<IntroduceMeScopeInherited>()
        ?.controller;
    _register();
  }

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregister();
    _register();
  }

  void _register() {
    final registry = _cachedRegistry;
    if (registry == null) return;

    final theme = IntroduceMeTheme.of(context);
    final config = buildConfig(theme);

    if (requiresAutoRegistration &&
        (config.id == null || config.tourId == null)) {
      assert(false, 'Showcase.auto requires id and tourId');
      return;
    }

    _registration = ShowcaseRegistration(
      config: config,
      layerLink: _layerLink,
      targetKey: _targetKey,
      globalKey: externalKey,
    );

    registry.register(_registration!);
    _cachedController?.onTargetMounted(_registration!);
  }

  void _unregister() {
    if (_registration != null) {
      _cachedRegistry?.unregister(_registration!);
      _cachedController?.onTargetUnmounted(_registration!);
      _registration = null;
    }
  }

  @override
  void dispose() {
    _unregister();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: KeyedSubtree(
        key: externalKey ?? _targetKey,
        child: showcaseChild,
      ),
    );
  }
}
