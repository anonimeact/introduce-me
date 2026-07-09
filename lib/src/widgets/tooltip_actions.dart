import 'package:flutter/material.dart';

/// Built-in action semantics for default tooltip buttons.
enum TooltipActionType {
  /// Advances to the next step.
  next,

  /// Skips the remainder of the tour.
  skip,

  /// Dismisses the current step without finishing the tour.
  dismiss,

  /// Runs a custom [TooltipActionButton.onTap] handler.
  custom,
}

/// A single action button rendered in the default tooltip footer.
class TooltipActionButton {
  /// Creates a tooltip footer button with [label] and optional [onTap].
  const TooltipActionButton({
    required this.label,
    this.type = TooltipActionType.custom,
    this.onTap,
    this.filled = false,
  });

  final String label;
  final TooltipActionType type;
  final VoidCallback? onTap;

  /// When true, renders the button with a filled background.
  final bool filled;
}

/// Layout configuration for tooltip action buttons.
class TooltipActionConfig {
  /// Creates layout options for a row or column of action buttons.
  const TooltipActionConfig({
    this.alignment = MainAxisAlignment.end,
    this.axis = Axis.horizontal,
    this.gap = 8,
  });

  final MainAxisAlignment alignment;
  final Axis axis;

  /// Spacing between adjacent action buttons.
  final double gap;
}
