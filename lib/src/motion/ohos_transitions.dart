import 'dart:math' as math;

import '../material_compat.dart';

import '../theme/ohos_theme.dart';
import 'ohos_motion.dart';

/// 同层级内容切换。不同内容需有不同 key。fadeThrough 将出场与进场错开，
/// sharedMotion 将相同方向的位移、缩放、旋转传给新内容。
enum OhosTransitionType { crossFade, fadeThrough, sharedMotion }

/// 交叉淡变、错时淡变或共享动势。退出项不接收指针、焦点或语义事件。
class OhosTransitionSwitcher extends StatelessWidget {
  const OhosTransitionSwitcher({
    super.key,
    required this.child,
    this.type = OhosTransitionType.crossFade,
    this.duration = OhosMotion.complex,
    this.offset = const Offset(0, .12),
    this.scale = .9,
    this.turns = 0,
  }) : assert(scale > 0);

  final Widget child;
  final OhosTransitionType type;
  final Duration duration;
  final Offset offset;
  final double scale;
  final double turns;

  @override
  Widget build(BuildContext context) {
    final time = OhosMotion.duration(context, duration);
    return AnimatedSwitcher(
      duration: time,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.center,
        children: [
          for (final item in previous)
            ExcludeFocus(
              child: ExcludeSemantics(child: IgnorePointer(child: item)),
            ),
          if (current != null) current,
        ],
      ),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final outgoing = animation.status == AnimationStatus.reverse;
          final t = time == Duration.zero
              ? (outgoing ? 0.0 : 1.0)
              : animation.value;
          final alpha = type == OhosTransitionType.fadeThrough
              ? (outgoing ? const Interval(.6, 1) : const Interval(.4, 1))
                    .transform(t)
              : t;
          if (type == OhosTransitionType.sharedMotion) {
            final distance =
                (1 - OhosMotion.standard.transform(t)) * (outgoing ? -1 : 1);
            child = FractionalTranslation(
              translation: offset * distance,
              child: Transform.rotate(
                angle: 2 * math.pi * turns * distance,
                child: Transform.scale(
                  scale: math.pow(scale, distance).toDouble(),
                  child: child,
                ),
              ),
            );
          }
          return Opacity(opacity: alpha, child: child);
        },
      ),
      child: child,
    );
  }
}

/// 共用页面动画，返回时按相反顺序退出。也可传入同一局部控制器以分组编排。
class OhosStaggeredTransition extends StatelessWidget {
  const OhosStaggeredTransition({
    super.key,
    required this.index,
    required this.count,
    required this.child,
    this.animation,
    this.offset = const Offset(0, 16),
  }) : assert(index >= 0 && index < count);

  final int index;
  final int count;
  final Widget child;
  final Animation<double>? animation;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final parent =
        animation ??
        ModalRoute.of(context)?.animation ??
        kAlwaysCompleteAnimation;
    final start = count == 1 ? 0.0 : .4 * index / (count - 1);
    final interval = Interval(
      start,
      count == 1 ? 1 : start + .6,
      curve: OhosMotion.responsive,
    );
    final enabled = OhosMotion.enabledOf(context);
    return AnimatedBuilder(
      animation: parent,
      child: child,
      builder: (_, child) {
        final t = enabled ? interval.transform(parent.value) : 1.0;
        return IgnorePointer(
          ignoring: t == 0,
          child: Opacity(
            opacity: t,
            child: Transform.translate(offset: offset * (1 - t), child: child),
          ),
        );
      },
    );
  }
}

/// 搜索框、图片等持续元素。在来源与目标页各提供一个同 tag 的实例。
class OhosSharedElement extends StatelessWidget {
  const OhosSharedElement({
    super.key,
    required this.tag,
    required this.child,
    this.flightShuttleBuilder,
  });

  final Object tag;
  final Widget child;
  final HeroFlightShuttleBuilder? flightShuttleBuilder;

  @override
  Widget build(BuildContext context) => HeroMode(
    enabled: OhosMotion.enabledOf(context),
    child: Hero(
      tag: tag,
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      flightShuttleBuilder: flightShuttleBuilder,
      child: child,
    ),
  );
}

/// 有明确边界的卡片到详情。容器在飞行中插值尺寸、圆角、底色，内部内容交叉淡变。
/// 两端 child 不要复用 GlobalKey。有表单等有状态子树时，使用无交互的 flightBuilder。
class OhosSharedContainer extends StatelessWidget {
  const OhosSharedContainer({
    super.key,
    required this.tag,
    required this.child,
    this.radius = 16,
    this.color,
    this.flightBuilder,
  }) : assert(radius >= 0);

  final Object tag;
  final Widget child;
  final double radius;
  final Color? color;

