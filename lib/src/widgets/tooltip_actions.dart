import 'package:flutter/material.dart';

import '../rendering/tooltip_layer.dart';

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

/// Where action buttons are rendered relative to the tooltip card.
enum TooltipActionPosition {
  /// Inside the tooltip card (default).
  inside,

  /// Below the tooltip card as a separate row.
  outside,
}

/// A single action button rendered in the default tooltip footer.
class TooltipActionButton {
  /// Creates a tooltip footer button with [label] and optional [onTap].
  const TooltipActionButton({
    required this.label,
    this.type = TooltipActionType.custom,
    this.onTap,
    this.filled = false,
    this.backgroundColor,
    this.textColor,
    this.textStyle,
    this.borderRadius,
    this.padding,
    this.hideWhen,
  });

  final String label;
  final TooltipActionType type;
  final VoidCallback? onTap;

  /// When true, renders the button with a filled background.
  final bool filled;

  final Color? backgroundColor;
  final Color? textColor;
  final TextStyle? textStyle;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;

  /// When this returns true, the button is hidden for the current step.
  final bool Function(TooltipController controller)? hideWhen;
}

/// Layout configuration for tooltip action buttons.
class TooltipActionConfig {
  /// Creates layout options for a row or column of action buttons.
  const TooltipActionConfig({
    this.alignment = MainAxisAlignment.end,
    this.axis = Axis.horizontal,
    this.gap = 8,
    this.position = TooltipActionPosition.inside,
  });

  final MainAxisAlignment alignment;
  final Axis axis;

  /// Spacing between adjacent action buttons.
  final double gap;

  /// Whether buttons sit inside or outside the tooltip card.
  final TooltipActionPosition position;
}
