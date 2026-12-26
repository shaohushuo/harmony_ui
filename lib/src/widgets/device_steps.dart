import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'ohos_device_scope.dart';
import 'ohos_interaction_region.dart';

/// A single tab stop for an ordered control. A horizontal step follows
/// reading direction, while the visual order of a vertical index is fixed.
Widget stepNavigation(
  BuildContext context, {
  required Widget child,
  required Axis axis,
  required int count,
  required int index,
  required ValueChanged<int>? onChanged,
  required String Function(int) label,
}) {
  if (count < 1 || index < 0 || index >= count) return child;
  if (count < 2 || onChanged == null) {
    return Semantics(value: label(index), child: child);
  }
  void select(int next) {
    if (next >= 0 && next < count && next != index) onChanged(next);
  }

  final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
  bool canMove(int step) =>
      !OhosDeviceScope.isVisionOf(context) ||
      (index + step >= 0 && index + step < count);
  return CallbackShortcuts(
    bindings: {
      if (axis == Axis.horizontal) ...{
        if (canMove(forward))
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              select(index + forward),
        if (canMove(-forward))
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              select(index - forward),
      } else ...{
        if (canMove(1))
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              select(index + 1),
        if (canMove(-1))
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              select(index - 1),
      },
      if (!OhosDeviceScope.isVisionOf(context))
        const SingleActivator(LogicalKeyboardKey.home): () => select(0),
      if (!OhosDeviceScope.isVisionOf(context))
        const SingleActivator(LogicalKeyboardKey.end): () => select(count - 1),
    },
    child: OhosInteractionRegion(
      hoverColor: !OhosDeviceScope.isAdaptiveOf(context)
          ? const Color(0x00000000)
          : null,
      child: Semantics(
        value: label(index),
        increasedValue: index < count - 1 ? label(index + 1) : null,
        decreasedValue: index > 0 ? label(index - 1) : null,
        onIncrease: index < count - 1 ? () => select(index + 1) : null,
        onDecrease: index > 0 ? () => select(index - 1) : null,
        child: child,
      ),
    ),
  );
}
