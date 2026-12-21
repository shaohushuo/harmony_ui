import 'package:flutter/widgets.dart';

/// 在打开弹层时获取渲染对象。退场动画中宿主可能已经停用，不能再通过其
/// BuildContext 查找节点，即使此时 mounted 仍为 true。
RenderBox? overlayAnchor(Object? anchor) {
  final context = switch (anchor) {
    GlobalKey key => key.currentContext,
    BuildContext context => context,
    _ => null,
  };
  if (context == null || !context.mounted) return null;
  final box = context.findRenderObject();
  return box is RenderBox ? box : null;
}

/// 每次布局时在当前 Overlay 的局部坐标系内测量，兼容分栏偏移和缩放。
Rect? anchorRect(RenderBox? anchor, RenderBox overlay) {
  if (anchor == null ||
      !anchor.attached ||
      !anchor.hasSize ||
      !overlay.attached ||
      anchor.owner != overlay.owner) {
    return null;
  }
  final rect = MatrixUtils.transformRect(
    anchor.getTransformTo(overlay),
    Offset.zero & anchor.size,
  );
  return rect.isFinite ? rect : null;
}
