import 'dart:math' as math;

import '../material_compat.dart';

import '../motion/ohos_motion.dart';
import 'cockpit_layout.dart';
import '../theme/ohos_motion.dart';
import '../theme/ohos_stroke.dart';
import '../theme/ohos_theme.dart';
import 'fold_source.dart';

import 'ohos_button.dart';
import 'ohos_device_scope.dart';
import 'ohos_divider.dart';
import 'ohos_light_material.dart';
import 'ohos_press_feedback.dart';
import 'ohos_sheet_type.dart';
import 'overlay_anchor.dart';

/// Shows a HarmonyOS half-sheet panel (半模态面板 in the guideline).
///
/// 官方 `bindSheet` 有 **5 种形态**（`SheetType`）。本库按形态分别渲染，
/// 不是「同一块面板换对齐方式」—— 形态决定的不只是位置，还有：
///
/// | 形态 | 圆角 | 蒙层 | 标题/关闭 | 控制条 | 挡位 | 宽高 |
/// | --- | --- | --- | --- | --- | --- | --- |
/// | BOTTOM | 仅上面两角 | 有 | 有 | 有 | 有 | 内容高 |
/// | CENTER | 四角 | 有 | 有 | 有 | 有 | 默认 480 宽 / 夹取高 |
/// | POPUP | 四角 | 有 | 有 | 有 | 有 | 同上 |
/// | SIDE | 四角 | 有 | 有 | **无** | **无** | 半宽或 400 / 全屏高 |
/// | CONTENT_COVER | **无** | **无** | **无** | **无** | **无** | 全屏 |
///
/// Phones default to bottom. PC defaults to center, or popup with [anchor].
/// Explicit types take priority. Unknown devices retain the width rules.
///
/// ```dart
/// await showOhosBottomSheet(
///   context: context,
///   title: '分享',
///   content: SizedBox(height: 200, child: ...),
/// );
///
/// // 居中形态，宽度走响应式默认：
/// await showOhosBottomSheet(
///   context: context,
///   title: '选择',
///   content: ...,
///   type: OhosSheetType.center,
/// );
/// ```
Future<void> showOhosBottomSheet({
  required BuildContext context,
  required String title,
  required Widget content,
  String? dismissLabel,
  bool showCloseButton = true,
  OhosLightMaterialLevel level = OhosLightMaterialLevel.ultraThick,
  bool lightMaterial = true,
  OhosSheetType? type,
  double? height,
  double? width,
  List<OhosSheetDetent>? detents,
  int initialDetent = 0,
  EdgeInsetsGeometry? coverPadding,

  /// Optional trigger key or BuildContext. PC defaults to a panel beside
  /// this trigger. Phones retain the bottom sheet. An explicit type wins.
  Object? anchor,
}) {
  if (blockedCockpitCommand(context)) return Future<void>.value();
  switch (type) {
    case null:
    case OhosSheetType.bottom:
    case OhosSheetType.center:
    case OhosSheetType.popup:
      return _showPanel(
        context: context,
        type: type,
        title: title,
        content: content,
        dismissLabel: dismissLabel,
        showCloseButton: showCloseButton,
        level: level,
        lightMaterial: lightMaterial,
        anchor: anchor,
        requestedHeight: height,
        requestedWidth: width,
        detents: detents,
        initialDetent: initialDetent,
      );
    case OhosSheetType.side:
      return _showSide(
        context: context,
        type: type,
        title: title,
        content: content,
        dismissLabel: dismissLabel,
        showCloseButton: showCloseButton,
        level: level,
        lightMaterial: lightMaterial,
      );
    case OhosSheetType.contentCover:
      return _showContentCover(
        context: context,
        content: content,
        level: level,
        lightMaterial: lightMaterial,
        coverPadding: coverPadding,
      );
  }
}

