import 'dart:math' as math;

import '../material_compat.dart';

import '../widgets/cockpit_layout.dart';
import 'ohos_motion.dart';

/// 有界的非线性形变。以受力方向为投影轴，近端与远端产生不同形变量。
/// 仅改变绘制，不重排文字或移动命中区域。Flutter 近似，默认不套用到普通控件。
class OhosElasticTransform extends StatelessWidget {
  const OhosElasticTransform({
    super.key,
    required this.displacement,
    required this.child,
  });

  final Offset displacement;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final enabled = OhosMotion.enabledOf(context);
    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final finite = constraints.biggest.isFinite && width > 0 && height > 0;
        final d = finite && enabled ? displacement : Offset.zero;
        final x = OhosMotion.damp(d.dx, 80) / 80;
        final y = OhosMotion.damp(d.dy, 80) / 80;
        final projection = Matrix4.identity()
          ..setEntry(0, 0, 1 + .08 * x.abs() - .04 * y.abs())
          ..setEntry(1, 1, 1 + .08 * y.abs() - .04 * x.abs());
        if (finite) {
          projection
            ..setEntry(3, 0, -.12 * x / width)
            ..setEntry(3, 1, -.12 * y / height);
        }
        return Transform(
          alignment: Alignment.center,
          transform: projection,
          transformHitTests: false,
          child: child,
        );
      },
    );
  }
}

/// 图片预览手势。围绕双指焦点缩放、旋转，离手时带速度回到初始状态。
/// 单指下拉渐进阻尼；只有达到距离或速度阈值时才调用 onDismiss。
/// 回调应由宿主决定是否返回（例如 Navigator.maybePop）。取消不提交。
class OhosGestureTransition extends StatefulWidget {
  const OhosGestureTransition({
    super.key,
    required this.child,
    this.onDismiss,
    this.elastic = false,
    this.maxScale = 4,
    this.dismissDistance = 120,
  }) : assert(maxScale >= 1),
       assert(dismissDistance > 0);

  final Widget child;
  final VoidCallback? onDismiss;
  final bool elastic;
  final double maxScale;
  final double dismissDistance;

  @override
  State<OhosGestureTransition> createState() => _GestureState();
}

