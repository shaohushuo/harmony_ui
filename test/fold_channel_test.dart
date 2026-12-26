import 'dart:ui' as ui;
import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

void main() {
  // Exercise the actual binary channel without spoofing Platform on non-OHOS hosts.
  if (!const bool.fromEnvironment('HARMONY_UI_FOLD_TEST')) return;
  testWidgets('原生物理像素、多折状态、窗口校验和 Flutter 信号优先级', (tester) async {
    const channel = MethodChannel('harmony_ui/fold');
    final messenger = tester.binding.defaultBinaryMessenger;
    List<num> payload = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'snapshot');
      return payload;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(1600, 1200);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      OhosTheme(
        data: OhosThemeData.light(),
        child: MaterialApp(
          home: OhosScaffold(body: SizedBox.expand(key: key)),
        ),
      ),
    );
    Future<Rect> update(List<num> v) async {
      payload = v;
      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(const MethodCall('changed')),
        (_) {},
      );
      await tester.pump();
      return tester.getRect(find.byKey(key));
    }

    const all = Rect.fromLTRB(0, 0, 800, 600);
    expect(
      await update([1600, 1200, 3, -100, 600, 1800, 0]),
      const Rect.fromLTRB(0, 340, 800, 600),
    );
    expect(
      await update([1600, 1200, 3, 800, 0, 0, 1200]),
      const Rect.fromLTRB(0, 0, 384, 600),
    );
    for (final status in [0, 1, 2, 11, 12, 99]) {
      expect(await update([1600, 1200, status, 800, 0, 0, 1200]), all);
    }
    for (final status in [13, 21, 22, 23]) {
      final actual = await update([
        1600,
        1200,
        status,
        500,
        0,
        0,
        1200,
        1100,
        0,
        0,
        1200,
      ]);
      expect(actual, switch (status) {
        13 => const Rect.fromLTRB(266, 0, 800, 600),
        23 => const Rect.fromLTRB(0, 0, 234, 600),
        _ => const Rect.fromLTRB(0, 0, 534, 600),
      });
    }
    for (final bad in <List<num>>[
      [],
      [1600, 1200, 3, 1],
      [1600, 1200, 3, double.nan, 0, 0, 1200],
      [1500, 1200, 3, 800, 0, 0, 1200],
      [1600, 1200, 3, -100, 0, 0, 1200],
    ]) {
      expect(await update(bad), all);
    }
    tester.view.displayFeatures = const [
      ui.DisplayFeature(
        type: ui.DisplayFeatureType.fold,
        state: ui.DisplayFeatureState.postureFlat,
        bounds: Rect.fromLTRB(400, 0, 400, 600),
      ),
    ];
    expect(await update([1600, 1200, 3, 800, 0, 0, 1200]), all);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