/// BOTTOM / CENTER / POPUP 三者共用一版面板：差别只在圆角、宽度与高度。
Future<void> _showPanel({
  required Object? anchor,
  required BuildContext context,
  required OhosSheetType? type,
  required String title,
  required Widget content,
  required String? dismissLabel,
  required bool showCloseButton,
  required OhosLightMaterialLevel level,
  required bool lightMaterial,
  required double? requestedHeight,
  required double? requestedWidth,
  required List<OhosSheetDetent>? detents,
  required int initialDetent,
}) {
  // Flutter 在路由创建时确定拖动手势。形态和几何则随路由约束持续更新。
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final trigger = overlayAnchor(anchor);
  final vision = OhosDeviceScope.isVisionOf(context);
  OhosSheetType resolve(OhosDeviceType? device, double width) {
    if (type != null) return type;
    if (vision || OhosCockpitScope.read(context) != null) {
      return OhosSheetType.center;
    }
    if (device == OhosDeviceType.phone) return OhosSheetType.bottom;
    if (device == OhosDeviceType.pc) {
      return trigger == null ? OhosSheetType.center : OhosSheetType.popup;
    }
    return OhosSheetSpec.defaultTypeFor(width);
  }

  final initialType = resolve(
    OhosDeviceScope.deviceOf(context),
    overlay.size.width,
  );
  return showModalBottomSheet<void>(
    context: context,
    anchorPoint: foldAnchor(context),
    // CENTER / POPUP 是「悬浮在中间」，不能贴底；用 `isScrollControlled`
    // + 外部 `Align` 表达位置，而不是靠 bottom sheet 默认的贴底行为。
    isScrollControlled: true,
    // 覆盖 Material 3 默认的 640 宽上限，断点依据本级 Navigator 的完整宽度。
    constraints: const BoxConstraints(),
    enableDrag: initialType != OhosSheetType.popup,
    showDragHandle: false,
    sheetAnimationStyle: OhosMotion.overlay(context),
    backgroundColor: Colors.transparent,
    elevation: 0,
    // CENTER / POPUP 需要蒙层；BOTTOM 也要。`showModalBottomSheet` 默认带
    // 蒙层，这里只在真不需要时关掉（CONTENT_COVER 那个分支单独处理）。
    barrierColor: Colors.black54,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    builder: (context) {
      if (revokeCockpitRoute(context)) return const SizedBox.shrink();
      final device = OhosDeviceScope.deviceOf(context);
      final insets = MediaQuery.viewInsetsOf(context);
      final panel = LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final resolved = resolve(device, size.width);
          final centered = resolved != OhosSheetType.bottom;
          final shape = _shapeFor(
            resolved,
            desktop: device == OhosDeviceType.pc,
          );
          final view = View.of(context);
          // showModalBottomSheet 移除了顶部 padding。按视图读回，再扣掉分栏自身偏移。
          final top = overlay.localToGlobal(Offset.zero).dy;
          final status = (view.padding.top / view.devicePixelRatio - top).clamp(
            0.0,
            size.height,
          );
          final maxHeight = OhosSheetSpec.maxPanelHeight(
            type: resolved,
            viewportHeight: size.height,
            statusBarHeight: status,
          );
          final resolvedHeight = _resolvePanelHeight(
            type: resolved,
            detents: detents,
            requestedHeight: requestedHeight,
            viewportHeight: size.height,
            shortSide: size.shortestSide,
            statusBarHeight: status,
            initialDetent: initialDetent,
          );
          final OhosThemeData theme = OhosTheme.of(context);
          Widget surface(ScrollController? scroll) {
            final Widget panel = _panelBody(
              scroll: scroll,
              context: context,
              theme: theme,
              title: title,
              content: content,
              dismissLabel: dismissLabel,
              showCloseButton: showCloseButton,
              type: resolved,
            );

            return _shell(
              context: context,
              theme: theme,
              level: level,
              lightMaterial: lightMaterial,
              shape: shape,
              child: foldRouteContent(
                context,
                size,
                !OhosDeviceScope.isAdaptiveOf(context) || scroll != null
                    ? panel
                    : _scrollPanel(panel),
              ),
            );
          }

          // Phone landscape sheet width cap (bindSheet, phone section).
          final landscape =
              device == OhosDeviceType.phone &&
              size.width + insets.horizontal > size.height + insets.vertical;
          final limit = centered
              ? (size.width - OhosSheetSpec.centeredSideMargin * 2).clamp(
                  0.0,
                  size.width,
                )
              : landscape
              ? math.min(size.width, 480.0)
              : size.width;
          final width =
              requestedWidth ??
              (centered ? OhosSheetSpec.centerDefaultWidth : limit);
          // fitContent 也必须受上限约束，否则长内容会覆盖状态栏。
          final cap = centered
              ? OhosSheetSpec.clampHeight(
                  height: maxHeight,
                  type: resolved,
                  viewportHeight: size.height,
                  shortSide: size.shortestSide,
                  statusBarHeight: status,
                )
              : maxHeight;
          final panelWidth = width.clamp(0.0, limit);
          final keyboard = MediaQuery.viewInsetsOf(
            context,
          ).bottom.clamp(0.0, cap);
          final room = cap - keyboard;
          if (!centered &&
              resolvedHeight != null &&
              detents != null &&
              detents.length > 1 &&
              room > 0) {
            final stops =
                detents
                    .map(
                      (d) => OhosSheetSpec.resolveDetent(
                        detent: d,
                        type: resolved,
                        viewportHeight: size.height,
                        shortSide: size.shortestSide,
                        statusBarHeight: status,
                      ),
                    )
                    .whereType<double>()
                    .where((h) => h > 0)
                    .map((h) => math.min(h, room))
                    .toSet()
                    .toList()
                  ..sort();
            if (stops.length > 1 &&
                stops.contains(math.min(resolvedHeight, room))) {
              return Padding(
                padding: EdgeInsets.only(bottom: keyboard),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints.tightFor(
                      width: panelWidth,
                      height: room,
                    ),
                    child: _DetentPanel(
                      room: room,
                      heights: stops,
                      initial: math.min(resolvedHeight, room),
                      builder: surface,
                    ),
                  ),
                ),
              );
            }
          }
          // Coordinates are local to this Navigator, then to the safe area
          // inside it. Re-measure on resize and fall back to the center if
          // the originating widget has gone away.
          final rect = resolved == OhosSheetType.popup
              ? anchorRect(trigger, overlay)
              : null;
          final target = rect?.shift(
            Offset(
              -insets.left - MediaQuery.paddingOf(context).left,
              -insets.top,
            ),
          );
          return CustomSingleChildLayout(
            delegate: _PanelPosition(centered, size.height - maxHeight, target),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: cap),
              child: SizedBox(
                width: panelWidth,
                height: resolvedHeight,
                child: surface(null),
              ),
            ),
          );
        },
      );
      if (!OhosDeviceScope.isAdaptiveOf(context)) return panel;
      return Padding(
        padding: insets,
        child: MediaQuery.removeViewInsets(
          context: context,
          removeTop: true,
          removeBottom: true,
          removeLeft: true,
          removeRight: true,
          child: SafeArea(
            top: false,
            bottom: false,
            minimum: vision
                ? const EdgeInsets.symmetric(horizontal: 56, vertical: 27)
                : EdgeInsets.zero,
            child: panel,
          ),
        ),
      );
    },
  );
}

