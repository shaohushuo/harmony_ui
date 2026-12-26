import 'package:flutter/widgets.dart';

import '../motion/ohos_motion.dart';
import '../theme/ohos_theme.dart';
import 'ohos_device_scope.dart';
import 'fold_source.dart';
import 'ohos_fold_layout.dart';
import 'ohos_responsive.dart';

/// Visible panes in reading order.
enum OhosPaneLayout { single, listDetail, navigationListDetail }

/// Builds a full-width toolbar or navigation shell around the visible panes.
typedef OhosPaneFrameBuilder =
    Widget Function(BuildContext context, OhosPaneLayout layout, Widget panes);

/// A list and its detail, optionally preceded by PC navigation. Place in a
/// bounded content area, inside any host chrome, safe area or fold partition.
/// All three children stay mounted. Hidden panes cannot take focus or tick.
///
/// Keep the selected ID outside the panes. Set [showDetail] on open, clear
/// it on back. Resizing never pushes routes or duplicates editors. Use
/// [frameBuilder] to supply alternate navigation and handle back in one pane.
class OhosAdaptivePanes extends StatelessWidget {
  const OhosAdaptivePanes({
    super.key,
    this.navigation,
    required this.list,
    required this.detail,
    required this.showDetail,
    this.navigationWidth = 240,
    this.listWidth = 280,
    this.minDetailWidth = 360,
    this.frameBuilder,
  }) : assert(navigationWidth > 0 && navigationWidth < double.infinity),
       assert(listWidth > 0 && listWidth < double.infinity),
       assert(minDetailWidth > 0 && minDetailWidth < double.infinity);

  /// Leading pane on PCs with room for all three columns.
  final Widget? navigation;

  /// Primary list, kept alive while the user reads a single-pane detail.
  final Widget list;

  /// Selected content, or an empty state when nothing is selected.
  final Widget detail;

  /// Which pane to keep visible when there is only room for one.
  final bool showDetail;

  /// Preferred widths including internal padding. The project defaults are
  /// examples for a document list. Increase them for wider content.
  final double navigationWidth;

  /// List width in a split layout. A standalone list fills its parent.
  final double listWidth;

  /// Collapse to one pane before the detail shrinks past this threshold.
  final double minDetailWidth;

  /// Optional full-width frame around the panes, e.g. a column with a
  /// toolbar and Expanded(child: panes). Keep a stable slot for the child.
  final OhosPaneFrameBuilder? frameBuilder;

