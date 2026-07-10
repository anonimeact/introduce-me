import 'package:flutter/material.dart';

import 'showcase_step.dart';

/// Auto-discovery registry for showcase steps within a scope.
class TourRegistry {
  final Map<String, ShowcaseRegistration> _byId = {};
  final Map<String, List<ShowcaseRegistration>> _byTour = {};
  final Map<String, ShowcaseRegistration> _byTargetKey = {};

  List<ShowcaseRegistration> registrationsForTour(String tourId) {
    final list = _byTour[tourId];
    if (list == null) return const [];
    return List<ShowcaseRegistration>.from(list)
      ..sort((a, b) => (a.config.order ?? 0).compareTo(b.config.order ?? 0));
  }

  /// Unique tour steps: one entry per solo step, or one primary per group.
  List<ShowcaseRegistration> uniqueStepsForTour(String tourId) {
    final all = registrationsForTour(tourId);
    final seenGroups = <String>{};
    final result = <ShowcaseRegistration>[];

    for (final registration in all) {
      final order = registration.config.order ?? 0;
      final groupId = registration.config.groupId;
      if (groupId == null) {
        result.add(registration);
        continue;
      }
      final key = '$order|$groupId';
      if (seenGroups.contains(key)) continue;
      seenGroups.add(key);
      final group = registrationsForGroup(tourId, order, groupId);
      ShowcaseRegistration? primary;
      for (final member in group) {
        if (member.config.isPrimary) {
          primary = member;
          break;
        }
      }
      primary ??= group.isEmpty ? null : group.first;
      if (primary != null) result.add(primary);
    }
    return result;
  }

  List<ShowcaseRegistration> registrationsForGroup(
    String tourId,
    int order,
    String groupId,
  ) {
    final list = registrationsForTour(tourId)
        .where(
          (r) => (r.config.order ?? 0) == order && r.config.groupId == groupId,
        )
        .toList(growable: false);

    if (list.length > ShowcaseStepConfig.maxGroupSize) {
      assert(
        false,
        'Showcase group "$groupId" has ${list.length} targets; '
        'soft cap is ${ShowcaseStepConfig.maxGroupSize}.',
      );
      return list.take(ShowcaseStepConfig.maxGroupSize).toList(growable: false);
    }
    return list;
  }

  ShowcaseRegistration? findById(String id) => _byId[id];

  ShowcaseRegistration? findByTargetKey(GlobalKey key) {
    final byString = _byTargetKey[key.toString()];
    if (byString != null) return byString;

    for (final registration in _byId.values) {
      if (identical(registration.targetKey, key) ||
          identical(registration.globalKey, key) ||
          registration.targetKey == key ||
          registration.globalKey == key) {
        return registration;
      }
    }
    return null;
  }

  void register(ShowcaseRegistration registration) {
    final id = registration.effectiveId;
    _byId[id] = registration;
    _byTargetKey[registration.targetKey.toString()] = registration;
    final globalKey = registration.globalKey;
    if (globalKey != null) {
      _byTargetKey[globalKey.toString()] = registration;
    }

    final tourId = registration.config.tourId;
    if (tourId != null) {
      _byTour.putIfAbsent(tourId, () => []).removeWhere(
            (r) => r.effectiveId == id,
          );
      _byTour[tourId]!.add(registration);
      _byTour[tourId]!.sort(
        (a, b) => (a.config.order ?? 0).compareTo(b.config.order ?? 0),
      );
    }
  }

  void unregister(ShowcaseRegistration registration) {
    final id = registration.effectiveId;
    _byId.remove(id);
    _byTargetKey.remove(registration.targetKey.toString());
    final globalKey = registration.globalKey;
    if (globalKey != null) {
      _byTargetKey.remove(globalKey.toString());
    }

    final tourId = registration.config.tourId;
    if (tourId != null) {
      _byTour[tourId]?.removeWhere((r) => r.effectiveId == id);
      if (_byTour[tourId]?.isEmpty ?? false) {
        _byTour.remove(tourId);
      }
    }
  }

  void clear() {
    _byId.clear();
    _byTour.clear();
    _byTargetKey.clear();
  }
}
