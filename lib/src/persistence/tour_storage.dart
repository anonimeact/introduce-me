/// Persistence contract for tour completion state.
abstract class TourStorage {
  Future<bool> isTourCompleted(String tourId);

  Future<void> markTourCompleted(String tourId);

  Future<void> resetTour(String tourId);

  Future<void> resetAll();
}

/// In-memory storage for tests and ephemeral tours.
class MemoryTourStorage implements TourStorage {
  final Set<String> _completed = {};

  @override
  Future<bool> isTourCompleted(String tourId) async =>
      _completed.contains(tourId);

  @override
  Future<void> markTourCompleted(String tourId) async {
    _completed.add(tourId);
  }

  @override
  Future<void> resetTour(String tourId) async {
    _completed.remove(tourId);
  }

  @override
  Future<void> resetAll() async {
    _completed.clear();
  }
}
