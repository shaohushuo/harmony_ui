import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/ohos_theme.dart';
import '../widgets/ohos_device_scope.dart';
import 'ohos_motion.dart';

/// 按交互目的选择。宽窗的底部、侧边、父子入口分别用 create、
/// createFromSide、createInHierarchy。共享搜索框需配对 OhosSharedElement。
enum OhosPageTransition {
  hierarchy,
  create,
  createFromSide,
  createInHierarchy,
  search,
  edit,
  shared,
  fade,
}

/// UX 2.1.5.1。手机与折叠屏层级页从尾侧进入，PC 与大屏淡入。
/// 未识别的平台显式选用该路由时使用淡入。局部主题从发起页传到新路由。
///
/// ```dart
/// Navigator.of(context).push(OhosPageRoute<void>(
///   context: context,
///   builder: (_) => const Center(child: Text('详情')),
/// ));
/// ```
class OhosPageRoute<T> extends PageRoute<T> {
  OhosPageRoute({
    required BuildContext context,
    required this.builder,
    this.transition = OhosPageTransition.hierarchy,
    this.transitionsBuilder,
    this.edgeBack = true,
    Duration duration = OhosMotion.page,
    double? diagonalInches,
    super.settings,
    super.fullscreenDialog,
    super.requestFocus,
    this.maintainState = true,
  }) : _themes = InheritedTheme.capture(
         from: context,
         to: Navigator.of(context).context,
       ),
       _horizontal =
           transition == OhosPageTransition.createInHierarchy ||
           (transition == OhosPageTransition.hierarchy &&
               OhosDeviceScope.deviceOf(context) == OhosDeviceType.phone),
       _direction = Directionality.of(context),
       transitionDuration = _duration(context, duration, diagonalInches);

  final WidgetBuilder builder;

  /// 仅水平层级页。可由含横向画布或手势导航的宿主关闭。
  final bool edgeBack;
  bool _dragging = false;
  void _finishDrag(bool pop) {
    if (!_dragging) return;
    _dragging = false;
    final nav = navigator;
    if (nav == null) return;
    if (isCurrent && pop && popDisposition == RoutePopDisposition.pop) {
      nav.pop();
    } else {
      controller?.forward();
    }
    if (controller?.isAnimating != true) {
      nav.didStopUserGesture();
      return;
    }
    void done(AnimationStatus status) {
      if (status.isAnimating) return;
      controller?.removeStatusListener(done);
      if (nav.mounted) nav.didStopUserGesture();
    }

    controller!.addStatusListener(done);
  }

  Widget _edge(BuildContext context, Widget page) {
    if (!edgeBack ||
        !_horizontal ||
        fullscreenDialog ||
        transitionsBuilder != null ||
        transitionDuration == Duration.zero) {
      return page;
    }
    final sign = _direction == TextDirection.rtl ? -1.0 : 1.0;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return RawGestureDetector(
          gestures: {
            _EdgeDrag: GestureRecognizerFactoryWithHandlers<_EdgeDrag>(
              _EdgeDrag.new,
              (drag) {
                drag
                  ..accept = ((x) =>
                      width > 0 &&
                      popGestureEnabled &&
                      (sign < 0 ? width - x : x) <= 24 &&
                      OhosMotion.enabledOf(context))
                  ..onStart = (_) {
                    if (!popGestureEnabled) return;
                    _dragging = true;
                    navigator!.didStartUserGesture();
                  }
                  ..onUpdate = (d) {
                    if (_dragging && isCurrent) {
                      controller!.value =
                          (controller!.value - sign * d.delta.dx / width).clamp(
                            .001,
                            1.0,
                          );
                    }
                  }
                  ..onCancel = (() => _finishDrag(false))
                  ..onEnd = (d) {
                    final velocity = sign * d.velocity.pixelsPerSecond.dx;
                    _finishDrag(
                      velocity.abs() > 700
                          ? velocity > 0
                          : animation!.value < .55,
                    );
                  };
              },
            ),
          },
          child: page,
        );
      },
    );
  }

  final OhosPageTransition transition;

  /// 完全接管常规动效。减少动态效果时仍直接展示目标。
  final RouteTransitionsBuilder? transitionsBuilder;
  final CapturedThemes _themes;
  final bool _horizontal;
  final TextDirection _direction;
  @override
  final Duration transitionDuration;
  @override
  final bool maintainState;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;

  static Duration _duration(
    BuildContext context,
    Duration duration,
    double? inches,
  ) {
    final min = OhosMotion.minimumPageDuration(inches);
    final scaled = OhosMotion.duration(
      context,
      duration < min ? min : duration,
    );
    return scaled > Duration.zero && scaled < min ? min : scaled;
  }

  // 将临界阻尼响应归一到路由时间轴。反向沿同一路径返回，快速 pop 不跳帧。
  static final _response = OhosSpring.settle.simulate(0, 1);
  static double _progress(double t) => _response.x(t * .35) / _response.x(.35);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _themes.wrap(
    Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: _edge(context, Builder(builder: builder)),
    ),
  );

  // 只在前景页水平进入时移动背景，搜索、编辑和新建时保持背景静止。
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is OhosPageRoute &&
      nextRoute._horizontal &&
      nextRoute.transitionsBuilder == null;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (transitionDuration == Duration.zero || !OhosMotion.enabledOf(context)) {
      return child;
    }
    if (transitionsBuilder != null) {
      return transitionsBuilder!(context, animation, secondaryAnimation, child);
    }
    final vertical = transition == OhosPageTransition.create;
    final staged =
        transition == OhosPageTransition.shared ||
        transition == OhosPageTransition.search ||
        transition == OhosPageTransition.edit;
    final background = OhosTheme.of(context).backgroundColor;
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        final interactive = navigator?.userGestureInProgress ?? false;
        final remaining =
            1 - (interactive ? animation.value : _progress(animation.value));
        final behind = interactive
            ? secondaryAnimation.value
            : _progress(secondaryAnimation.value);
        final offset = Offset(
          (_horizontal ? remaining : 0) - .25 * behind,
          vertical ? remaining : 0,
        );
        final progress = OhosMotion.symmetric.transform(animation.value);
        // 通过中间底色错开两个标题栏，Hero 在上层持续运动。
        Widget content = child!;
        if (staged) {
          content = ColoredBox(
            color: background,
            child: Opacity(
              opacity: const Interval(.45, 1).transform(progress),
              child: child,
            ),
          );
        }
        return FractionalTranslation(
          translation: _direction == TextDirection.rtl
              ? Offset(-offset.dx, offset.dy)
              : offset,
          child: Opacity(
            opacity: _horizontal || vertical
                ? 1
                : staged
                ? const Interval(0, .45).transform(progress)
                : progress,
            child: content,
          ),
        );
      },
    );
  }
}

class _EdgeDrag extends HorizontalDragGestureRecognizer {
  late bool Function(double) accept;
  @override
  bool isPointerAllowed(PointerEvent event) =>
      accept(event.localPosition.dx) && super.isPointerAllowed(event);
}
