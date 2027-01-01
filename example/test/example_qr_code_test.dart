import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/example_qr_code.dart';
import 'package:ohos_ui_example/src/material_compat.dart';

Widget host(Widget child) => OhosTheme(
  data: OhosThemeData.light(),
  child: MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('方码非就绪态不编码旧载荷，仅过期能刷新', (t) async {
    int n = 0;
    for (final state in [
      ExampleQrCodeState.expired,
      ExampleQrCodeState.loading,
      ExampleQrCodeState.unavailable,
      ExampleQrCodeState.ready,
    ]) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 140,
            height: 100,
            child: ExampleQrCode(
              data: state == ExampleQrCodeState.ready
                  ? 'harmony_ui'
                  : 'a' * 6000,
              state: state,
              onRefresh: () => n++,
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 80));
      expect(
        find.byType(OhosLoadingIndicator),
        state == ExampleQrCodeState.loading ? findsOneWidget : findsNothing,
      );
      await t.tapAt(t.getCenter(find.byType(ExampleQrCode)));
      await t.pump();
      expect(n, 1);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('二维码在矩形紧约束内保持正方形并留下四模块净空', (tester) async {
    await tester.pumpWidget(
      OhosTheme(
        data: OhosThemeData.light(),
        child: const Center(
          child: SizedBox(
            width: 104,
            height: 58,
            child: ExampleQrCode(data: 'a', size: 290),
          ),
        ),
      ),
    );
    final qr = find.byType(ExampleQrCode);
    final paint = find.descendant(of: qr, matching: find.byType(CustomPaint));
    final box = tester.renderObject<RenderBox>(paint);
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    // 短载荷为 21 个模块，含净空共 29 个模块，缩放后每模块为 2。
    expect(rect.width, closeTo(42, 0.001));
    expect(rect.height, closeTo(42, 0.001));
    expect(rect.center, tester.getCenter(qr));
  });
}