// Keep the regular pinned header and footer when there is room. In a
// short viewport let them scroll with the content. The threshold is a
// layout allowance for the handle, title, action and one line of content.
Widget _scrollPanel(Widget panel) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context);
      final reserve = 144 + scale.scale(17) + scale.scale(16) + scale.scale(16);
      return SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.minHeight,
            maxHeight: constraints.maxHeight < reserve
                ? double.infinity
                : constraints.maxHeight,
          ),
          child: panel,
        ),
      );
    },
  );
}

/// 高度上限只能保证面板有地方放。横屏居中后还要检查顶边，
/// 否则 320 高的窗口里，288 高的面板会压住 24 高的状态栏。
class _PanelPosition extends SingleChildLayoutDelegate {
  const _PanelPosition(this.centered, this.minTop, this.target);
  final Rect? target;

  final bool centered;
  final double minTop;

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final free = size.height - childSize.height;
    final anchor = target;
    if (anchor != null && anchor.overlaps(Offset.zero & size)) {
      const gap = 8.0;
      final below = anchor.bottom + gap;
      final above = anchor.top - gap - childSize.height;
      if (below <= free || above >= minTop) {
        final room = math.max(0.0, size.width - childSize.width);
        final inset = math.min(OhosSheetSpec.centeredSideMargin, room / 2);
        return Offset(
          (anchor.center.dx - childSize.width / 2).clamp(inset, room - inset),
          below <= free ? below : above,
        );
      }
    }
    final y = centered ? math.max(minTop, free / 2) : free;
    return Offset((size.width - childSize.width) / 2, y);
  }

  @override
  bool shouldRelayout(_PanelPosition oldDelegate) =>
      minTop != oldDelegate.minTop ||
      centered != oldDelegate.centered ||
      target != oldDelegate.target;
}

