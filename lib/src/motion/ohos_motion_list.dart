import 'package:flutter/widgets.dart';
import 'ohos_motion.dart';

/// 等高短列表。以业务标识匹配移位、插入与退出，退出项不再响应操作。
/// items 需要唯一且稳定的标识。大数据集仍应使用虚拟化列表。
class OhosMotionList<T> extends StatefulWidget {
  const OhosMotionList({
    super.key,
    required this.items,
    required this.idOf,
    required this.itemBuilder,
    required this.itemExtent,
  }) : assert(itemExtent > 0 && itemExtent < double.infinity);
  final List<T> items;
  final Object Function(T item) idOf;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final double itemExtent;

  @override
  State<OhosMotionList<T>> createState() => _MotionListState<T>();
}

class _MotionListState<T> extends State<OhosMotionList<T>> {
  final _rows = <Object, ({T data, int index, bool leaving})>{};
  Set<Object> _new = {};

  void _sync() {
    final ids = widget.items.map(widget.idOf).toList();
    assert(ids.toSet().length == ids.length, 'Duplicate motion list id');
    _new = ids.toSet().difference(_rows.keys.toSet());
    _rows.updateAll(
      (_, row) => (data: row.data, index: row.index, leaving: true),
    );
    for (final (i, id) in ids.indexed) {
      _rows[id] = (data: widget.items[i], index: i, leaving: false);
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
    _new.clear();
  }

  @override
  void didUpdateWidget(OhosMotionList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    final duration = OhosMotion.duration(context, OhosMotion.complex);
    if (duration == Duration.zero) _rows.removeWhere((_, row) => row.leaving);
    return ClipRect(
      child: AnimatedContainer(
        duration: duration,
        curve: OhosMotion.responsive,
        height: widget.itemExtent * widget.items.length,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final id in _rows.keys)
              AnimatedPositioned(
                key: ValueKey(id),
                top: _rows[id]!.index * widget.itemExtent,
                height: widget.itemExtent,
                left: 0,
                right: 0,
                duration: duration,
                curve: OhosMotion.responsive,
                child: _item(context, id, duration),
              ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, Object id, Duration duration) {
    final row = _rows[id]!;
    return ExcludeFocus(
      excluding: row.leaving,
      child: ExcludeSemantics(
        excluding: row.leaving,
        child: IgnorePointer(
          ignoring: row.leaving,
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              begin: _new.contains(id) && duration != Duration.zero ? 0 : 1,
              end: row.leaving ? 0 : 1,
            ),
            duration: duration,
            curve: OhosMotion.responsive,
            onEnd: () {
              if (_rows[id]?.leaving == true) setState(() => _rows.remove(id));
            },
            builder: (_, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: .94 + .06 * t, child: child),
            ),
            child: widget.itemBuilder(context, row.data),
          ),
        ),
      ),
    );
  }
}

/// 保持各分区编辑状态。退出时立即移交输入和语义，退场完成后停止布局绘制及动画。
class OhosMotionSection extends StatelessWidget {
  const OhosMotionSection({
    super.key,
    required this.active,
    required this.child,
  });
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = OhosMotion.duration(context, OhosMotion.local);
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 0, end: active ? 1 : 0),
      curve: OhosMotion.responsive,
      builder: (_, value, child) {
        final t = duration == Duration.zero ? (active ? 1.0 : 0.0) : value;
        return Offstage(
          offstage: !active && t == 0,
          child: Opacity(opacity: t, child: child),
        );
      },
      child: IgnorePointer(
        ignoring: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: ExcludeFocus(
            excluding: !active,
            child: TickerMode(
              enabled: active,
              child: HeroMode(enabled: active, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
