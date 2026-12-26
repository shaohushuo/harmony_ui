import '../material_compat.dart';

import '../motion/ohos_motion.dart';
import '../theme/ohos_geometry.dart';
import '../theme/ohos_motion.dart';
import '../theme/ohos_stroke.dart';
import '../theme/ohos_theme.dart';
import 'cockpit_layout.dart';
import 'ohos_press_feedback.dart';

/// A swipe action button of an [OhosListItem] (横滑动效按钮).
class OhosSwipeAction {
  const OhosSwipeAction({
    required this.icon,
    this.label,
    this.backgroundColor = const Color(0xFFE3E6EA),
    this.foregroundColor,
    this.onTap,
    this.width = 72,
  });

  /// Action icon (a [SymbolGlyph]-like widget or plain [Icon]).
  final Widget icon;

  /// Optional label shown under the icon.
  final String? label;

  /// Fill color of the action cell.
  final Color backgroundColor;

  /// Icon/label color; defaults to the primary text color.
  final Color? foregroundColor;

  /// Called when the action is tapped (after the item springs open).
  final VoidCallback? onTap;

  /// Cell width in logical pixels.
  final double width;
}

/// A horizontally swipeable HarmonyOS list item, the counterpart of
/// `HdsListItem` with `swipeActionOptions`.
///
/// Swiping left reveals [actions] on the trailing edge; each action opens a
/// callback. When [fullDelete] is true, dragging far enough fires
/// [onFullDelete] and the item animates away — the caller is expected to
/// remove the row from its data source.
class OhosListItem extends StatefulWidget {
  const OhosListItem({
    super.key,
    required this.child,
    this.actions = const <OhosSwipeAction>[],
    this.fullDelete = false,
    this.onFullDelete,
    this.borderRadius = BorderRadius.zero,
    this.deleteThreshold = 0.65,
    this.isSelected = false,
  });

  /// The row content (usually an [OhosListTile] or a custom row).
  final Widget child;

  /// Optional trailing swipe actions (rendered right-aligned behind).
  final List<OhosSwipeAction> actions;

  /// Whether dragging past [deleteThreshold] auto-triggers [onFullDelete].
  final bool fullDelete;

  /// Called when a full-swipe delete is triggered.
  final VoidCallback? onFullDelete;

  /// Corner radius applied to the whole row (clips actions and content).
  final BorderRadius borderRadius;

  /// Fraction of the total action width that counts as a full delete.
  final double deleteThreshold;

  /// 是否处于选中态（官方 `HdsListItem.isSelected`，6.1.0+）。
  ///
  /// true 时在整行铺一层强调色 10% 背板（令牌 `item_selected_alpha = 0.1`），
  /// 与设计图里的浅蓝选中背板一致；背板跟着内容一起横滑，露出后面的动作。
  ///
  /// **墨屏没有这层浅底**：`InkVisualPolicy.tint` 对 alpha ≤ 20% 一律返回透明
  /// （16 级灰里那点差值与白底不可分），所以选中态改画 1px 实色描边——这正是
  /// 墨屏约定里的「留白 + 1px 实线」。整周描边而不是左侧强调条，是因为强调条
  /// 要么占掉 2vp 内容宽度、要么压住文字，而描边画在装饰层里，不参与布局：
  /// 选中/取消切换时子节点的位置与尺寸都不变。
  final bool isSelected;

  @override
  State<OhosListItem> createState() => _OhosListItemState();
}