class _GestureState extends State<OhosGestureTransition>
    with TickerProviderStateMixin {
  late final _x = AnimationController.unbounded(vsync: this);
  late final _y = AnimationController.unbounded(vsync: this);
  late final _angle = AnimationController.unbounded(vsync: this);
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  late final _axes = [_x, _y, _angle, _scale];
  late final _motion = Listenable.merge(_axes);
  Offset _origin = Offset.zero;
  Offset _base = Offset.zero;
  double _zoom = 1;
  double _rotation = 0;
  double _pull = 0;
  bool _multiple = false;
  bool _cancelled = false;
  bool _enabled = true;
  bool _restricted = false;
  final _pointers = <int>{};
  ScaleEndDetails? _pendingEnd;
  Duration? _lastTime;
  double _angularVelocity = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled = OhosMotion.enabledOf(context);
    _restricted = restrictedCockpit(context);
    if (_restricted || !_enabled) _reset();
  }

  @override
  void dispose() {
    for (final c in _axes) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset({Offset velocity = Offset.zero, double zoomVelocity = 0}) {
    void settle(AnimationController c, double target, double speed) {
      if (_enabled && !_restricted && (c.value != target || speed != 0)) {
        c.animateWith(
          OhosSpring.settle.simulate(c.value, target, velocity: speed),
        );
      } else {
        c.value = target;
      }
    }

    settle(_x, 0, velocity.dx);
    settle(_y, 0, velocity.dy);
    settle(_angle, 0, _cancelled ? 0 : _angularVelocity);
    settle(_scale, 1, zoomVelocity);
  }

  Offset _centered(Offset local) => local - context.size!.center(Offset.zero);

  void _start(ScaleStartDetails details) {
    for (final c in _axes) {
      c.stop();
    }
    _pendingEnd = null;
    _lastTime = details.sourceTimeStamp;
    _angularVelocity = 0;
    _origin = _centered(details.localFocalPoint);
    _base = Offset(_x.value, _y.value);
    _rotation = _angle.value;
    _zoom = _scale.value;
    _pull = 0;
  }

  void _update(ScaleUpdateDetails d) {
    if (_cancelled || _restricted) return;
    final point = _centered(d.localFocalPoint);
    _multiple |= d.pointerCount > 1;
    if (!_multiple && widget.onDismiss != null) {
      _pull = math.max(0, point.dy - _origin.dy);
      final distance = OhosMotion.damp(_pull, widget.dismissDistance * 2);
      _y.value = _base.dy + distance;
      _scale.value = _enabled
          ? _zoom * (1 - .15 * distance / widget.dismissDistance)
          : 1;
      return;
    }
    final scale = (_zoom * d.scale).clamp(.5, widget.maxScale);
    final angle = _enabled ? d.rotation : 0.0;
    final relative = (_origin - _base) * (scale / _zoom);
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    _x.value = point.dx - (relative.dx * cos - relative.dy * sin);
    _y.value = point.dy - (relative.dy * cos + relative.dx * sin);
    final time = d.sourceTimeStamp;
    final previous = _lastTime;
    if (time != null && previous != null && time > previous) {
      final dt =
          (time - previous).inMicroseconds / Duration.microsecondsPerSecond;
      _angularVelocity = ((_rotation + angle - _angle.value) / dt).clamp(-6, 6);
    }
    _lastTime = time;
    _angle.value = _rotation + angle;
    _scale.value = scale;
  }

  void _end(ScaleEndDetails d) {
    if (_cancelled || _restricted) return;
    // Flutter 会在指头增减时结束当前段并重建焦点，下一段继续使用当前变换。
    if (d.pointerCount > 0 && _pointers.isNotEmpty) {
      _pendingEnd = d;
      return;
    }
    _release(d);
  }

  void _release(ScaleEndDetails d) {
    _pendingEnd = null;
    final velocity = d.velocity.pixelsPerSecond;
    final pullMode = !_multiple && widget.onDismiss != null;
    final close =
        pullMode &&
        (_pull >= widget.dismissDistance ||
            (_pull > 24 && velocity.dy > 900)) &&
        velocity.dy > -300;
    final damping = pullMode
        ? math.pow(1 + _pull / (widget.dismissDistance * 2), -2).toDouble()
        : 1.0;
    _reset(
      velocity: Offset(
        pullMode ? 0 : velocity.dx.clamp(-2500, 2500),
        velocity.dy.clamp(-2500, 2500) * damping,
      ),
      zoomVelocity: _multiple ? d.scaleVelocity.clamp(-5, 5) : 0,
    );
    if (close) widget.onDismiss!();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      if (_pointers.isEmpty) {
        _multiple = false;
        _cancelled = false;
      }
      _pointers.add(event.pointer);
      _multiple |= _pointers.length > 1;
    },
    onPointerUp: (event) {
      _pointers.remove(event.pointer);
      // 双指中第一指离开后，另一指若没有再移动，识别器不会再次派发 end。
      if (_pointers.isEmpty &&
          _pendingEnd != null &&
          !_cancelled &&
          !_restricted) {
        _release(_pendingEnd!);
      }
    },
    onPointerCancel: (event) {
      _pointers.remove(event.pointer);
      _pendingEnd = null;
      _cancelled = true;
      _reset();
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: _restricted ? null : _start,
      onScaleUpdate: _restricted ? null : _update,
      onScaleEnd: _restricted ? null : _end,
      child: AnimatedBuilder(
        animation: _motion,
        child: widget.child,
        builder: (context, child) {
          final delta = Offset(_x.value, _y.value);
          return Transform.translate(
            offset: delta,
            child: Transform.rotate(
              angle: _angle.value,
              child: Transform.scale(
                scale: _scale.value,
                child: widget.elastic
                    ? OhosElasticTransform(displacement: delta, child: child!)
                    : child,
              ),
            ),
          );
        },
      ),
    ),
  );
}