  @override
  Widget build(BuildContext context) {
    final device = OhosDeviceScope.deviceOf(context);
    final pc = device == OhosDeviceType.pc;
    final motion = OhosMotion.duration(context, OhosMotion.page);
    final line = OhosTheme.of(context).dividerColor;
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final bounds =
            constraints.hasBoundedWidth && constraints.hasBoundedHeight
            ? constraints.biggest
            : constraints.constrain(MediaQuery.sizeOf(context));
        final width = bounds.width;
        final grid = OhosWindowMetrics(bounds).grid;
        const divider = 1.0;
        final pairWidth = listWidth + divider + minDetailWidth;
        final media = foldViewport(context, bounds);
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final regions = media.size == bounds
            ? paneRegions(context, media)
            : <Rect>[];
        final folded =
            regions.length > 1 ||
            (regions.isNotEmpty && regions.single.size != bounds);
        final horizontal = folded && regions.first.width == width;
        final pages = !horizontal && rtl ? regions.reversed.toList() : regions;
        final lower = folded
            ? foldRegion(context, media)
            : Offset.zero & bounds;
        final pair =
            pages.length > 1 &&
            (horizontal
                ? lower == pages.last &&
                      pages.first.height >= 180 &&
                      lower.height >= 180
                : pages.first.width >= listWidth &&
                      pages.last.width >= minDetailWidth);
        final split = folded ? pair : !grid.isCompact && width >= pairWidth;
        // UX 3.2.2.4 reserves at least 60% for the non-sidebar content.
        final sidebar =
            pc &&
            navigation != null &&
            grid.isLarge &&
            split &&
            (folded
                ? !horizontal &&
                      pages.length == 3 &&
                      pages.first.width >= navigationWidth &&
                      pages.first.width <= width * .4 &&
                      pages[1].width >= listWidth
                : width >= navigationWidth + divider + pairWidth &&
                      navigationWidth + divider <= width * .4);
        final layout = sidebar
            ? OhosPaneLayout.navigationListDetail
            : split
            ? OhosPaneLayout.listDetail
            : OhosPaneLayout.single;
        final listStart = sidebar ? navigationWidth + divider : 0.0;
        final detailStart = split ? listStart + listWidth + divider : 0.0;

        // Stable slots preserve editors, scroll positions and element identity
        // when the same window switches from flat to book or tabletop.
        Widget pane(
          Widget child,
          bool visible,
          double start,
          double extent,
          Rect region, {
          int side = 0,
        }) {
          final local = folded && (visible || (!split && side != 0));
          return PositionedDirectional(
            start: local ? (rtl ? width - region.right : region.left) : start,
            top: local ? region.top : 0,
            bottom: local ? bounds.height - region.bottom : 0,
            width: local ? region.width : extent,
            child: _PaneReflow(
              layout: (
                layout,
                folded,
                horizontal,
                bounds.width >= bounds.height,
              ),
              duration: motion,
              child: _PaneVisibility(
                visible: visible,
                single: !split && side != 0,
                duration: motion,
                direction: device == OhosDeviceType.phone
                    ? (rtl ? -side : side)
                    : 0,
                child: ExcludeFocus(
                  excluding: !visible,
                  child: TickerMode(
                    enabled: visible,
                    child: MediaQuery(
                      data: local
                          ? media
                                .removeDisplayFeatures(region)
                                .copyWith(size: region.size)
                          : media,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        Widget separator(double start) => PositionedDirectional(
          start: start,
          width: divider,
          top: 0,
          bottom: 0,
          child: ColoredBox(color: line),
        );

        final panes = Stack(
          children: [
            pane(
              navigation ?? const SizedBox.shrink(),
              sidebar,
              0,
              navigationWidth,
              folded && sidebar ? pages.first : lower,
            ),
            pane(
              list,
              split || !showDetail,
              listStart,
              split ? listWidth : width,
              pair && !horizontal ? pages[sidebar ? 1 : 0] : lower,
              side: -1,
            ),
            pane(
              detail,
              split || showDetail,
              detailStart,
              width - detailStart,
              pair ? (horizontal ? pages.first : pages.last) : lower,
              side: 1,
            ),
            if (sidebar && !folded) separator(navigationWidth),
            if (split && !folded) separator(detailStart - divider),
          ],
        );
        return SizedBox.fromSize(
          size: bounds,
          child: frameBuilder?.call(context, layout, panes) ?? panes,
        );
      },
    );
    // Custom frames may put a toolbar across both pages. Keep the entire
    // frame on a usable page so arbitrary controls never straddle the fold.
    return frameBuilder == null
        ? FoldSource(child: content)
        : OhosFoldLayout(child: content);
  }
}

/// 单栏内切换才播放转场。尺寸变化直接重排，同一编辑器始终只挂载一次。
class _PaneVisibility extends StatefulWidget {
  const _PaneVisibility({
    required this.visible,
    required this.single,
    required this.duration,
    required this.direction,
    required this.child,
  });
  final bool visible;
  final bool single;
  final Duration duration;
  final int direction;
  final Widget child;

  @override
  State<_PaneVisibility> createState() => _PaneVisibilityState();
}

class _PaneVisibilityState extends State<_PaneVisibility>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );

  @override
  void didUpdateWidget(_PaneVisibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.single ||
        !oldWidget.single ||
        widget.duration == Duration.zero ||
        oldWidget.direction != widget.direction) {
      _controller.value = widget.visible ? 1 : 0;
    } else if (oldWidget.visible != widget.visible) {
      _controller.duration = widget.duration;
      if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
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
    child: ExcludeSemantics(
      excluding: !widget.visible,
      child: IgnorePointer(ignoring: !widget.visible, child: widget.child),
    ),
    builder: (_, child) {
      final t = OhosMotion.symmetric.transform(_controller.value);
      return Offstage(
        offstage: !widget.visible && _controller.isDismissed,
        child: ClipRect(
          child: FractionalTranslation(
            translation: Offset(widget.direction * (1 - t), 0),
            child: Opacity(
              opacity: widget.direction == 0
                  ? const Interval(.5, 1).transform(t)
                  : 1,
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

/// 改变栏数、折叠方向或横竖屏时，立即应用安全区域，在新边界内展开。
/// 不插值铰链两侧的坐标，避免把内容绘制到折痕上。
class _PaneReflow extends StatefulWidget {
  const _PaneReflow({
    required this.layout,
    required this.duration,
    required this.child,
  });
  final (OhosPaneLayout, bool, bool, bool) layout;
  final Duration duration;
  final Widget child;
  @override
  State<_PaneReflow> createState() => _PaneReflowState();
}

class _PaneReflowState extends State<_PaneReflow>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(vsync: this, value: 1);
  @override
  void didUpdateWidget(_PaneReflow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration == Duration.zero) {
      controller.value = 1;
    } else if (widget.layout != oldWidget.layout) {
      controller.duration = widget.duration;
      controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: widget.child,
    builder: (_, child) {
      final t = OhosMotion.responsive.transform(controller.value);
      return ClipRect(
        clipper: _PaneReveal(t),
        child: Opacity(opacity: .5 + .5 * t, child: child),
      );
    },
  );
}

class _PaneReveal extends CustomClipper<Rect> {
  const _PaneReveal(this.t);
  final double t;
  @override
  Rect getClip(Size size) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.width * (.96 + .04 * t),
    height: size.height * (.96 + .04 * t),
  );
  @override
  bool shouldReclip(_PaneReveal oldClipper) => oldClipper.t != t;
}
