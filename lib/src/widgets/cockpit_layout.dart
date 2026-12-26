import '../material_compat.dart';

import '../theme/ohos_theme.dart';
import 'ohos_device_scope.dart';

bool restrictedCockpit(BuildContext context) =>
    OhosCockpitScope.maybeOf(context)?.restricted ?? false;

bool blockedCockpitCommand(BuildContext context) =>
    OhosCockpitScope.read(context)?.restricted ?? false;

/// Apply the host rectangle once, above the navigator where possible. All
/// overlays then use the same origin as their anchors, including HiCar splits.
class CockpitViewport extends StatelessWidget {
  const CockpitViewport({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final car = OhosCockpitScope.maybeOf(context);
    if (car == null ||
        context.dependOnInheritedWidgetOfExactType<_Applied>() != null) {
      return child;
    }
    final media = MediaQuery.maybeOf(context);
    if (media == null) return child;
    final region = car.viewport(media.size, media.padding);
    if (region.isEmpty) return const SizedBox.shrink();
    final inset = EdgeInsets.fromLTRB(
      region.left,
      region.top,
      media.size.width - region.right,
      media.size.height - region.bottom,
    );
    return _Applied(
      child: Padding(
        padding: inset,
        child: MediaQuery(
          data: media
              .removeDisplayFeatures(region)
              .copyWith(
                size: region.size,
                disableAnimations: car.restricted || media.disableAnimations,
              ),
          child: child,
        ),
      ),
    );
  }
}

class _Applied extends InheritedWidget {
  const _Applied({required super.child});
  @override
  bool updateShouldNotify(_Applied oldWidget) => false;
}

/// Replace sensitive content completely. No retained focus node, hit target
/// or accessibility action can reveal the original value.
class CockpitUnavailable extends StatelessWidget {
  const CockpitUnavailable({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return Semantics(
      enabled: false,
      label: '当前操作受限',
      child: ExcludeSemantics(
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 24,
              color: theme.textPrimaryColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// Remove only the popup route that observed the restriction, even if
/// another route was pushed before the post-frame callback runs.
bool revokeCockpitRoute(BuildContext context) {
  if (!restrictedCockpit(context)) return false;
  final route = ModalRoute.of(context);
  if (route is PopupRoute) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route.isActive) route.navigator?.removeRoute(route);
    });
  }
  return true;
}

class CockpitOverlay extends StatelessWidget {
  const CockpitOverlay({super.key, required this.child, this.dismiss});
  final Widget child;
  final VoidCallback? dismiss;
  @override
  Widget build(BuildContext context) {
    if (dismiss == null) {
      return revokeCockpitRoute(context) ? const SizedBox.shrink() : child;
    }
    if (!restrictedCockpit(context)) return child;
    WidgetsBinding.instance.addPostFrameCallback((_) => dismiss!());
    return const SizedBox.shrink();
  }
}

/// Set only by a wide OhosScaffold around its own bottom navigation slot.
class CockpitRail extends InheritedWidget {
  const CockpitRail({super.key, required super.child});
  @override
  bool updateShouldNotify(CockpitRail oldWidget) => false;
}
