import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../theme/ohos_motion.dart';
import '../widgets/ohos_device_scope.dart';
import 'ohos_motion_scope.dart';

/// HarmonyOS Design「动效属性」时长示例与曲线。计时、加载状态不走装饰动效。
class OhosMotion {
  const OhosMotion._();

  static const color = Duration(milliseconds: 100);
  static const small = Duration(milliseconds: 150);
  static const local = Duration(milliseconds: 200);
  static const complex = Duration(milliseconds: 300);
  static const page = Duration(milliseconds: 350);
  static const standard = Cubic(.4, 0, .2, 1);
  static const responsive = Cubic(.2, 0, .1, 1);
  static const symmetric = Cubic(.33, 0, .67, 1);
  static const decelerate = Cubic(0, 0, .4, 1);
  static const gentle = Cubic(0, 0, .2, 1);
  static const immediate = Cubic(0, 0, 0, 1);

  /// 系统减少动态效果和主题策略共用同一入口。
  static Duration duration(BuildContext context, Duration base) =>
      ohosMotion(context, base);

  /// 弹层共享曲线与减动策略，允许按控件覆盖时间，计时器寿命独立。
  static AnimationStyle overlay(
    BuildContext context, {
    Duration enter = const Duration(milliseconds: 250),
    Duration exit = local,
    Curve curve = responsive,
  }) => AnimationStyle(
    duration: duration(context, enter),
    reverseDuration: duration(context, exit),
    curve: curve,
    reverseCurve: standard,
  );

  static bool enabledOf(BuildContext context) =>
      duration(context, local) > Duration.zero;

  /// UX 2.1.5.2.2。物理尺寸未知时取最严格一档，不从逻辑宽度推断。
  static Duration minimumPageDuration([double? diagonalInches]) {
    if (diagonalInches == null ||
        !diagonalInches.isFinite ||
        diagonalInches <= 0) {
      return complex;
    }
    if (diagonalInches < 8.5) return local;
    return diagonalInches <= 12 ? const Duration(milliseconds: 250) : complex;
  }

  /// 位移越大，增量越小。上限和手感属于 Flutter 实现的调校参数。
  static double damp(double delta, double limit) {
    assert(limit > 0);
    return delta / (1 + delta.abs() / limit);
  }
}

/// 质量为 1 的阻尼弹簧。默认参数取自动效属性的 interpolatingSpring 示例。
@immutable
class OhosSpring {
  const OhosSpring({this.stiffness = 128, this.damping = 12})
    : assert(stiffness > 0 && stiffness < double.infinity),
      assert(damping > 0 && damping < double.infinity);

  /// response 单位为秒，dampingFraction 为阻尼比。
  factory OhosSpring.motion({
    double response = .555,
    double dampingFraction = .53,
  }) {
    assert(response > 0 && dampingFraction > 0);
    final omega = 2 * math.pi / response;
    return OhosSpring(
      stiffness: omega * omega,
      damping: 2 * dampingFraction * omega,
    );
  }

  final double stiffness;
  final double damping;

  /// 快速收敛，避免整页越过屏幕边缘。参数为本库选值。
  static const settle = OhosSpring(stiffness: 625, damping: 50);

  SpringDescription get description =>
      SpringDescription(mass: 1, stiffness: stiffness, damping: damping);

  SpringSimulation simulate(double from, double to, {double velocity = 0}) =>
      SpringSimulation(description, from, to, velocity, snapToEnd: true);

  @override
  bool operator ==(Object other) =>
      other is OhosSpring &&
      other.stiffness == stiffness &&
      other.damping == damping;

  @override
  int get hashCode => Object.hash(stiffness, damping);
}

/// 使用自然收敛时间。目标改变时从当前帧继承位置和每秒速度，可用于拖拽后的回落。
class OhosSpringBuilder extends StatefulWidget {
  const OhosSpringBuilder({
    super.key,
    required this.value,
    required this.builder,
    this.initialValue,
    this.snap = false,
    this.spring = OhosSpring.settle,
    this.child,
  });

  final double value;
  final double? initialValue;

  /// 跟手操作期间直接写入目标，释放时再使用弹簧。
  final bool snap;
  final OhosSpring spring;
  final ValueWidgetBuilder<double> builder;
  final Widget? child;

  @override
  State<OhosSpringBuilder> createState() => _OhosSpringBuilderState();
}

class _OhosSpringBuilderState extends State<OhosSpringBuilder>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.initialValue ?? widget.value,
  );
  bool _enabled = false;
  double _timeScale = 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timeScale = OhosMotionScope.maybeOf(context)?.durationScale ?? 1;
    _enabled = OhosMotion.enabledOf(context);
    if (!_enabled || !_controller.isAnimating) _move();
  }

  @override
  void didUpdateWidget(OhosSpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snap != widget.snap ||
        oldWidget.value != widget.value ||
        oldWidget.spring != widget.spring) {
      _move();
    }
  }

  void _move() {
    if (!_enabled || widget.snap) {
      _controller.value = widget.value;
    } else if (_controller.value != widget.value || _controller.isAnimating) {
      _controller.animateWith(
        OhosSpring(
          stiffness: widget.spring.stiffness / (_timeScale * _timeScale),
          damping: widget.spring.damping / _timeScale,
        ).simulate(
          _controller.value,
          widget.value,
          velocity: _controller.velocity,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child),
    child: widget.child,
  );
}

/// 跟手拖动、边缘渐进阻尼，离手后由 BouncingScrollSimulation 继承手速并减速。
/// PageView 仍由外层 PageScrollPhysics 负责页吸附。
class OhosScrollPhysics extends BouncingScrollPhysics {
  const OhosScrollPhysics({super.parent});

  /// 默认只在鸿蒙手机启用，其他平台保留原来的滚动行为。
  static ScrollPhysics? maybeOf(BuildContext context) =>
      (OhosMotionScope.maybeOf(context)?.scrollPhysics ??
              (OhosDeviceScope.deviceOf(context) == OhosDeviceType.phone)) &&
          OhosMotion.enabledOf(context)
      ? const OhosScrollPhysics()
      : null;

  @override
  OhosScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      OhosScrollPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => OhosSpring.settle.description;

  @override
  double frictionFactor(double overscrollFraction) {
    final remaining = (1 - overscrollFraction).clamp(0.0, 1.0);
    return .52 * remaining * remaining;
  }
}