/// SIDE：右侧抽屉，高度恒全屏、宽度随断点调整、无控制条与挡位。
Future<void> _showSide({
  required BuildContext context,
  required OhosSheetType type,
  required String title,
  required Widget content,
  required String? dismissLabel,
  required bool showCloseButton,
  required OhosLightMaterialLevel level,
  required bool lightMaterial,
}) {
  // showGeneralDialog 不会像 showDialog 那样自动捕获局部主题。
  final useRoot = OhosOverlayScope.useRootOf(context);
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRoot).context,
  );
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: useRoot,
    barrierDismissible: true,
    barrierLabel: 'dismiss',
    barrierColor: Colors.black54,
    transitionDuration: OhosMotion.overlay(context).duration!,
    pageBuilder: (_, __, ___) => themes.wrap(
      LayoutBuilder(
        builder: (context, constraints) {
          if (revokeCockpitRoute(context)) return const SizedBox.shrink();
          final windowWidth = constraints.maxWidth;
          // md 是 [600, 840) 整段。显式指定 SIDE 的窄窗也沿用半宽。
          final panelWidth = windowWidth < OhosSheetSpec.breakpointLarge
              ? windowWidth / 2
              : OhosSheetSpec.sideWideWidth;
          final OhosThemeData theme = OhosTheme.of(context);
          final Widget panel = _panelBody(
            context: context,
            theme: theme,
            title: title,
            content: content,
            dismissLabel: dismissLabel,
            showCloseButton: showCloseButton,
            type: type,
          );
          return Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: panelWidth,
              height: constraints.maxHeight,
              child: _shell(
                context: context,
                theme: theme,
                level: level,
                lightMaterial: lightMaterial,
                shape: _shapeFor(
                  type,
                  desktop:
                      OhosDeviceScope.deviceOf(context) == OhosDeviceType.pc,
                ),
                child: panel,
                sideEdge: true,
              ),
            ),
          );
        },
      ),
    ),
    transitionBuilder:
        (BuildContext context, Animation<double> a, _, Widget child) {
          // 官方：侧边「从右向左进入，原地向右退出」，不支持自定义转场。
          final Animation<Offset> slide =
              Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: a,
                  curve: OhosMotion.responsive,
                  reverseCurve: OhosMotion.standard,
                ),
              );
          return SlideTransition(position: slide, child: child);
        },
  );
}

/// CONTENT_COVER：全屏、无圆角/边框/阴影/标题/关闭按钮/**蒙层**，仅侧滑关闭。
///
/// 官方全屏样式说明「builder 内容默认布局在安全区内」：这里用 [SafeArea] 避开
/// 状态栏 / 导航条 / 刘海，再给内容一层 [coverPadding] 页面留白 —— 否则内容会
/// 紧贴窗口左上角（左侧贴边、顶部压住状态栏）。需要真贴边的全屏画面（图片 /
/// 视频）可把 `coverPadding` 显式传成 `EdgeInsets.zero`。
Future<void> _showContentCover({
  required BuildContext context,
  required Widget content,
  required OhosLightMaterialLevel level,
  required bool lightMaterial,
  EdgeInsetsGeometry? coverPadding,
}) {
  final EdgeInsetsGeometry resolvedPadding =
      coverPadding ?? const EdgeInsets.all(16);
  // showGeneralDialog 不会像 showDialog 那样自动捕获局部主题。
  final useRoot = OhosOverlayScope.useRootOf(context);
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRoot).context,
  );
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: useRoot,
    // **无蒙层**是官方的硬规格（「不支持蒙层效果」），不是省略。
    // Flutter 的 `barrierColor` 给 `Colors.transparent` 仍然会拦截点击，
    // 所以这里用 `showGeneralDialog` 并显式给透明 + 允许侧滑关闭。
    barrierDismissible: true,
    barrierLabel: 'dismiss',
    barrierColor: Colors.transparent,
    transitionDuration: OhosMotion.overlay(context).duration!,
    pageBuilder: (_, __, ___) => themes.wrap(
      Builder(
        builder: (context) {
          final OhosThemeData theme = OhosTheme.of(context);
          if (revokeCockpitRoute(context)) return const SizedBox.shrink();
          return SizedBox.expand(
            child: Material(
              color: theme.cardColor,
              child: SafeArea(
                child: Padding(padding: resolvedPadding, child: content),
              ),
            ),
          );
        },
      ),
    ),
    transitionBuilder:
        (BuildContext context, Animation<double> a, _, Widget child) {
          final Animation<Offset> slide =
              Tween<Offset>(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: a,
                  curve: OhosMotion.responsive,
                  reverseCurve: OhosMotion.standard,
                ),
              );
          return SlideTransition(
            position: slide,
            child: FadeTransition(opacity: a, child: child),
          );
        },
  );
}

