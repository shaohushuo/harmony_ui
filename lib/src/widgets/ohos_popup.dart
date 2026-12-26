import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ohos_motion.dart';
import '../theme/ohos_stroke.dart';
import '../theme/ohos_theme.dart';
import 'overlay_anchor.dart';

/// 气泡的官方几何，取自参考文档 `ts-universal-attributes-popup.md` 的
/// `PopupOptions` 参数表与设计规范《气泡提示》。
class OhosPopupMetrics {
  const OhosPopupMetrics._();

  /// 圆角（`PopupOptions.radius` 默认 **20vp**）。
  ///
  /// 老实现取 `OhosGeometry.radiusMedium = 16` —— 那是卡片的圆角档，气泡
  /// 官方比它大一档。
  static const double radius = 20;

  /// 箭头宽（`PopupOptions.arrowWidth` 默认 **16vp**）。
  static const double arrowWidth = 16;

  /// 箭头高（`PopupOptions.arrowHeight` 默认 **8vp**）。
  static const double arrowHeight = 8;

  /// 气泡与宿主节点的间距（`PopupOptions.targetSpace` 默认 **8vp**）。
  static const double targetSpace = 8;

  /// 气泡最大宽度上限（设计规范：「最大拉伸到 **400vp** 宽度时不再跟随放大」）。
  ///
  /// 老实现写死 260 —— 那个数官方规格里没有。
  static const double maxWidth = 400;

  /// 气泡到屏幕边缘的最小距离（设计规范：「气泡到屏幕边缘最小可以到 **6vp**，
  /// 以保证尖角与点击元素可以对齐」）。
  static const double edgeMargin = 6;

  /// 箭头到气泡左右边缘的默认间距（设计规范：「箭头的边缘距离气泡边缘的
  /// 默认间距为 **20vp**」）。
  static const double arrowEdgeGap = 20;

  /// 气泡内边距。
  ///
  /// 官方参数表没有这一项（`messageOptions` 只管字体与颜色），取 16 / 10 ——
  /// 与「气泡内文字到框边」的常规留白一致，且和 [radius] 20 相配。
  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 10,
  );

  /// 实际可用的最大宽度：`min(400, 窗口宽 − 两侧 edgeMargin)`。
  ///
  /// 与 `OhosAlertDialog` 同一个道理 —— **400 是上限，不是必然值**。360vp
  /// 屏上直接给 400 会让气泡贴住（甚至溢出）屏幕两侧。
  static double maxWidthFor(Size screen) =>
      math.min(maxWidth, screen.width - edgeMargin * 2);
}

/// 气泡相对宿主的朝向。
enum OhosPopupPlacement {
  /// 气泡在宿主下方，箭头朝上（官方默认 `Placement.Bottom`）。
  bottom,

  /// 气泡在宿主上方，箭头朝下。
  top,
}

