import 'package:flutter/widgets.dart';

import '../theme/ohos_geometry.dart';
import '../theme/ohos_motion.dart';
import '../theme/ohos_theme.dart';

/// 按压光共用的指针跟踪。只监听，不加入手势竞争。松开后保留最后一个
/// 落点，直到退场完成。第二根手指不能移动或取消首指的光。
class PressLight extends StatefulWidget {
  const PressLight({
    super.key,
    required this.enabled,
    required this.builder,
    required this.child,
  });

  final bool enabled;
  final Widget child;
  final Widget Function(Offset point, double progress, Widget child) builder;

  @override
  State<PressLight> createState() => _PressLightState();
}

class _PressLightState extends State<PressLight>
    with SingleTickerProviderStateMixin {
  late final _strength = AnimationController(vsync: this);
  int? _pointer;
  Offset _point = Offset.zero;
  bool _enabled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configure();
  }

  @override
  void didUpdateWidget(PressLight oldWidget) {
    super.didUpdateWidget(oldWidget);
    _configure();
  }

  void _configure() {
    _enabled = widget.enabled && OhosTheme.of(context).policy.allowsGlow;
    _strength.duration = ohosMotion(context, OhosGeometry.durationPress);
    _strength.reverseDuration = ohosMotion(context, OhosGeometry.durationShort);
    if (!_enabled) {
      _pointer = null;
      _strength.reset();
    } else if (_strength.isAnimating && _strength.duration == Duration.zero) {
      _strength.value = _pointer == null ? 0 : 1;
    }
  }

  void _down(PointerDownEvent event) {
    if (_pointer != null || !_enabled) return;
    _pointer = event.pointer;
    setState(() => _point = event.localPosition);
    _strength.forward();
  }

  void _move(PointerMoveEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    if (!(Offset.zero & context.size!).contains(event.localPosition)) {
      _end(event);
      return;
    }
    setState(() => _point = event.localPosition);
  }

  void _end(PointerEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    _pointer = null;
    // 同一帧完成的快点也要有反馈，取消手势则从当前强度直接回落。
    if (event is PointerUpEvent && _strength.value < .5) {
      _strength.value = .5;
    }
    _strength.reverse();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _enabled ? _down : null,
    onPointerMove: _enabled ? _move : null,
    onPointerUp: _enabled ? _end : null,
    onPointerCancel: _enabled ? _end : null,
    child: AnimatedBuilder(
      animation: _strength,
      builder: (context, child) => widget.builder(
        _point,
        Curves.easeOut.transform(_strength.value),
        child!,
      ),
      child: widget.child,
    ),
  );

  @override
  void dispose() {
    _strength.dispose();
    super.dispose();
  }
}
