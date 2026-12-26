import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'device_type_stub.dart' if (dart.library.io) 'device_type_io.dart';

// One channel per engine, including when multiple routes capture OhosTheme.
// Subscribe lazily. Native callbacks and window metrics can arrive in either
// order, so only commit the latest request and check size again at layout.
class FoldChannel extends ValueNotifier<List<num>> with WidgetsBindingObserver {
  FoldChannel._() : super(const []);

  static final instance = FoldChannel._();
  static const _channel = MethodChannel('harmony_ui/fold');
  static bool get enabled =>
      isOhosHost || const bool.fromEnvironment('HARMONY_UI_FOLD_TEST');
  int _generation = 0;

  @override
  void addListener(VoidCallback listener) {
    final first = !hasListeners;
    super.addListener(listener);
    if (!first || !enabled) return;
    WidgetsBinding.instance.addObserver(this);
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') await _refresh();
    });
    _refresh();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners || !enabled) return;
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    _channel.setMethodCallHandler(null);
    value = const [];
  }

  @override
  void didChangeMetrics() => _refresh();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final generation = ++_generation;
    List<num> next = const [];
    try {
      final raw = await _channel.invokeListMethod<Object?>('snapshot');
      if (raw != null && raw.every((v) => v is num && v.isFinite)) {
        next = raw.cast<num>();
      }
    } on MissingPluginException {
      // Older hosts can still supply Flutter display features.
    } on PlatformException {
      // A window may be detached between metrics and this request.
    }
    if (generation == _generation && !listEquals(value, next)) value = next;
  }

  List<ui.DisplayFeature> features(MediaQueryData data) {
    final v = value;
    final dpr = data.devicePixelRatio;
    if (v.length < 7 ||
        (v.length - 3) % 4 != 0 ||
        (data.size.width * dpr - v[0]).abs() > 1 ||
        (data.size.height * dpr - v[1]).abs() > 1) {
      return const [];
    }
    // @ohos.display FoldStatus. Creases are in physical screen coordinates
    // translated to the window by ArkTS. Do not guess a missing second axis.
    final status = v[2];
    final result = <ui.DisplayFeature>[];
    for (var i = 3; i < v.length; i += 4) {
      final active = switch (status) {
        3 => i == 3,
        13 => i == 3,
        21 || 22 => i == 7 || v.length == 7,
        23 => i == 3 || i == 7,
        _ => false,
      };
      if (!active || v[i + 2] < 0 || v[i + 3] < 0) continue;
      result.add(
        ui.DisplayFeature(
          bounds: Rect.fromLTWH(
            v[i] / dpr,
            v[i + 1] / dpr,
            v[i + 2] / dpr,
            v[i + 3] / dpr,
          ),
          type: ui.DisplayFeatureType.fold,
          state: ui.DisplayFeatureState.postureHalfOpened,
        ),
      );
    }
    return result;
  }
}