class _OhosListItemState extends State<OhosListItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _dragStart = 0;
  double _dragTotal = 0;

  double get _actionsWidth {
    double total = 0;
    for (final OhosSwipeAction action in widget.actions) {
      total += action.width;
    }
    return total;
  }

  /// Current content offset in px (positive = actions revealed).
  double get _revealed => _controller.value * _actionsWidth;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      duration: OhosGeometry.durationShort,
      reverseDuration: OhosGeometry.durationShort,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = ohosMotion(context, OhosGeometry.durationShort);
    if (restrictedCockpit(context)) {
      _dragging = false;
      // Cancel pending full-swipe deletion before its animation completes.
      _controller.value = 0;
    }
    _controller.duration = motion;
    _controller.reverseDuration = motion;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _dragging = false;

  void _cancelDrag() {
    if (!mounted || !_dragging) return;
    _dragging = false;
    _settle(_dragStart.roundToDouble().clamp(0, 1), 0);
  }

  void _onDragStart(DragStartDetails details) {
    _dragging = true;
    _dragStart = _controller.value;
    _dragTotal = 0;
    _controller.stop();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    _dragTotal += details.delta.dx;
    final raw = _dragStart * _actionsWidth - _dragTotal;
    // 整行删除在动作区完全展开时封顶，普通侧滑可继续阻尼拖动。
    final distance = !widget.fullDelete && raw > _actionsWidth
        ? _actionsWidth + OhosMotion.damp(raw - _actionsWidth, 40)
        : raw.clamp(0.0, _actionsWidth);
    _controller.value = distance / _actionsWidth;
  }

  TickerFuture _settle(double target, double velocity) {
    if (_controller.duration == Duration.zero) {
      return _controller.animateTo(target, duration: Duration.zero);
    }
    return _controller.animateWith(
      OhosSpring.settle.simulate(
        _controller.value,
        target,
        velocity: (-velocity / _actionsWidth).clamp(-12, 12),
      ),
    );
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (!mounted || !_dragging) return;
    _dragging = false;
    final double velocity = details.primaryVelocity ?? 0;
    final double revealed = _revealed;
    if (widget.fullDelete &&
        revealed > _actionsWidth * widget.deleteThreshold &&
        widget.onFullDelete != null) {
      final VoidCallback? onDelete = widget.onFullDelete;
      _settle(1, velocity).whenComplete(() {
        if (!mounted || blockedCockpitCommand(context)) return;
        setState(() => _controller.value = 0);
        onDelete?.call();
      });
      return;
    }
    final bool open = velocity.abs() > 300
        ? velocity < 0
        : revealed > _actionsWidth / 2;
    _settle(open ? 1 : 0, velocity);
  }

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    final OhosVisualPolicy policy = theme.policy;
    final Color highlight = theme.highlightColor;
    final Color fg = theme.textPrimaryColor;
    final List<OhosSwipeAction> actions = widget.actions;
    final bool hasActions =
        actions.isNotEmpty && _actionsWidth > 0 && !restrictedCockpit(context);
    // 选中背板色；墨屏下为透明，调用处改走 1px 描边。
    final Color selectedFill = policy.tint(highlight, 0.1);
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: <Widget>[
          if (hasActions)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final OhosSwipeAction action in actions)
                      _actionCell(action, fg, theme),
                  ],
                ),
              ),
            ),
          AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              // The gesture area travels with the content, so tapping a
              // revealed action behind it keeps working after the swipe.
              return Transform.translate(
                offset: Offset(-_revealed.clamp(0.0, _actionsWidth + 40), 0),
                child: child,
              );
            },
            child: Listener(
              onPointerCancel: (_) => _cancelDrag(),
              child: GestureDetector(
                onHorizontalDragCancel: hasActions ? _cancelDrag : null,
                onHorizontalDragStart: hasActions ? _onDragStart : null,
                onHorizontalDragUpdate: hasActions
                    ? _onHorizontalDragUpdate
                    : null,
                onHorizontalDragEnd: hasActions ? _onHorizontalDragEnd : null,
                behavior: HitTestBehavior.opaque,
                child: DecoratedBox(
                  // 选中层须盖住不透明行底，尤其是墨屏的实线边界。
                  position: DecorationPosition.foreground,
                  // 选中背板：强调色 10%（item_selected_alpha）。
                  // 墨屏 tint 对 alpha ≤ 20% 直接返回透明，浅底托不住形体 ——
                  // 此时改画 1px 实色描边，选中态不会整块消失。
                  decoration: BoxDecoration(
                    color: widget.isSelected && selectedFill.a > 0
                        ? selectedFill
                        : null,
                    border: widget.isSelected && selectedFill.a == 0
                        ? Border.fromBorderSide(
                            ohosBorderSide(context, policy.line(highlight, 1)),
                          )
                        : null,
                    borderRadius: widget.borderRadius,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCell(
    OhosSwipeAction action,
    Color defaultFg,
    OhosThemeData theme,
  ) {
    final Color color = action.foregroundColor ?? defaultFg;
    return ColoredBox(
      color: theme.policy.quantize(action.backgroundColor),
      child: OhosPressFeedback(
        onTap: () {
          _settle(0, 0);
          action.onTap?.call();
        },
        child: SizedBox(
          width: action.width,
          height: double.infinity,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconTheme.merge(
                  data: IconThemeData(color: color, size: 20),
                  child: action.icon,
                ),
                if (action.label != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    action.label!,
                    style: theme.typography.labelSmall?.copyWith(
                      color: color,
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
