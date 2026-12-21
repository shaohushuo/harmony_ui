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
  testWidgets('底部页签的手势区不挤占栏体', (t) async {
    for (final type in [
      OhosNavigationBarType.tile,
      OhosNavigationBarType.float,
    ]) {
      await t.pumpWidget(
        host(
          MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(bottom: 28)),
            child: OhosNavigationBar(
              type: type,
              destinations: const [
                OhosNavigationDestination(icon: Icon(Icons.home), label: '首页'),
                OhosNavigationDestination(icon: Icon(Icons.star), label: '收藏'),
              ],
              currentIndex: 0,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      expect(
        t.getBottomLeft(find.byType(OhosNavigationBar)).dy -
            t.getBottomLeft(find.text('首页')).dy,
        greaterThanOrEqualTo(28),
      );
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('子页签一条线跟手移动和复位', (t) async {
    final ctl = TabController(length: 3, vsync: t);
    addTearDown(ctl.dispose);
    await t.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: OhosTabBar(
            controller: ctl,
            tabs: const [Text('甲'), Text('乙'), Text('丙')],
            followPage: true,
          ),
        ),
      ),
    );
    final line = find.byKey(const ValueKey('ohos-tab-line'));
    final x = t.getCenter(line).dx;
    ctl.offset = .5;
    await t.pump();
    expect(t.getCenter(line).dx, x + 50);
    ctl.offset = 0;
    await t.pump();
    expect(t.getCenter(line).dx, x);
    await t.tap(find.text('丙'));
    await t.pumpAndSettle();
    expect(t.getCenter(line).dx, x + 200);
  });
}