/// Shows a pointing bubble popup anchored to a widget (气泡提示 in the
/// HarmonyOS guideline).
///
/// ```dart
/// showOhosPopup(
///   context: context,
///   content: '长按扫码支付',
///   targetKey: myButtonKey,
/// );
/// ```
///
/// 与老实现（无箭头浮层）的差别，全部有官方出处（见 [OhosPopupMetrics]）：
///
/// * **有箭头** —— `enableArrow` 默认 `true`、`arrowWidth 16`、`arrowHeight 8`。
///   箭头是「指向型气泡」的定义特征：没有它，气泡就只是浮在附近的另一个字块，
///   用户读不出「它在说哪个控件」。
/// * **圆角 20 而不是 16**、**最大宽 400 而不是 260**；
/// * **`targetSpace` 8vp**（老实现用 `anchor.dy - 12` 加 `Offset(0,-52)` 两个
///   魔数拼出来的偏移，既不是 8 也不跟随宿主体积）；
/// * **`placement: bottom` 默认**（老实现固定在上方）。
///
/// 箭头位置由「宿主中心投影到气泡上」决定，再夹进 `[arrowEdgeGap, 宽 −
/// arrowEdgeGap]`（设计规范：箭头到气泡边缘默认 20vp，官方 `arrowOffset` 为 0
/// 时箭头落在边缘）。
Future<void> showOhosPopup({
  required BuildContext context,
  required String content,
  required GlobalKey targetKey,

  /// 自定义交互区。第二个参数用于主动关闭，点击外部也会关闭。
  Widget Function(BuildContext context, VoidCallback dismiss)? contentBuilder,

  /// 可由宿主在鼠标离开或页面退出时触发。
  Listenable? dismissSignal,
  Duration duration = const Duration(seconds: 2),
  OhosPopupPlacement placement = OhosPopupPlacement.bottom,
  bool showArrow = true,
  double? maxWidth,
}) {
  final OverlayState overlay = Overlay.of(context);
  final OhosThemeData theme = OhosTheme.of(context);
  final surface = overlay.context.findRenderObject()! as RenderBox;
  final anchor = overlayAnchor(targetKey);
  final done = Completer<void>();
  Timer? timer;
  late final OverlayEntry entry;
  void dismiss() {
    if (done.isCompleted) return;
    timer?.cancel();
    dismissSignal?.removeListener(dismiss);
    entry.remove();
    entry.dispose();
    done.complete();
  }

  entry = OverlayEntry(
    builder: (context) => Positioned.fill(
      child: IgnorePointer(
        ignoring: contentBuilder == null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final target = anchorRect(anchor, surface);
            if (target == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => dismiss());
              return const SizedBox.shrink();
            }
            final insets =
                MediaQuery.paddingOf(context) +
                MediaQuery.viewInsetsOf(context);
            final bounds = insets
                .deflateRect(Offset.zero & constraints.biggest)
                .deflate(OhosPopupMetrics.edgeMargin);
            if (bounds.isEmpty || !bounds.overlaps(target)) {
              return const SizedBox.shrink();
            }
            // PopupOptions 要求两个圆角之间至少留出一个完整箭头。
            final width = math.min(
              bounds.width,
              maxWidth ?? OhosPopupMetrics.maxWidth,
            );
            final fitsArrow =
                width >=
                OhosPopupMetrics.radius * 2 + OhosPopupMetrics.arrowWidth;
            final layout = _PopupLayout(
              bounds: bounds,
              target: target,
              preferred: placement,
              arrow: showArrow && fitsArrow ? OhosPopupMetrics.arrowHeight : 0,
              maxWidth: maxWidth ?? OhosPopupMetrics.maxWidth,
              lineHeight: MediaQuery.textScalerOf(
                context,
              ).scale(theme.typography.bodySmall?.fontSize ?? 14),
            );
            return CustomSingleChildLayout(
              delegate: layout,
              child: TweenAnimationBuilder<double>(
                duration: ohosMotion(
                  context,
                  const Duration(milliseconds: 150),
                ),
                tween: Tween(begin: 0, end: 1),
                builder: (_, value, child) =>
                    Opacity(opacity: value, child: child),
                child: _PopupBody(
                  content: content,
                  theme: theme,
                  layout: layout,
                  custom: contentBuilder == null
                      ? null
                      : TapRegion(
                          onTapOutside: (_) => dismiss(),
                          child: Material(
                            type: MaterialType.transparency,
                            child: SingleChildScrollView(
                              child: Builder(
                                builder: (c) => contentBuilder(c, dismiss),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  overlay.insert(entry);
  dismissSignal?.addListener(dismiss);
  timer = Timer(duration, dismiss);
  return done.future;
}

/// 约束、定位与绘制共用 Overlay 局部坐标。上下各预留一条透明箭头带，
/// 实际只画一侧，翻转时无需预排文字或等下一帧再纠正方向。
class _PopupLayout extends SingleChildLayoutDelegate {
  const _PopupLayout({
    required this.bounds,
    required this.target,
    required this.preferred,
    required this.arrow,
    required this.maxWidth,
    required this.lineHeight,
  });

  final Rect bounds;
  final Rect target;
  final OhosPopupPlacement preferred;
  final double arrow;
  final double maxWidth;
  final double lineHeight;

  double get above => target.top - OhosPopupMetrics.targetSpace - bounds.top;
  double get below =>
      bounds.bottom - target.bottom - OhosPopupMetrics.targetSpace;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = maxWidth.clamp(0.0, bounds.width);
    final minWidth = arrow == 0
        ? 0.0
        : OhosPopupMetrics.arrowEdgeGap * 2 + OhosPopupMetrics.arrowWidth;
    return BoxConstraints(
      minWidth: math.min(width, minWidth),
      maxWidth: width,
      // 不可交互的短提示超长时省略。两侧都放不下一行时允许覆盖宿主。
      maxHeight:
          math.max(above, below) <
              OhosPopupMetrics.padding.vertical + lineHeight + arrow
          ? bounds.height + arrow
          : math.max(above, below) + arrow,
    );
  }

  bool isBelow(Size child) {
    final height = child.height - arrow;
    if (preferred == OhosPopupPlacement.bottom && height <= below) return true;
    if (preferred == OhosPopupPlacement.top && height <= above) return false;
    return below >= above;
  }

  double left(double width) => (target.center.dx - width / 2).clamp(
    bounds.left,
    math.max(bounds.left, bounds.right - width),
  );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final down = isBelow(childSize);
    final dy = down
        ? target.bottom + OhosPopupMetrics.targetSpace
        : target.top - OhosPopupMetrics.targetSpace - childSize.height;
    final minY = bounds.top - (down ? 0 : arrow);
    final maxY = bounds.bottom - childSize.height + (down ? arrow : 0);
    return Offset(left(childSize.width), dy.clamp(minY, math.max(minY, maxY)));
  }

  @override
  bool shouldRelayout(_PopupLayout oldDelegate) =>
      bounds != oldDelegate.bounds ||
      target != oldDelegate.target ||
      preferred != oldDelegate.preferred ||
      arrow != oldDelegate.arrow ||
      lineHeight != oldDelegate.lineHeight ||
      maxWidth != oldDelegate.maxWidth;
}

class _PopupBody extends StatelessWidget {
  const _PopupBody({
    required this.content,
    this.custom,
    required this.theme,
    required this.layout,
  });

  final String content;
  final Widget? custom;
  final OhosThemeData theme;
  final _PopupLayout layout;

  @override
  Widget build(BuildContext context) {
    final Widget bubble = Container(
      padding: OhosPopupMetrics.padding,
      decoration: BoxDecoration(
        color: theme.popupColor,
        borderRadius: BorderRadius.circular(OhosPopupMetrics.radius),
        // 墨水屏上浅阴影在白底上等于没有，改 1px 实线托住边界。
        border: theme.usesOutlines
            ? Border.all(
                color: theme.dividerColor,
                width: ohosStrokeWidth(context, theme.outlineWidth),
              )
            : null,
        boxShadow: !theme.policy.allowsShadow
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child:
          custom ??
          Text(
            content,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            // 这条提示挂在根 Overlay 上，没有 `Material` 祖先，
            // `MaterialApp` 的兜底 `DefaultTextStyle` 会带来黄色双下划线与
            // monospace 字体。`inherit: false` 断掉继承，字体族仍跟随主题。
            style: (theme.typography.bodySmall ?? const TextStyle(fontSize: 14))
                .copyWith(
                  color: theme.textPrimaryColor,
                  decoration: TextDecoration.none,
                  inherit: false,
                ),
          ),
    );
    if (layout.arrow == 0) return bubble;
    return CustomPaint(
      foregroundPainter: _PopupArrowPainter(
        layout: layout,
        color: theme.popupColor,
        outline: theme.usesOutlines ? theme.dividerColor : null,
        outlineWidth: ohosStrokeWidth(context, theme.outlineWidth),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: layout.arrow),
        child: bubble,
      ),
    );
  }
}

class _PopupArrowPainter extends CustomPainter {
  const _PopupArrowPainter({
    required this.layout,
    required this.color,
    required this.outline,
    required this.outlineWidth,
  });

  final _PopupLayout layout;
  final Color color;
  final Color? outline;
  final double outlineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final up = layout.isBelow(size);
    final half = math.min(OhosPopupMetrics.arrowWidth, size.width) / 2;
    final gap = math.min(OhosPopupMetrics.arrowEdgeGap + half, size.width / 2);
    final x = (layout.target.center.dx - layout.left(size.width)).clamp(
      gap,
      size.width - gap,
    );
    final tip = up ? 0.0 : size.height;
    final base = up ? layout.arrow : size.height - layout.arrow;
    final path = Path()
      ..moveTo(x - half, base)
      ..lineTo(x, tip)
      ..lineTo(x + half, base);
    canvas.drawPath(path, Paint()..color = color);
    if (outline != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = outline!
          ..style = PaintingStyle.stroke
          ..strokeWidth = outlineWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_PopupArrowPainter oldDelegate) =>
      layout.shouldRelayout(oldDelegate.layout) ||
      color != oldDelegate.color ||
      outlineWidth != oldDelegate.outlineWidth ||
      outline != oldDelegate.outline;
}
