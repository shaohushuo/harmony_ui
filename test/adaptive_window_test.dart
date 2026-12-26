import 'package:flutter/gestures.dart';
import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

void main() {
  testWidgets('同宽窗口按设备选菜单默认值，未配置或显式宽度仍走旧契约', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    Future<double> menu(
      OhosDeviceType? device, {
      double? width,
      double? minWidth,
      String label = 'A very long directory name that needs more space',
    }) async {
      final anchor = GlobalKey();
      final trigger = Center(
        child: SizedBox(key: anchor, width: 32, height: 32),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: device == null
              ? trigger
              : OhosDeviceScope(device: device, child: trigger),
        ),
      );
      showOhosMenu<int>(
        context: anchor.currentContext!,
        anchor: anchor,
        width: width,
        minWidth: minWidth,
        items: [OhosMenuItem(value: 1, label: label)],
      );
      await tester.pumpAndSettle();
      final result = tester.getSize(find.byType(PopupMenuItem<int>)).width;
      Navigator.pop(anchor.currentContext!);
      await tester.pumpAndSettle();
      return result;
    }

    expect(await menu(null), 224);
    expect(await menu(OhosDeviceType.phone), 224);
    expect(await menu(OhosDeviceType.pc), inInclusiveRange(225, 360));
    expect(await menu(OhosDeviceType.pc, width: 160), 160);
    expect(await menu(OhosDeviceType.pc, label: 'A'), 224);
    expect(await menu(OhosDeviceType.pc, minWidth: 112, label: 'A'), 112);
    expect(await menu(OhosDeviceType.pc, minWidth: 1, label: 'A'), 64);
    expect(await menu(OhosDeviceType.phone, minWidth: 160, label: 'A'), 160);
  });

  test('窗口五档与原三档栅格并存，高宽比边界进入后一档', () {
    for (final (w, role, columns) in [
      (319, OhosWidthClass.xs, 4),
      (320, OhosWidthClass.sm, 4),
      (599, OhosWidthClass.sm, 4),
      (600, OhosWidthClass.md, 8),
      (839, OhosWidthClass.md, 8),
      (840, OhosWidthClass.lg, 12),
      (1439, OhosWidthClass.lg, 12),
      (1440, OhosWidthClass.xl, 12),
    ]) {
      final window = OhosWindowMetrics(Size(w.toDouble(), 700));
      expect(window.widthClass, role);
      expect(window.grid.columns, columns);
    }
    expect(
      OhosWindowMetrics(const Size(1000, 799)).aspect,
      OhosWindowAspect.landscape,
    );
    expect(
      OhosWindowMetrics(const Size(1000, 800)).aspect,
      OhosWindowAspect.square,
    );
    expect(
      OhosWindowMetrics(const Size(1000, 1199)).aspect,
      OhosWindowAspect.square,
    );
    expect(
      OhosWindowMetrics(const Size(1000, 1200)).aspect,
      OhosWindowAspect.portrait,
    );
    expect(OhosWindowMetrics(Size.zero).aspect, isNull);
    expect(OhosWindowMetrics(Size.infinite).size, Size.zero);
  });

  testWidgets('按局部约束收起分栏，隐藏子树不抢焦点，原编辑状态跨宽度存活', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 800);
    addTearDown(tester.view.reset);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Future<void> layout(
      double width, {
      bool detail = true,
      OhosDeviceType device = OhosDeviceType.pc,
      bool rtl = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: OhosDeviceScope(
                device: device,
                child: SizedBox(
                  width: width,
                  child: OhosAdaptivePanes(
                    navigation: const Text('分类'),
                    list: const Text('列表'),
                    detail: TextField(focusNode: focus),
                    showDetail: detail,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await layout(1200);
    expect(find.text('分类'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'draft');
    final editor = tester.state<EditableTextState>(find.byType(EditableText));
    editor.widget.controller.selection = const TextSelection.collapsed(
      offset: 2,
    );
    for (final w in [840, 480, 1200, 882, 881, 641, 640, 320]) {
      await layout(w.toDouble());
      expect(find.text('分类'), w >= 882 ? findsOneWidget : findsNothing);
      expect(find.text('列表'), w >= 641 ? findsOneWidget : findsNothing);
      expect(tester.state(find.byType(EditableText)), same(editor));
      expect(focus.hasFocus, isTrue);
      expect(editor.widget.controller.selection.baseOffset, 2);
    }
    await layout(320, detail: false);
    expect(find.byType(TextField), findsNothing);
    expect(focus.canRequestFocus, isFalse);
    await layout(1200, device: OhosDeviceType.phone, rtl: true);
    expect(find.text('分类'), findsNothing);
    expect(
      tester.getCenter(find.text('列表')).dx,
      greaterThan(tester.getCenter(find.byType(TextField)).dx),
    );
    expect(find.text('draft'), findsOneWidget);
  });

  testWidgets('热区不侵入相邻项，图形保持 24，电脑按宿主标定预留触摸空间', (tester) async {
    final taps = <int>[];
    final choices = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OhosRadio(value: false, onChanged: (_) => taps.add(1)),
        OhosCheckbox(value: false, onChanged: (_) => taps.add(2)),
        const OhosCheckbox(value: false),
      ],
    );
    Future<void> show(
      OhosDeviceType? device, {
      bool touch = true,
      double? scale,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: device == null
                ? choices
                : OhosDeviceScope(
                    device: device,
                    supportsTouch: touch,
                    logicalPixelsPerMillimeter: scale,
                    child: choices,
                  ),
          ),
        ),
      );
    }

    final radio = find.byType(OhosRadio);
    final check = find.byType(OhosCheckbox);
    await show(null);
    expect(tester.getSize(radio), const Size.square(24));
    await show(OhosDeviceType.phone);
    expect(tester.getSize(radio), const Size.square(52));
    expect(tester.getSize(check.first), const Size.square(48));
    expect(
      tester.getSize(find.byType(AnimatedContainer).first),
      const Size.square(24),
    );
    for (final finder in [radio, check.first, check.last]) {
      await tester.tapAt(tester.getTopLeft(finder) + const Offset(2, 2));
    }
    expect(taps, [1, 2]);
    await show(OhosDeviceType.pc);
    expect(tester.getSize(radio).width, 40);
    await show(OhosDeviceType.pc, scale: 8);
    expect(tester.getSize(radio).width, 56);
    await show(OhosDeviceType.pc, scale: 8, touch: false);
    expect(tester.getSize(check.first).width, 40);
  });

  testWidgets('同一控件触控清除悬停，指针移动恢复，键盘接管可见墨色焦点', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    final target = OhosPressFeedback(
      focusNode: node,
      onTap: () {},
      child: const SizedBox.square(dimension: 60),
    );
    Future<void> show(OhosThemeData theme) => tester.pumpWidget(
      MaterialApp(
        home: OhosTheme(
          data: theme,
          child: OhosDeviceScope(
            device: OhosDeviceType.pc,
            child: Center(child: target),
          ),
        ),
      ),
    );
    await show(OhosThemeData.light());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    final button = find.byType(OhosPressFeedback);
    final point = tester.getCenter(button);
    double hover() => tester
        .widget<AnimatedOpacity>(
          find.descendant(of: button, matching: find.byType(AnimatedOpacity)),
        )
        .opacity;
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(point);
    await tester.pumpAndSettle();
    expect(hover(), 1);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(hover(), 0);
    await mouse.moveTo(point + const Offset(1, 0));
    await tester.pumpAndSettle();
    expect(hover(), 1);
    for (final b in Brightness.values) {
      await show(OhosThemeData.ink(brightness: b));
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: button,
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter != null,
          ),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('次键、Shift+F10 和菜单键调用同一行命令，点击及 Enter 各触发一次', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    final requests = <Offset?>[];
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: OhosListTile(
            title: const Text('材料'),
            focusNode: node,
            onTap: () => taps++,
            onContextMenu: requests.add,
          ),
        ),
      ),
    );
    final target = find.text('材料');
    await tester.tap(
      target,
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(requests, [tester.getCenter(target)]);
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    expect(requests, [tester.getCenter(target), null, null]);
    expect(taps, 0);
    await tester.tap(target);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 2);
  });

  testWidgets('仅电脑普通圆角按钮应用 8vp 圆角和 40vp 高度，显式尺寸优先', (tester) async {
    Future<void> check(
      OhosDeviceType device,
      double radius,
      double height, {
      Size? min,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: OhosDeviceScope(
            device: device,
            child: Center(
              child: OhosButton(
                shape: OhosButtonShape.rounded,
                minSize: min,
                onPressed: () {},
                child: const Text('OK'),
              ),
            ),
          ),
        ),
      );
      final feedback = find.byType(OhosPressFeedback);
      expect(
        tester.widget<OhosPressFeedback>(feedback).borderRadius,
        BorderRadius.circular(radius),
      );
      expect(tester.getSize(feedback).height, height);
    }

    await check(OhosDeviceType.phone, 20, 36);
    await check(OhosDeviceType.pc, 8, 40);
    await check(OhosDeviceType.pc, 8, 52, min: const Size(100, 52));
  });

  testWidgets('仅显式双击处理器区分预览和打开，双击不额外触发单击', (tester) async {
    var single = 0;
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: OhosListTile(
            title: const Text('资料'),
            onTap: () => single++,
            onDoubleTap: () => opened++,
          ),
        ),
      ),
    );
    final row = find.text('资料');
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 400));
    expect((single, opened), (0, 1));
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 400));
    expect((single, opened), (1, 1));
  });
}
