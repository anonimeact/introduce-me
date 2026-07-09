/// Granular analytics hooks for measuring onboarding funnels.
class TourAnalytics {
  /// Creates analytics callbacks invoked during tour lifecycle events.
  const TourAnalytics({
    this.onStepShown,
    this.onStepSkipped,
    this.onStepCompleted,
    this.onTourAbandoned,
    this.onTourFinished,
  });

  final void Function(String tourId, String stepId, Duration duration)?
      onStepShown;
  final void Function(String tourId, String stepId)? onStepSkipped;
  final void Function(String tourId, String stepId, Duration duration)?
      onStepCompleted;
  final void Function(String tourId, int completedSteps, int totalSteps)?
      onTourAbandoned;
  final void Function(String tourId, Duration totalDuration)? onTourFinished;

  /// Combines this analytics instance with [other], invoking both handlers.
  TourAnalytics merge(TourAnalytics? other) {
    if (other == null) return this;
    return TourAnalytics(
      onStepShown: (tourId, stepId, duration) {
        onStepShown?.call(tourId, stepId, duration);
        other.onStepShown?.call(tourId, stepId, duration);
      },
      onStepSkipped: (tourId, stepId) {
        onStepSkipped?.call(tourId, stepId);
        other.onStepSkipped?.call(tourId, stepId);
      },
      onStepCompleted: (tourId, stepId, duration) {
        onStepCompleted?.call(tourId, stepId, duration);
        other.onStepCompleted?.call(tourId, stepId, duration);
      },
      onTourAbandoned: (tourId, completed, total) {
        onTourAbandoned?.call(tourId, completed, total);
        other.onTourAbandoned?.call(tourId, completed, total);
      },
      onTourFinished: (tourId, duration) {
        onTourFinished?.call(tourId, duration);
        other.onTourFinished?.call(tourId, duration);
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TourAnalytics &&
          runtimeType == other.runtimeType &&
          onStepShown == other.onStepShown &&
          onStepSkipped == other.onStepSkipped &&
          onStepCompleted == other.onStepCompleted &&
          onTourAbandoned == other.onTourAbandoned &&
          onTourFinished == other.onTourFinished;

  @override
  int get hashCode => Object.hash(
        onStepShown,
        onStepSkipped,
        onStepCompleted,
        onTourAbandoned,
        onTourFinished,
      );
}
