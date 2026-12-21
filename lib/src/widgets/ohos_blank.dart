import 'package:flutter/material.dart';

/// A flexible blank area used to push content, matching the "空白" control in
/// the HarmonyOS design guideline (e.g. an empty list bottom).
///
/// This is a **spacer**, not an empty state: it paints nothing and carries no
/// icon or copy. For "no data yet" screens compose the usual
/// icon + title + hint column; the library does not ship an empty-state widget.
///
/// When placed inside a bounded box (e.g. wrapped by `Expanded` in a `Column`)
/// the blank fills the available space; in an unbounded context (e.g. directly
/// inside a `ListView`) it only occupies [minSize] so it never creates
/// endless scrolling space.
class OhosBlank extends StatelessWidget {
  const OhosBlank({super.key, this.minSize = 0, this.axis = Axis.vertical});

  /// 无界时给定留白的主轴。Row 内可使用 horizontal 加 minSize。
  final Axis axis;

  /// 主轴无界时使用该长度，有界时填充父级分配的空间。
  final double minSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final min = minSize.isFinite && minSize > 0 ? minSize : 0.0;
        return SizedBox(
          width: constraints.hasBoundedWidth
              ? constraints.maxWidth
              : axis == Axis.horizontal
              ? min
              : 0,
          height: constraints.hasBoundedHeight
              ? constraints.maxHeight
              : axis == Axis.vertical
              ? min
              : 0,
        );
      },
    );
  }
}
