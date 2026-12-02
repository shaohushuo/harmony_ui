import 'package:flutter/material.dart';

import '../theme/ohos_geometry.dart';
import '../theme/ohos_stroke.dart';
import '../theme/ohos_theme.dart';
import 'ohos_focus_ring.dart';

/// 给「自己管手势」的控件补上 PC / 2in1 的指针与键盘反馈。
///
/// [OhosPressFeedback] 已经覆盖了按钮、列表项、页签等大多数可点区域；开关、
/// 复选框、单选框为了保留自己的语义与手势，没有走那层。这个小组件只做三件
/// 事，不接管点击：
///
/// * 鼠标进入热区时铺一层 `interactiveHoverColor`（5% 前景色）；
/// * 指针变 [SystemMouseCursors.click]；
/// * 键盘 Tab 聚焦后画 `interactiveFocusColor` 光圈，Enter / Space 激活。
///
/// 与 [OhosPressFeedback] 同一个平台坑：`FocusableActionDetector` 的
/// `onShowHoverHighlight` / `onShowFocusHighlight` 受 `highlightMode` 控制，
/// 而 OHOS 在自动模式下被判成 touch，所以悬停与光标必须走裸 [MouseRegion]，
/// 聚焦走 `onFocusChange`。
class OhosInteractionRegion extends StatefulWidget {
  const OhosInteractionRegion({
    super.key,
    required this.child,
    this.enabled = true,
    this.onActivate,
    this.borderRadius,
    this.hoverColor,
    this.focusColor,
  });

  /// 被包裹的控件；它自己负责绘制与手势。
  final Widget child;

  /// false 时不响应悬停 / 焦点 / 键盘激活，光标也退回默认箭头。
  final bool enabled;

  /// 键盘 Enter / Space 时调用。鼠标 / 手指点击仍由 [child] 自己处理。
  final VoidCallback? onActivate;

  /// 悬停底色与聚焦光圈的圆角，应与控件自身形状一致。
  final BorderRadius? borderRadius;

  /// 悬停色；默认取主题 `interactiveHoverColor`。
  final Color? hoverColor;

  /// 聚焦色；默认取主题 `interactiveFocusColor`。
  final Color? focusColor;

  @override
  State<OhosInteractionRegion> createState() => _OhosInteractionRegionState();
}

class _OhosInteractionRegionState extends State<OhosInteractionRegion> {
  bool _hovered = false;
  bool _focused = false;

  void _setHovered(bool value) {
    if (!mounted || _hovered == value) {
      return;
    }
    setState(() => _hovered = value);
  }

  void _setFocused(bool value) {
    if (!mounted || _focused == value) {
      return;
    }
    setState(() => _focused = value);
  }

  void _activate() {
    if (widget.enabled) {
      widget.onActivate?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    final BorderRadius radius = widget.borderRadius ?? BorderRadius.zero;

    final Color hover =
        widget.hoverColor ?? theme.interactiveHoverColor ?? Colors.transparent;
    final Color hoverOverlay = theme.policy.tint(hover, hover.a);
    final bool showHover = widget.enabled && hoverOverlay.a > 0;

    final Color focus =
        widget.focusColor ?? theme.interactiveFocusColor ?? Colors.transparent;
    final bool showFocus = widget.enabled && focus.a > 0 && _focused;

    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: widget.enabled ? (_) => _setHovered(true) : null,
      onExit: widget.enabled ? (_) => _setHovered(false) : null,
      child: FocusableActionDetector(
        enabled: widget.enabled,
        includeFocusSemantics: false,
        onFocusChange: _setFocused,
        actions: widget.enabled && widget.onActivate != null
            ? <Type, Action<Intent>>{
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (ActivateIntent intent) {
                    _activate();
                    return null;
                  },
                ),
              }
            : null,
        child: Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            widget.child,
            if (showHover)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _hovered ? 1 : 0,
                    duration: OhosGeometry.durationPress,
                    curve: OhosGeometry.easeOut,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: hoverOverlay,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                ),
              ),
            if (showFocus)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: OhosFocusRingPainter(
                      color: focus,
                      gapColor: theme.cardColor,
                      borderRadius: radius,
                      strokeWidth: ohosStrokeWidth(context, 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
