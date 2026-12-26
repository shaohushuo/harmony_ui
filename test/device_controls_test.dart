import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget _app(
  Widget child, {
  OhosDeviceType device = OhosDeviceType.pc,
  OhosThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  home: Scaffold(
    body: OhosTheme(
      data: theme ?? OhosThemeData.light(),
      child: OhosDeviceScope(
        device: device,
        child: Directionality(
          textDirection: direction,
          child: Center(child: child),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('同一主题在切换设备时重算默认字阶，保留自定义字体与显式字阶', (tester) async {
    for (final data in [
      OhosThemeData.light(fontFamily: 'Demo'),
      OhosThemeData.dark(),
      OhosThemeData.ink(),
      OhosThemeData.ink(brightness: Brightness.dark),
    ]) {
      late OhosTypography type;
      final probe = Builder(
        builder: (context) {
          type = OhosTheme.of(context).typography;
          return const SizedBox.shrink();
        },
      );
      for (final device in [
        OhosDeviceType.phone,
        OhosDeviceType.pc,
        OhosDeviceType.phone,
      ]) {
        await tester.pumpWidget(_app(probe, theme: data, device: device));
        expect(type.bodyLarge!.fontSize, device == OhosDeviceType.pc ? 14 : 16);
        expect(type.bodyLarge!.color, data.typography.bodyLarge!.color);
        expect(type.fontFamily, data.typography.fontFamily);
      }
      const custom = OhosTypography(bodyLarge: TextStyle(fontSize: 28));
      await tester.pumpWidget(
        _app(probe, theme: data.copyWith(typography: custom)),
      );
      expect(type, same(custom));
    }
  });
  testWidgets('操作块按设备改变圆角，Delete 仅关闭，Enter 仅激活', (tester) async {
    int pressed = 0, closed = 0;
    final chip = OhosChip(
      label: const Text('A'),
      onPressed: () => pressed++,
      allowClose: true,
      onClose: () => closed++,
    );
    for (final device in OhosDeviceType.values) {
      await tester.pumpWidget(_app(chip, device: device));
      expect(
        tester
            .widget<OhosPressFeedback>(find.byType(OhosPressFeedback).first)
            .borderRadius,
        BorderRadius.circular(device == OhosDeviceType.pc ? 8 : 18),
      );
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    expect((pressed, closed), (0, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect((pressed, closed), (1, 1));
  });
  testWidgets('评分条按步进调节，RTL 水平方向反转，展示态不响应', (tester) async {
    for (final direction in TextDirection.values) {
      final values = <double>[];
      await tester.pumpWidget(
        _app(
          OhosRatingBar(value: 3, onChanged: values.add),
          direction: direction,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final key in [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ]) {
        await tester.sendKeyEvent(key);
      }
      expect(values, [direction == TextDirection.ltr ? 3.5 : 2.5, 3.5, 0, 5]);
      await tester.pumpWidget(
        _app(OhosRatingBar(value: 3, indicator: true, onChanged: values.add)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(values, hasLength(4));
    }
  });

  testWidgets('索引条按原始字母定位，导航点反向翻页', (tester) async {
    final letters = <String>[];
    final done = <String>[];
    final pages = <int>[];
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OhosAlphabetIndexer(
              indexer: const ['A', 'B', 'C', 'D'],
              onSelected: letters.add,
              onSelectEnd: done.add,
            ),
            OhosPageIndicator(count: 5, currentIndex: 2, onSelected: pages.add),
          ],
        ),
        direction: TextDirection.rtl,
      ),
    );
    for (final key in [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.end,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.arrowRight,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    expect(letters, ['B', 'D']);
    expect(done, letters);
    expect(pages, [1]);
  });
  testWidgets('图案锁键盘输入可撤销、去重，提交一次', (tester) async {
    final completed = <List<int>>[];
    await tester.pumpWidget(_app(OhosPatternLock(onCompleted: completed.add)));
    for (final key in [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.enter,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    expect(completed, [
      [1, 4],
    ]);
  });
  testWidgets('搜索框 Esc 复用取消动作，普通失焦保留输入', (tester) async {
    int cancelled = 0;
    final input = TextEditingController(text: 'a');
    addTearDown(input.dispose);
    await tester.pumpWidget(
      _app(
        OhosSearchBar(
          controller: input,
          autofocus: true,
          onCancel: () => cancelled++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect((input.text, cancelled), ('', 1));
    input.text = 'b';
    await tester.pumpWidget(
      _app(OhosSearchBar(controller: input, autofocus: true)),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(input.text, 'b');
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      false,
    );
  });
  testWidgets('局部 PC 的交互气泡继承端和主题，Esc 关闭', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(_app(SizedBox.square(key: key, dimension: 30)));
    final done = showOhosPopup(
      context: key.currentContext!,
      content: '',
      targetKey: key,
      contentBuilder: (context, dismiss) =>
          Text(OhosDeviceScope.deviceOf(context).toString()),
    );
    await tester.pumpAndSettle();
    expect(find.text('OhosDeviceType.pc'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('OhosDeviceType.pc'), findsNothing);
    await done;
  });

  for (final device in OhosDeviceType.values) {
    testWidgets('非循环滚轮按键、滚动、首尾边界 $device', (tester) async {
      final reports = <int>[];
      final key = GlobalKey<OhosWheelPickerState>();
      await tester.pumpWidget(
        _app(
          OhosWheelPicker(
            key: key,
            columns: const [
              OhosPickerColumn(
                labels: ['A', 'B', 'C', 'D'],
                initialIndex: 1,
                loop: false,
              ),
            ],
            onChanged: (_, index) => reports.add(index),
          ),
          device: device,
        ),
      );
      key.currentState!.animateTo(0, 2);
      await tester.pumpAndSettle();
      expect(reports.last, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(reports.last, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(reports, [2, 3]);
      await tester.drag(find.byType(ListWheelScrollView), const Offset(0, 80));
      await tester.pumpAndSettle();
      expect(key.currentState!.indexes.single, lessThan(3));
      expect(key.currentState!.indexes.single, reports.last);
    });
    testWidgets('开关热区与绘制大小独立，键盘和边缘触摸各提交一次 $device', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        _app(OhosSwitch(value: false, onChanged: changes.add), device: device),
      );
      final rect = tester.getRect(find.byType(OhosSwitch));
      expect(rect.height, device == OhosDeviceType.phone ? 48 : 40);
      await tester.tapAt(rect.topCenter + const Offset(0, 2));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(changes, [true, true]);
      await tester.pumpWidget(
        _app(
          const SizedBox(height: 30, child: OhosSwitch(value: true)),
          device: device,
        ),
      );
      final track = find.descendant(
        of: find.byType(OhosSwitch),
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getSize(track.first).height, 30);
    });
  }
  testWidgets('日历 PageDown 与 PageUp 在日期限制内翻月，不自动提交', (tester) async {
    final changes = <DateTime>[];
    await tester.pumpWidget(
      _app(
        OhosCalendarPicker(
          value: DateTime(2024, 1, 31),
          start: DateTime(2024),
          end: DateTime(2024, 2, 29),
          onChanged: changes.add,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.pageDown,
      LogicalKeyboardKey.pageDown,
      LogicalKeyboardKey.pageUp,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(
        find.text(
          key == LogicalKeyboardKey.pageDown ? 'February 2024' : 'January 2024',
        ),
        findsOneWidget,
      );
    }
    expect(changes, isEmpty);
  });

  testWidgets('局部回退不会改变兄弟控件的设备与触控占位', (tester) async {
    const control = OhosCheckbox(value: true);
    await tester.pumpWidget(
      _app(
        const Row(
          children: [
            control,
            OhosDeviceScope(
              device: OhosDeviceType.pc,
              enabled: false,
              child: control,
            ),
          ],
        ),
      ),
    );
    final list = find.byType(OhosCheckbox);
    expect(tester.getSize(list.first).width, 40);
    expect(tester.getSize(list.last).width, 24);
    expect(OhosDeviceScope.deviceOf(tester.element(list.last)), isNull);
  });
  testWidgets('PC 勾选组以最近点击为起点，Shift 连选跳过禁用项，Ctrl+A 只选可操作项', (tester) async {
    final c = OhosCheckboxGroupController(
      allNames: const ['A', 'B', 'C', 'D', 'E'],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(
        OhosCheckboxGroupScope(
          controller: c,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final name in c.allNames)
                OhosCheckboxGroupTile(
                  name: name,
                  title: name,
                  enabled: name != 'C',
                ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('E'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(c.result.names, ['B', 'D', 'E']);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(c.result.names, ['A', 'B', 'D', 'E']);
  });

  testWidgets('PC 正文可选择，保留上层选区和显式禁选，按钮标签不抢焦点', (tester) async {
    const body = OhosText('select or copy this text');
    for (final device in OhosDeviceType.values) {
      await tester.pumpWidget(_app(body, device: device));
      expect(
        find.byType(SelectionArea),
        device == OhosDeviceType.pc ? findsOneWidget : findsNothing,
      );
    }
    await tester.pumpWidget(_app(const SelectionArea(child: body)));
    expect(find.byType(SelectionArea), findsOneWidget);
    await tester.pumpWidget(
      _app(const SelectionContainer.disabled(child: body)),
    );
    expect(find.byType(SelectionArea), findsNothing);
    await tester.pumpWidget(_app(OhosButton(onPressed: () {}, child: body)));
    expect(find.byType(SelectionArea), findsNothing);
  });
  testWidgets('PC 子页签方向键移焦，回车选择和 Delete 关闭独立', (tester) async {
    final selected = <int>[];
    final closed = <int>[];
    await tester.pumpWidget(
      _app(
        OhosChipGroup(
          selectedIndex: 0,
          onSelected: selected.add,
          items: [
            for (int i = 0; i < 3; i++)
              OhosChipItem(
                label: Text('Tab $i'),
                allowClose: true,
                onClose: () => closed.add(i),
              ),
          ],
        ),
      ),
    );
    for (final key in [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.delete,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(selected, [1]);
    expect(closed, [1]);
  });

  testWidgets('PC 正文尊重已有点击与长按手势', (tester) async {
    var taps = 0, holds = 0;
    await tester.pumpWidget(
      _app(
        GestureDetector(
          onTap: () => taps++,
          onLongPress: () => holds++,
          child: const OhosText('Selectable only when no gesture competes'),
        ),
      ),
    );
    final text = find.byType(OhosText);
    await tester.tap(text);
    await tester.longPress(text);
    expect((taps, holds), (1, 1));
    expect(find.byType(SelectionArea), findsNothing);
  });
}
