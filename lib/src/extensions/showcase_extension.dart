import 'package:flutter/material.dart';

import '../widgets/showcase.dart';

/// One-line extension to make any widget showcase-able.
extension IntroduceMeExtension on Widget {
  /// Wraps [child] with showcase registration metadata.
  ///
  /// Set [auto] to true to use zero-config auto-discovery (requires [id],
  /// [tourId], and [order]).
  Widget introduceMe({
    Key? key,
    String? showcaseKey,
    GlobalKey? targetKey,
    String? id,
    String? tourId,
    int? order,
    String? title,
    String? description,
    TextStyle? titleTextStyle,
    TextStyle? descTextStyle,
    ShapeBorder? targetShapeBorder,
    VoidCallback? onTargetClick,
    bool auto = false,
  }) {
    if (auto) {
      assert(id != null && tourId != null && order != null);
      return Showcase.auto(
        key: key,
        id: id!,
        tourId: tourId!,
        order: order!,
        title: title,
        description: description,
        titleTextStyle: titleTextStyle,
        descTextStyle: descTextStyle,
        targetShapeBorder: targetShapeBorder,
        onTargetClick: onTargetClick,
        child: this,
      );
    }

    return Showcase(
      key: key,
      showcaseKey: targetKey,
      id: id,
      tourId: tourId,
      order: order,
      title: title,
      description: description,
      titleTextStyle: titleTextStyle,
      descTextStyle: descTextStyle,
      targetShapeBorder: targetShapeBorder,
      onTargetClick: onTargetClick,
      child: this,
    );
  }

  /// Shorthand alias for [introduceMe].
  Widget showcase({
    Key? key,
    GlobalKey? targetKey,
    String? id,
    String? tourId,
    int? order,
    String? title,
    String? description,
    bool auto = false,
  }) =>
      introduceMe(
        key: key,
        targetKey: targetKey,
        id: id,
        tourId: tourId,
        order: order,
        title: title,
        description: description,
        auto: auto,
      );
}
