import 'package:harmony_ui/src/material_compat.dart';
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

  testWidgets('留白在无界 Row 和 ListView 不产生无限尺寸', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 220,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '标题' * 80,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const OhosBlank(axis: Axis.horizontal, minSize: 18),
              const Text('更多'),
            ],
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(OhosBlank)).width, 18);
    await t.pumpWidget(
      host(
        ListView(
          children: const [
            OhosBlank(minSize: 22),
            OhosBlank(minSize: double.infinity),
          ],
        ),
      ),
    );
    expect(t.getSize(find.byType(OhosBlank).first).height, 22);
    expect(t.takeException(), isNull);
  });

  testWidgets('横竖线整数和分数倍率均为一个物理像素，圆端粗线有足够高度', (t) async {
    for (final dpr in [1.0, 1.5, 2.0, 3.0]) {
      for (final vertical in [true, false]) {
        await t.pumpWidget(
          host(
            MediaQuery(
              data: MediaQueryData(devicePixelRatio: dpr),
              child: OhosDivider(vertical: vertical, height: 50),
            ),
            theme: OhosThemeData.ink(),
          ),
        );
        final size = t.getSize(
          find.descendant(
            of: find.byType(OhosDivider),
            matching: find.byType(ColoredBox),
          ),
        );
        expect((vertical ? size.width : size.height) * dpr, closeTo(1, .0001));
      }
    }
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 180,
          child: OhosDivider(thickness: 8, lineCap: OhosLineCap.round),
        ),
      ),
    );
    expect(t.getSize(find.byType(OhosDivider)).height, 8);
    final paint = find.descendant(
      of: find.byType(OhosDivider),
      matching: find.byType(CustomPaint),
    );
    expect(
      paint,
      paints..line(p1: const Offset(4, 4), p2: const Offset(176, 4)),
    );
  });

  testWidgets('文本时钟暂停跨年、重复启动和中英格式', (t) async {
    var now = DateTime.utc(2024, 12, 31, 23, 59, 59);
    final ctl = OhosTextClockController();
    addTearDown(ctl.dispose);
    int calls = 0;
    Widget clock(String lang) => host(
      OhosTextClock(
        controller: ctl,
        timeZoneOffset: 0,
        locale: Locale(lang),
        clockSource: () => now,
        format: lang == 'zh' ? 'EEEE HH:mm' : 'aa hh:mm',
        onDateChange: (_) => calls++,
        builder: (c, tick, label) => Text('${tick.dateTime.year} $label'),
      ),
    );
    await t.pumpWidget(clock('en'));
    ctl.stop();
    now = DateTime.utc(2025);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('2024 PM 11:59'), findsOneWidget);
    ctl.start();
    ctl.start();
    await t.pump();
    expect(find.text('2025 AM 12:00'), findsOneWidget);
    expect(calls, 2);
    await t.pumpWidget(clock('zh'));
    expect(find.text('2025 星期三 00:00'), findsOneWidget);
  });
}
