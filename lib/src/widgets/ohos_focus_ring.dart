import 'package:flutter/widgets.dart';

import '../theme/ohos_theme.dart';

/// Opted-in outline themes need a solid keyboard indicator even when
/// translucent interaction overlays are disabled.
Color ohosFocusColor(OhosThemeData theme, Color? override, bool adaptive) {
  if (override != null) return override;
  final color = theme.interactiveFocusColor ?? const Color(0x00000000);
  if (adaptive && theme.usesOutlines && color.a == 0) {
    return theme.policy.line(theme.textPrimaryColor, 1);
  }
  return color;
}

/// 键盘聚焦光圈：外侧 2vp 主题聚焦色，内侧再垫一圈与页面同色的“隔离带”。
///
/// 只画一圈蓝线在实心按钮上会消失 —— 浅色主题的 `interactiveFocusColor`
/// 与 `highlightColor` 是同一个 `#0A59F7`，蓝线落在蓝底按钮上等于没画。
/// 内侧隔离带把蓝线与按钮底色分开，白底 / 深色底都能读出焦点；空心控件
/// 上隔离带与页面同色，不会多出一条边。
class OhosFocusRingPainter extends CustomPainter {
  const OhosFocusRingPainter({
    required this.color,
    required this.gapColor,
    required this.borderRadius,
    required this.strokeWidth,
  });

  /// 聚焦线颜色（主题 `interactiveFocusColor`）。
  final Color color;

  /// 聚焦线与控件底色之间的隔离带颜色。
  final Color gapColor;

  /// 控件圆角；光圈贴着它画。
  final BorderRadius borderRadius;

  /// 取整到设备像素的线宽（见 `ohosStrokeWidth`）。
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || strokeWidth <= 0) {
      return;
    }
    final RRect shape = borderRadius.toRRect(Offset.zero & size);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    // 外圈：贴着盒边。
    canvas.drawRRect(shape.deflate(strokeWidth / 2), paint..color = color);

    // 内圈隔离带：紧贴外圈。完全透明时跳过。
    if (gapColor.a > 0) {
      canvas.drawRRect(
        shape.deflate(strokeWidth * 1.5),
        paint..color = gapColor,
      );
    }
  }

  @override
  bool shouldRepaint(OhosFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.gapColor != gapColor ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
