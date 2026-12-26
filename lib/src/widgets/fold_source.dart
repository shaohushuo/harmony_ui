import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'fold_channel.dart';
import 'ohos_device_scope.dart';

bool _fold(ui.DisplayFeature f) =>
    f.type == ui.DisplayFeatureType.fold ||
    f.type == ui.DisplayFeatureType.hinge;

// UX 4.1.4 (phone tabletop), foldable PC (46–64 vp). The 16 vp
// book margin on each side is a library default. A physical hinge always
// takes precedence over a smaller recommended exclusion zone.
ui.DisplayFeature? _exclusion(ui.DisplayFeature f, Size size, bool pc) {
  final b = f.bounds;
  final half = f.state == ui.DisplayFeatureState.postureHalfOpened;
  if (!b.isFinite ||
      b.width < 0 ||
      b.height < 0 ||
      size.isEmpty ||
      (!half && (f.type != ui.DisplayFeatureType.hinge || b.isEmpty))) {
    return null;
  }
  final vertical = b.top <= 0 && b.bottom >= size.height;
  final horizontal = b.left <= 0 && b.right >= size.width;
  if (vertical == horizontal) return null;
  final extent = vertical ? size.width : size.height;
  final low = vertical ? b.left : b.top;
  final high = vertical ? b.right : b.bottom;
  if (low >= extent || high <= 0) return null;
  final center = (low + high) / 2;
  final before = !half
      ? 0.0
      : pc
      ? 32.0
      : 16.0;
  final after = !half
      ? 0.0
      : pc
      ? 32.0
      : vertical
      ? 16.0
      : 40.0;
  final start = math.max(0.0, math.min(low, center - before));
  final end = math.min(extent, math.max(high, center + after));
  if (start == 0 && end == extent) return null;
  return ui.DisplayFeature(
    bounds: vertical
        ? Rect.fromLTRB(start, 0, end, size.height)
        : Rect.fromLTRB(0, start, size.width, end),
    type: f.type,
    state: f.state,
  );
}