  /// 可选的持续内容。进度为路由展开比例（进入 0→1，返回 1→0）。
  /// 默认对两端内容交叉淡变。两端配对使用时优先选择详情页的构建器。
  final Widget Function(BuildContext context, double progress)? flightBuilder;

  @override
  Widget build(BuildContext context) {
    // Hero 在首个飞行帧前已测量两端。复用它传给补间器的矩形，避免在 build 期间读取 size。
    Size? start;
    Size? end;
    return HeroMode(
      enabled: OhosMotion.enabledOf(context),
      child: Hero(
        tag: tag,
        createRectTween: (a, b) {
          start = a?.size;
          end = b?.size;
          return RectTween(begin: a, end: b);
        },
        flightShuttleBuilder: (_, animation, direction, from, to) =>
            _flight(animation, direction, from, to, start, end),
        child: _Surface(
          radius: radius,
          color: color ?? OhosTheme.of(context).cardColor,
          flightBuilder: flightBuilder,
          child: child,
        ),
      ),
    );
  }

  static Widget _flight(
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext from,
    BuildContext to,
    Size? start,
    Size? end,
  ) {
    final a = (from.widget as Hero).child;
    final b = (to.widget as Hero).child;
    if (a is! _Surface || b is! _Surface || start == null || end == null) {
      return b;
    }
    Widget face(_Surface face, Size size) => FittedBox(
      fit: BoxFit.cover,
      child: SizedBox.fromSize(size: size, child: face.child),
    );
    final builder = direction == HeroFlightDirection.push
        ? b.flightBuilder ?? a.flightBuilder
        : a.flightBuilder ?? b.flightBuilder;
    final outgoing = face(a, start);
    final incoming = face(b, end);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = direction == HeroFlightDirection.push
            ? animation.value
            : 1 - animation.value;
        return _Surface(
          radius: a.radius + (b.radius - a.radius) * t,
          color: Color.lerp(a.color, b.color, t)!,
          child:
              builder?.call(context, animation.value) ??
              Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(opacity: 1 - t, child: outgoing),
                  Opacity(opacity: t, child: incoming),
                ],
              ),
        );
      },
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    required this.color,
    required this.radius,
    this.flightBuilder,
  });
  final Widget child;
  final Color color;
  final double radius;
  final Widget Function(BuildContext, double)? flightBuilder;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    clipBehavior: Clip.antiAlias,
    animationDuration: Duration.zero,
    child: child,
  );
}

/// 以切换状态为驱动，装饰运动不改变图标外部点击范围。
enum OhosSymbolEffect { bounce, scale, rotate }

/// 图标状态切换，支持弹跳、缩放或旋转。
class OhosSymbolTransition extends StatelessWidget {
  const OhosSymbolTransition({
    super.key,
    required this.active,
    this.effect = OhosSymbolEffect.bounce,
    required this.child,
  });
  final OhosSymbolEffect effect;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: active ? 1 : 0),
    duration: OhosMotion.duration(context, OhosMotion.complex),
    builder: (_, t, child) {
      if (effect == OhosSymbolEffect.rotate) {
        return Transform.rotate(angle: math.pi * 2 * t, child: child);
      }
      if (effect == OhosSymbolEffect.scale) {
        return Transform.scale(
          scale: 1 + .25 * math.sin(math.pi * t),
          child: child,
        );
      }
      final bounce = active ? math.sin(2 * math.pi * t) * (1 - t) : 0.0;
      return Transform.translate(
        offset: Offset(0, 4 * bounce),
        child: Transform.scale(scale: 1 - .12 * bounce, child: child),
      );
    },
    // 共享同一个图标时只弹跳，避免同时挂载两份含 GlobalKey 的内容。
    child: child is Icon && child.key is! GlobalKey
        ? OhosTransitionSwitcher(
            duration: OhosMotion.small,
            child: KeyedSubtree(
              key: ValueKey((child as Icon).icon),
              child: child,
            ),
          )
        : child,
  );
}

/// UX 2.1.5.1.2。两端用相同 tag 包住搜索框，配合 OhosPageTransition.search。
/// 仅从图标进入时省略 tag，不创建共享元素。飞行期间使用无焦点的外观副本。
class OhosSearchTransition extends StatelessWidget {
  const OhosSearchTransition({
    super.key,
    this.tag,
    required this.child,
    this.placeholder,
  });

  final Object? tag;
  final Widget child;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    if (tag == null) return child;
    final theme = OhosTheme.of(context);
    return OhosSharedElement(
      tag: tag!,
      flightShuttleBuilder: (_, _, _, _, _) => IgnorePointer(
        child: Material(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child:
              placeholder ??
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Icon(Icons.search, color: theme.textSecondaryColor),
                ),
              ),
        ),
      ),
      child: child,
    );
  }
}
