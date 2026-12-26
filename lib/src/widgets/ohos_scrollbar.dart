import '../material_compat.dart';
import 'package:flutter/services.dart';

import '../theme/ohos_motion.dart';
import '../theme/ohos_theme.dart';

import 'device_style.dart';
import 'ohos_device_scope.dart';
import 'ohos_interaction_region.dart';
import 'vision_navigation.dart';

/// 滚动条的官方几何，出自系统资源表 `float.json` 的 `ohos_scroll_bar_pattern`
/// 一组，以及设计规范《滚动条》正文与图注。
class OhosScrollbarMetrics {
  const OhosScrollbarMetrics._();

  /// 静止时的条宽（`ohos_id_scroll_bar_normal_width = 4vp`）。
  ///
  /// 设计规范图注：**「滚动条宽度：4vp，距离屏幕/窗口边缘 4vp」**。
  /// 老实现取 8 —— 那是 Material 的默认厚度，比官方粗一倍。
  static const double width = 4;

  /// 按下 / 拖拽时的条宽（`ohos_id_scroll_bar_active_width = 8vp`）。
  ///
  /// 通过 OhosScrollbar.expandOnInteraction 开启。
  static const double activeWidth = 8;

  /// 拇指最小长度（`ohos_id_scroll_bar_min_height = 48vp`）。
  ///
  /// 图注：「**未激活** 高度随内容自动计算，**最小高度 48vp**」。
  /// `RawScrollbar` 的 `minThumbLength` 默认 18 —— 内容很长时拇指缩成一小段，
  /// 既抓不住，也看不出「我现在在全文的哪个位置」。
  static const double minThumbLength = 48;

  /// 与屏幕 / 窗口边缘的距离（设计规范图注「距离屏幕/窗口边缘 4vp」）。
  static const double edgeMargin = 4;

  /// 无操作后多久淡出（设计规范正文「无任何操作，**2 秒后消失**」）。
  ///
  /// `RawScrollbar` 的 `timeToFade` 默认 600ms —— 手指刚离开拇指它就没了，
  /// 用户来不及确认拖到哪。
  static const Duration timeToFade = Duration(seconds: 2);

  /// 兼容旧调用。启用 expandOnInteraction 即可使用动态宽度。
  static const String activeWidthUnsupported =
      '默认固定宽度，可通过 expandOnInteraction 启用';

  /// 触屏命中带的实际宽度（官方要求 **32vp**）。
  ///
  /// **这个数算得出、改不了**：`RawScrollbarState.hitTestInteractive` 把半径
  /// 写死成 `_kMinInteractiveSize / 2 = 24`：
  ///
  /// ```dart
  /// paddedRect = interactiveRect.expandToInclude(
  ///   Rect.fromCircle(center: _thumbRect!.center, radius: 24),
  /// );
  /// ```
  ///
  /// 拇指中轴线距窗口右沿 `edgeMargin + width / 2 = 6`，命中带因此从
  /// `窗口宽 − (24 + 6)` 起算，宽 **30vp**（老实现贴边、条宽 8，恰好 32）。
  ///
  /// 补回那 2vp 只有两条路 —— 把条推离边缘到 2vp（违反「距边缘 4vp」），
  /// 或自己实现整套滚动条手势（拖拽 / 轨道点击 / 嵌套滚动 / 惯性全在手势层
  /// 里，等于重写 `RawScrollbar`）。**两者都比 2vp 贵**，所以本库取 30vp
  /// 并留痕，不假装做到了 32。
  static double get touchWidth => 24 + edgeMargin + width / 2;
}

/// A scrollbar with HarmonyOS-styled rounded thumb, the counterpart of
/// Flutter's [Scrollbar].
///
/// 与 `RawScrollbar` 默认值的三处差异，全部有官方出处（见
/// [OhosScrollbarMetrics]）：条宽 4vp 而不是 8vp、拇指最小 48vp 而不是 18vp、
/// 无操作 2 秒后淡出而不是 0.6 秒。拇指距窗口右沿 4vp。
///
/// 未实现「按下加粗到 8vp」与「热区 32vp」，两处的原因都在
/// [OhosScrollbarMetrics] 里写清了，不再重复。
class OhosScrollbar extends StatelessWidget {
  const OhosScrollbar({
    super.key,
    required this.controller,
    this.child,
    this.thumbColor,
    this.thickness = OhosScrollbarMetrics.width,
    this.minThumbLength = OhosScrollbarMetrics.minThumbLength,
    this.edgeMargin = OhosScrollbarMetrics.edgeMargin,
    this.thumbRadius,
    this.thumbVisibility,
    this.expandOnInteraction = false,
  });

  /// Scroll controller attached to the scrollable child.
  final ScrollController controller;

  /// The scrollable widget.
  ///
  /// 可空：官方 `ScrollBar` 允许**无子节点**单独存在 —— 只绑定 [controller]
  /// 画一条滚动条（拇指位置由 controller 的可滚动内容决定），用于自定义布局里
  /// 滚动条与内容分离的场景。
  final Widget? child;

  /// Thumb color; defaults to a 30% primary-text tint.
  final Color? thumbColor;

  /// 条宽（官方静止态 4vp）。
  final double thickness;

  /// 拇指的最小长度（官方 48vp）。传 0 关闭下限。
  final double minThumbLength;

  /// 拇指与窗口右沿的距离（官方 4vp）。
  final double edgeMargin;

  /// 拇指圆角；null 时取「条宽的一半」，即胶囊形。
  final double? thumbRadius;

  /// 常驻显示（对应官方 `BarState.On`）。null 跟随 `ScrollbarThemeData`。
  final bool? thumbVisibility;
  final bool expandOnInteraction;