// Install normalized features above the Navigator so Flutter routes, popup
// menus and the page agree. Never expand the same asymmetric band twice.
class FoldSource extends StatelessWidget {
  const FoldSource({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final parent = context.dependOnInheritedWidgetOfExactType<_Source>();
    final data = MediaQuery.maybeOf(context);
    if (data == null) return child;
    final inherited =
        parent != null &&
        (!data.displayFeatures.any(_fold) ||
            listEquals(parent.routes, data.displayFeatures));
    final pc = OhosDeviceScope.deviceOf(context) == OhosDeviceType.pc;
    Widget resolve(List<ui.DisplayFeature> native) {
      if (inherited) {
        return _Source(
          routes: parent.routes,
          bands: parent.bands,
          window: parent.window,
          child: MediaQuery(data: data, child: child),
        );
      }
      final features = <ui.DisplayFeature>[
        for (final f in [...data.displayFeatures, ...native])
          if (!_fold(f))
            f
          else if (_exclusion(f, data.size, pc) case final band?)
            band,
      ];
      final bands = features.where(_fold).toList();
      // Flutter 3.35 DisplayFeatureSubScreen extends an earlier page past
      // its end when processing a second parallel crease. Route overlays
      // must use the outside pages. Retain both axes for adaptive panes.
      // An already-open route retains its original anchor. When the
      // keyboard occupies the entire lower page, remove that page from
      // Flutter's list of possible targets until the keyboard closes.
      final covered =
          bands.length == 1 &&
          bands.single.bounds.width == data.size.width &&
          data.viewInsets.bottom > 0 &&
          bands.single.bounds.bottom >=
              data.size.height - data.viewInsets.bottom;
      final routes = bands.length < 2 && !covered
          ? features
          : <ui.DisplayFeature>[
              ...features.where((f) => !_fold(f)),
              ui.DisplayFeature(
                type: ui.DisplayFeatureType.hinge,
                bounds: covered
                    ? Rect.fromLTRB(
                        0,
                        bands.single.bounds.top,
                        data.size.width,
                        data.size.height,
                      )
                    : bands
                          .map((f) => f.bounds)
                          .reduce((a, b) => a.expandToInclude(b)),
                state: ui.DisplayFeatureState.postureHalfOpened,
              ),
            ];
      return _Source(
        window: data,
        routes: routes,
        bands: bands,
        child: MediaQuery(
          data: data.copyWith(displayFeatures: routes),
          child: child,
        ),
      );
    }

    // Flutter's window-local data wins, including an explicit flat state.
    if (!FoldChannel.enabled || parent != null) {
      return resolve(const []);
    }
    return ValueListenableBuilder(
      valueListenable: FoldChannel.instance,
      builder: (_, _, _) => resolve(
        data.displayFeatures.any(_fold)
            ? const []
            : FoldChannel.instance.features(data),
      ),
    );
  }
}

class _Source extends InheritedWidget {
  const _Source({
    required this.window,
    required this.routes,
    required this.bands,
    required super.child,
  });
  final MediaQueryData window;
  final List<ui.DisplayFeature> routes;
  final List<ui.DisplayFeature> bands;
  @override
  bool updateShouldNotify(_Source oldWidget) =>
      !listEquals(bands, oldWidget.bands) ||
      !listEquals(routes, oldWidget.routes) ||
      window != oldWidget.window;
}

// A Scaffold body may already exclude system bars and the IME. Translate
// only when the local box matches those known insets. A nested arbitrary
// box does not have a known window origin and must not be split again.
MediaQueryData foldViewport(BuildContext context, Size bounds) {
  final data = MediaQuery.of(context);
  if (bounds == data.size || !data.displayFeatures.any(_fold)) return data;
  final window = context.dependOnInheritedWidgetOfExactType<_Source>()?.window;
  if (window == null || data.size != window.size) return data;
  for (final inset in [
    window.padding + window.viewInsets,
    window.padding,
    window.viewInsets,
  ]) {
    final local = inset.deflateRect(Offset.zero & window.size);
    if (local.size != bounds) continue;
    return data.copyWith(
      size: bounds,
      displayFeatures: [
        for (final f in data.displayFeatures)
          if (f.bounds.overlaps(local))
            ui.DisplayFeature(
              bounds: f.bounds.intersect(local).shift(-local.topLeft),
              type: f.type,
              state: f.state,
            ),
      ],
    );
  }
  return data;
}

List<Rect> paneRegions(BuildContext context, MediaQueryData data) {
  final source = context.dependOnInheritedWidgetOfExactType<_Source>();
  final bands = source?.bands;
  return foldRegions(
    bands != null &&
            source?.window.size == data.size &&
            data.displayFeatures.any(_fold)
        ? data.copyWith(displayFeatures: bands)
        : data,
  );
}

List<Rect> foldRegions(MediaQueryData data) {
  final full = Offset.zero & data.size;
  var screens = [full];
  for (final f in data.displayFeatures.where(_fold)) {
    screens = [
      for (final r in screens)
        if (r.overlaps(f.bounds))
          ...DisplayFeatureSubScreen.subScreensInBounds(r, [
            f.bounds.intersect(r),
          ])
        else
          r,
    ];
  }
  return screens.isEmpty ? [full] : screens;
}

Rect foldRegion(BuildContext context, MediaQueryData data, {Offset? anchor}) {
  final regions = foldRegions(data);
  if (regions.length == 1) return regions.first;
  final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
  final visible = data.viewInsets.deflateRect(Offset.zero & data.size);
  final usable = regions.where((r) => r.overlaps(visible)).toList();
  if (usable.isEmpty) return regions.first;
  if (anchor != null) {
    for (final r in usable) {
      if (r.contains(anchor)) return r;
    }
  }
  // Controls prefer the lower half unless the keyboard covers it. In book
  // mode prefer the largest page, breaking ties in reading order.
  double score(Rect r) {
    final v = r.intersect(visible);
    if (r.top > 0 && v.height >= 180) return double.infinity;
    return v.width * v.height;
  }

  return usable.reduce((a, b) {
    final x = score(a), y = score(b);
    return y > x || (y == x && (rtl ? b.left > a.left : b.left < a.left))
        ? b
        : a;
  });
}

// Flutter's DisplayFeatureSubScreen pads the route but leaves the full
// MediaQuery size. Sheet contents must see their actual local viewport.
Widget foldRouteContent(BuildContext context, Size size, Widget child) {
  final source = context.dependOnInheritedWidgetOfExactType<_Source>();
  final media = MediaQuery.of(context);
  return MediaQuery(
    data: source != null && source.bands.isNotEmpty
        ? media.copyWith(size: size)
        : media,
    child: child,
  );
}

Offset? foldAnchor(BuildContext context) {
  final navigator = Navigator.of(context);
  final media = MediaQuery.of(navigator.context);
  final surface = navigator.overlay?.context.findRenderObject();
  final box = context.findRenderObject();
  if (box is RenderBox && box.hasSize && box.attached) {
    final global = box.localToGlobal(box.size.center(Offset.zero));
    if (!global.isFinite) return null;
    final point = surface is RenderBox ? surface.globalToLocal(global) : global;
    if (!media.displayFeatures.any(_fold)) {
      // A flat phone may enter tabletop while this route is still open.
      // Keep the horizontal anchor for a subsequent book configuration.
      return OhosDeviceScope.deviceOf(context) == OhosDeviceType.phone
          ? Offset(point.dx, double.maxFinite)
          : point;
    }
    final selected = foldRegion(context, media, anchor: point);
    if (OhosDeviceScope.deviceOf(context) != OhosDeviceType.pc &&
        selected.width == media.size.width) {
      return foldRegion(context, media).center;
    }
    return selected.center;
  }
  return null;
}
