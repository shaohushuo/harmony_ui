import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget host(
  Widget body, {
  double scale = 1,
  bool rtl = false,
  bool bounce = true,
}) => OhosTheme(
  data: OhosThemeData.light(),
  child: OhosMotionScope(
    durationScale: scale,
    scrollPhysics: bounce,
    child: OhosDeviceScope(
      device: OhosDeviceType.phone,
      child: MaterialApp(
        builder: (_, child) => Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: Scaffold(body: body),
      ),
    ),
  ),
);

void main() {
  for (final rtl in [false, true]) {
    testWidgets('层级边缘返回跟手、系统取消复位、越过阈值提交 RTL=$rtl', (t) async {
      await t.pumpWidget(host(const Text('来源'), rtl: rtl));
      final context = t.element(find.text('来源'));
      final route = OhosPageRoute<void>(
        context: context,
        builder: (_) => const Scaffold(body: Text('目标')),
      );
      Navigator.of(context).push(route);
      await t.pumpAndSettle();
      final start = Offset(rtl ? 796 : 4, 260);
      final step = Offset(rtl ? -1 : 1, 0);
      final drag = await t.startGesture(start);
      await drag.moveBy(step * 32);
      await drag.moveBy(step * 160);
      await t.pump();
      expect(route.animation!.value, inExclusiveRange(.65, .9));
      await drag.cancel();
      await t.pumpAndSettle();
      expect(route.animation!.value, 1);
      expect(route.navigator!.userGestureInProgress, isFalse);
      await t.dragFrom(start, step * 570);
      await t.pumpAndSettle();
      expect(find.text('目标'), findsNothing);
      expect(find.text('来源'), findsOneWidget);
    });
  }
  testWidgets('返回保护与非边缘拖动不抢占页面', (t) async {
    await t.pumpWidget(host(const Text('来源')));
    final context = t.element(find.text('来源'));
    Navigator.of(context).push(
      OhosPageRoute<void>(
        context: context,
        builder: (_) =>
            const PopScope(canPop: false, child: Scaffold(body: Text('有草稿'))),
      ),
    );
    await t.pumpAndSettle();
    for (final x in [4.0, 120.0]) {
      await t.dragFrom(Offset(x, 240), const Offset(530, 0));
      await t.pumpAndSettle();
      expect(find.text('有草稿'), findsOneWidget);
    }
  });
  testWidgets('等高列表移动保留状态、退场禁止命中、撤销删除复用节点', (t) async {
    Widget list(List<int> ids, {double speed = 1}) => host(
      OhosMotionList<int>(
        items: ids,
        idOf: (id) => id,
        itemExtent: 64,
        itemBuilder: (_, id) => TextField(key: ValueKey('row-$id')),
      ),
      scale: speed,
    );
    final first = find.byKey(const ValueKey('row-1'));
    final second = find.byKey(const ValueKey('row-2'));
    await t.pumpWidget(list([1, 2, 3]));
    final entry = t.state(first);
    await t.pumpWidget(list([3, 1, 4]));
    await t.pump(const Duration(milliseconds: 90));
    expect(t.getTopLeft(first).dy, inExclusiveRange(0, 64));
    expect(second.hitTestable(), findsNothing);
    await t.pumpWidget(list([2, 1, 4]));
    await t.pumpAndSettle();
    expect(t.state(first), same(entry));
    expect(t.getTopLeft(second).dy, 0);
    expect(find.byKey(const ValueKey('row-3')), findsNothing);
    await t.pumpWidget(list([4], speed: 0));
    expect(first, findsNothing);
  });
  testWidgets('分区切换在过渡帧只允许新分区交互', (t) async {
    Widget sections(bool selected) => host(
      Stack(
        children: [
          OhosMotionSection(active: !selected, child: const Text('a')),
          OhosMotionSection(active: selected, child: const Text('b')),
        ],
      ),
    );
    await t.pumpWidget(sections(false));
    await t.pumpAndSettle();
    await t.pumpWidget(sections(true));
    await t.pump(const Duration(milliseconds: 70));
    expect(find.text('a'), findsOneWidget);
    expect(find.text('a').hitTestable(), findsNothing);
    expect(find.text('b').hitTestable(), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('a'), findsNothing);
  });
  testWidgets('窗口倍率与手势覆盖，关闭动画立即停用回弹', (t) async {
    for (final scale in [2.0, 0.0, 1.0]) {
      await t.pumpWidget(
        host(const Text('控件'), scale: scale, bounce: scale != 1),
      );
      final ctx = t.element(find.text('控件'));
      expect(
        OhosMotion.duration(ctx, OhosMotion.local),
        OhosMotion.local * scale,
      );
      expect(OhosScrollPhysics.maybeOf(ctx) != null, scale == 2);
    }
  });
}
