import 'package:flutter/material.dart';

import '../core/showcase_scope.dart';
import '../persistence/tour_storage.dart';

/// Fluent builder for declarative tour definitions.
class TourBuilder {
  TourBuilder(this.tourId);

  final String tourId;
  final List<TourBuilderStep> _steps = [];
  bool _persist = false;
  TourStorage? _storage;

  TourBuilder step({
    GlobalKey? key,
    String? id,
    int? order,
    required String title,
    required String description,
    String? tourId,
  }) {
    _steps.add(
      TourBuilderStep(
        key: key,
        id: id ?? 'step_${_steps.length}',
        order: order ?? _steps.length,
        title: title,
        description: description,
        tourId: tourId ?? this.tourId,
      ),
    );
    return this;
  }

  TourBuilder persist({TourStorage? storage}) {
    _persist = true;
    _storage = storage;
    return this;
  }

  TourDefinition build() => TourDefinition(
        tourId: tourId,
        steps: List.unmodifiable(_steps),
        persist: _persist,
        storage: _storage,
      );

  Future<void> start(
    BuildContext context, {
    String? scopeName,
  }) async {
    final definition = build();
    final scope = IntroduceMeScope.maybeOf(context) ??
        (scopeName != null ? IntroduceMeScope.getNamed(scopeName) : null) ??
        IntroduceMeScope.getNamed('main') ??
        IntroduceMeScope.getNamed('default');
    assert(
      scope != null,
      'IntroduceMeScope not found. Wrap the app (or route) with '
      'IntroduceMeScopeWidget, or pass scopeName to start().',
    );
    if (scope == null) return;

    if (definition.persist && definition.storage != null) {
      final completed = await definition.storage!.isTourCompleted(tourId);
      if (completed) return;
    }
    final keys = definition.steps
        .map((s) => s.key)
        .whereType<GlobalKey>()
        .toList(growable: false);
    await scope.start(
      tourId,
      keys: keys.isEmpty ? null : keys,
      skipPersistenceCheck: definition.persist,
    );
  }
}

class TourBuilderStep {
  const TourBuilderStep({
    this.key,
    required this.id,
    required this.order,
    required this.title,
    required this.description,
    required this.tourId,
  });

  final GlobalKey? key;
  final String id;
  final int order;
  final String title;
  final String description;
  final String tourId;
}

class TourDefinition {
  const TourDefinition({
    required this.tourId,
    required this.steps,
    this.persist = false,
    this.storage,
  });

  final String tourId;
  final List<TourBuilderStep> steps;
  final bool persist;
  final TourStorage? storage;
}

/// Shorthand for [TourBuilder].
TourBuilder tour(String tourId) => TourBuilder(tourId);
