import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget host(Widget child, {OhosThemeData? theme}) => OhosTheme(
  data: theme ?? OhosThemeData.light(),
  child: MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);
void main() {
  testWidgets('两倍字号下点、零、临界数字和三位数不挤动宿主', (t) async {
    var n = 0;
    for (final count in [-1, 0, 99, 100, 999]) {
      await t.pumpWidget(
        host(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: OhosBadge(
              isDot: count < 0,
              count: count,
              maxCount: count == 999 ? 999 : 99,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => n++,
                child: const SizedBox.square(dimension: 32),
              ),
            ),
          ),
        ),
      );
      final rect = t.getRect(find.byType(OhosBadge));
      expect(rect.size, const Size.square(32));
      if (count > 0) {
        expect(find.text(count == 100 ? '99+' : '$count'), findsOneWidget);
      } else {
        expect(find.byType(Text), findsNothing);
      }
      await t.tapAt(rect.topRight + const Offset(-3, 3));
      expect(t.takeException(), isNull);
    }
    expect(n, 5);
  });
}