/// 面板本体（标题栏 + 内容 + 操作区）。标题与关闭按钮按形态开关。
Widget _panelBody({
  ScrollController? scroll,
  required BuildContext context,
  required OhosThemeData theme,
  required String title,
  required Widget content,
  required String? dismissLabel,
  required bool showCloseButton,
  required OhosSheetType type,
}) {
  final bool withChrome = OhosSheetSpec.hasTitleAndClose(type);
  return SafeArea(
    // 底部不再写 0：面板贴着窗口底边时，`SafeArea` 只让出系统导航条的高度，
    // 内容自己那一圈 16vp 留白会整个丢失，图标行直接压在下边缘上。
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        dismissLabel != null ? 0 : OhosSheetSpec.contentBottomGap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // 控制条只在支持挡位的形态下画 —— SIDE / CONTENT_COVER 官方明确
          // 「不支持控制条」，画上去就是凭空多一个手柄。
          if (OhosSheetSpec.supportsDragBar(type) && withChrome)
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: theme.policy.line(theme.textTertiaryColor, 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          if (withChrome)
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.titleMedium?.copyWith(
                      color: theme.textPrimaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (showCloseButton)
                  OhosPressFeedback(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(17),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.policy.tint(theme.textPrimaryColor, 0.06),
                        border: theme.usesOutlines
                            ? Border.fromBorderSide(
                                ohosBorderSide(context, theme.dividerColor),
                              )
                            : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.close_rounded,
                          semanticLabel: MaterialLocalizations.of(
                            context,
                          ).closeButtonLabel,
                          size: 22,
                          color: theme.textSecondaryColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          if (withChrome) const SizedBox(height: 12),
          Flexible(
            fit: scroll == null ? FlexFit.loose : FlexFit.tight,
            child: SingleChildScrollView(
              controller: scroll,
              physics: scroll == null
                  ? null
                  : const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
              child: content,
            ),
          ),
          if (dismissLabel != null) ...<Widget>[
            const SizedBox(height: 8),
            const OhosDivider(indent: 0, endIndent: 0),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: OhosButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(dismissLabel),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// 面板外壳：毛玻璃 / 纯色 + 按形态给描边。
Widget _shell({
  required BuildContext context,
  required OhosThemeData theme,
  required OhosLightMaterialLevel level,
  required bool lightMaterial,
  required BorderRadius shape,
  required Widget child,
  bool sideEdge = false,
}) {
  if (!lightMaterial || !theme.policy.allowsBlur) {
    // 关掉毛玻璃，或这套主题不做整层模糊：退化成纯色面板。
    //
    // 墨屏上面板与页面同为纯白，边会整个消失 —— 必须按形态描边：
    // BOTTOM 只要顶上一条；CENTER / POPUP / SIDE 要四边，否则悬浮面板
    // 在白底上没有轮廓。原实现写死了 `BorderRadius.vertical(top:)`，
    // 那是只有底部形态时才成立。
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: theme.usesOutlines
          ? RoundedRectangleBorder(
              borderRadius: shape,
              side: ohosBorderSide(
                context,
                theme.dividerColor,
                width: theme.outlineWidth,
              ),
            )
          : null,
      borderRadius: theme.usesOutlines ? null : shape,
      child: child,
    );
  }
  return OhosLightMaterial(level: level, borderRadius: shape, child: child);
}

/// 按形态给圆角。
///
/// **官方**：BOTTOM 只显示上面两角（「即使设置了底部 2 个圆角也不生效」）；
/// CONTENT_COVER 完全没有圆角；其余三型四角皆圆。默认半径 32vp。
BorderRadius _shapeFor(OhosSheetType type, {bool desktop = false}) {
  // PC Sketch kit, Container/bindSheet/PC.
  final r = Radius.circular(desktop ? 16 : OhosSheetSpec.radius);
  if (type == OhosSheetType.contentCover) {
    return BorderRadius.zero;
  }
  if (type == OhosSheetType.bottom) {
    return BorderRadius.vertical(top: r);
  }
  return BorderRadius.all(r);
}

/// 高度解析：detents 生效时 `height` 失效（官方原文），取首挡。
///
/// [statusBarHeight] 只影响「面板能给状态栏让位多少」这一件事，
/// 见 [OhosSheetSpec.topGap]。
double? _resolvePanelHeight({
  required OhosSheetType type,
  required List<OhosSheetDetent>? detents,
  required double? requestedHeight,
  required double viewportHeight,
  required double shortSide,
  required double statusBarHeight,
  required int initialDetent,
}) {
  final List<OhosSheetDetent>? list = detents;
  if (list != null && list.isNotEmpty && OhosSheetSpec.supportsDetents(type)) {
    final int index = initialDetent.clamp(0, list.length - 1);
    final double? resolved = OhosSheetSpec.resolveDetent(
      detent: list[index],
      type: type,
      viewportHeight: viewportHeight,
      shortSide: shortSide,
      statusBarHeight: statusBarHeight,
    );
    if (resolved != null) {
      return resolved;
    }
    // fitContent：交给内容自己撑。
    return null;
  }
  if (requestedHeight != null) {
    return OhosSheetSpec.clampHeight(
      height: requestedHeight,
      type: type,
      viewportHeight: viewportHeight,
      shortSide: shortSide,
      statusBarHeight: statusBarHeight,
    );
  }
  // 未指定高度：CENTER / POPUP 给官方默认 560（同样受夹取约束）。
  if (type == OhosSheetType.center || type == OhosSheetType.popup) {
    return OhosSheetSpec.clampHeight(
      height: OhosSheetSpec.centeredFixedHeight,
      type: type,
      viewportHeight: viewportHeight,
      shortSide: shortSide,
      statusBarHeight: statusBarHeight,
    );
  }
  return null;
}

/// 标题拖动和正文滚动共用同一面板高度。滚动到顶部后下滑才缩小面板。
class _DetentPanel extends StatefulWidget {
  const _DetentPanel({
    required this.heights,
    required this.room,
    required this.initial,
    required this.builder,
  });
  final List<double> heights;
  final double room;
  final double initial;
  final Widget Function(ScrollController) builder;
  @override
  State<_DetentPanel> createState() => _DetentPanelState();
}

class _DetentPanelState extends State<_DetentPanel> {
  final controller = DraggableScrollableController();
  double start = 0;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void settle(double velocity) {
    if (!controller.isAttached) return;
    final h = widget.heights;
    final nearest = h.reduce(
      (a, b) => (a - start).abs() < (b - start).abs() ? a : b,
    );
    final next = OhosSheetSpec.resolveDetentIndex(
      current: h.indexOf(nearest),
      delta: start - controller.pixels,
      velocity: velocity,
      heights: h,
    );
    final duration = ohosMotion(context, const Duration(milliseconds: 200));
    start = 0;
    final goal = h[next] / widget.room;
    if (duration == Duration.zero) {
      controller.jumpTo(goal);
    } else {
      controller.animateTo(goal, duration: duration, curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stops = widget.heights.map((h) => h / widget.room).toList();
    return DraggableScrollableSheet(
      expand: false,
      controller: controller,
      initialChildSize: widget.initial / widget.room,
      minChildSize: stops.first,
      maxChildSize: stops.last,
      snap: true,
      snapSizes: stops,
      shouldCloseOnMinExtent: false,
      builder: (context, scroll) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) => start = controller.pixels,
        onVerticalDragUpdate: (d) => controller.jumpTo(
          (controller.size - d.delta.dy / widget.room).clamp(
            stops.first,
            stops.last,
          ),
        ),
        onVerticalDragEnd: (d) => settle(d.primaryVelocity ?? 0),
        onVerticalDragCancel: () {
          if (start > 0 && controller.isAttached) {
            controller.jumpTo(
              (start / widget.room).clamp(stops.first, stops.last),
            );
            start = 0;
          }
        },
        child: LayoutBuilder(
          builder: (context, bounds) =>
              SizedBox(height: bounds.maxHeight, child: widget.builder(scroll)),
        ),
      ),
    );
  }
}