  @override
  Widget build(BuildContext context) {
    Widget viewport() {
      final content = child ?? const SizedBox.shrink();
      if (!OhosDeviceScope.isVisionOf(context) || child == null) return content;
      return Focus(
        canRequestFocus: false,
        onKeyEvent: (node, e) {
          if (e is KeyUpEvent || controller.positions.length != 1) {
            return KeyEventResult.ignored;
          }
          // Let focus traversal scroll interactive rows into view. Page only
          // when the viewport itself is the primary target.
          if (!node.children.any((child) => child.hasPrimaryFocus)) {
            return KeyEventResult.ignored;
          }
          final position = controller.position;
          if (!position.hasContentDimensions) return KeyEventResult.ignored;
          final d = visionDirection(e.logicalKey);
          final delta = switch (d) {
            TraversalDirection.down when position.axis == Axis.vertical => 1,
            TraversalDirection.up when position.axis == Axis.vertical => -1,
            TraversalDirection.right when position.axis == Axis.horizontal => 1,
            TraversalDirection.left when position.axis == Axis.horizontal => -1,
            _ => 0,
          };
          if (delta == 0) return KeyEventResult.ignored;
          final next =
              (position.pixels +
                      (axisDirectionIsReversed(position.axisDirection)
                              ? -delta
                              : delta) *
                          position.viewportDimension *
                          .8)
                  .clamp(position.minScrollExtent, position.maxScrollExtent);
          if (next == position.pixels) return KeyEventResult.ignored;
          position.jumpTo(next);
          return KeyEventResult.handled;
        },
        child: OhosInteractionRegion(child: content),
      );
    }

    final OhosThemeData theme = OhosTheme.of(context);
    final Color color =
        thumbColor ?? theme.policy.line(theme.textPrimaryColor, 0.30);
    final limited = OhosCockpitScope.maybeOf(context)?.restricted ?? false;
    if (!limited && (expandOnInteraction || isOhosPc(context))) {
      return _ActiveScrollbar(
        controller: controller,
        thumbVisibility: thumbVisibility,
        thickness: thickness,
        radius: thumbRadius == null ? null : Radius.circular(thumbRadius!),
        thumbColor: color,
        minThumbLength: minThumbLength,
        timeToFade: OhosScrollbarMetrics.timeToFade,
        fadeDuration: ohosMotion(context, const Duration(milliseconds: 300)),
        padding: EdgeInsets.only(right: edgeMargin),
        child: viewport(),
      );
    }
    return RawScrollbar(
      interactive: limited ? false : null,
      controller: controller,
      thickness: thickness,
      radius: Radius.circular(thumbRadius ?? thickness / 2),
      thumbColor: color,
      minThumbLength: minThumbLength,
      timeToFade: OhosScrollbarMetrics.timeToFade,
      fadeDuration: ohosMotion(context, const Duration(milliseconds: 300)),
      thumbVisibility: thumbVisibility,
      // 与窗口右沿的间距。`padding` 而不是 `crossAxisMargin`：后者把轨道一起
      // 撑宽（`thickness + 2 * crossAxisMargin`），会在拇指两侧多画两条灰底。
      padding: EdgeInsets.only(right: edgeMargin),
      // 3.35.7 的 RawScrollbar 仍要求非空 child：无子节点时给零尺寸占位，
      // 拇指由 controller 关联的（外部）可滚动内容驱动，不影响渲染。
      child: viewport(),
    );
  }
}

class _ActiveScrollbar extends RawScrollbar {
  const _ActiveScrollbar({
    required super.child,
    super.controller,
    super.thumbVisibility,
    super.thickness,
    super.radius,
    super.thumbColor,
    super.minThumbLength,
    super.timeToFade,
    super.fadeDuration,
    super.padding,
  });
  @override
  RawScrollbarState<_ActiveScrollbar> createState() => _ActiveScrollbarState();
}

class _ActiveScrollbarState extends RawScrollbarState<_ActiveScrollbar> {
  late final _width = AnimationController(vsync: this)
    ..addListener(_paintWidth);
  int? _pointer;
  bool _hover = false;
  void _animate() {
    _width.duration = ohosMotion(context, const Duration(milliseconds: 150));
    if (_hover || _pointer != null) {
      _width.forward();
    } else {
      _width.reverse();
    }
  }

  void _paintWidth() {
    final normal = widget.thickness ?? OhosScrollbarMetrics.width;
    final value =
        normal +
        (OhosScrollbarMetrics.activeWidth - normal).clamp(
              0.0,
              double.infinity,
            ) *
            _width.value;
    scrollbarPainter.updateThickness(
      value,
      widget.radius ?? Radius.circular(value / 2),
    );
  }

  @override
  void updateScrollbarPainter() {
    super.updateScrollbarPainter();
    _paintWidth();
  }

  @override
  void handleHover(PointerHoverEvent event) {
    super.handleHover(event);
    final over = isPointerOverThumb(event.position, event.kind);
    if (_hover != over) {
      _hover = over;
      _animate();
    }
  }

  @override
  void handleHoverExit(PointerExitEvent event) {
    super.handleHoverExit(event);
    _hover = false;
    _animate();
  }

  void _end(PointerEvent e) {
    if (mounted && e.pointer == _pointer) {
      _pointer = null;
      _hover = false;
      _animate();
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      if (isPointerOverThumb(e.position, e.kind)) {
        _pointer = e.pointer;
        _animate();
      }
    },
    onPointerUp: _end,
    onPointerCancel: _end,
    child: super.build(context),
  );
  @override
  void dispose() {
    _width.dispose();
    super.dispose();
  }
}
