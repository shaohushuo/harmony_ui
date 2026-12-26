import 'package:flutter/gestures.dart';
import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget screen(Widget child, {OhosThemeData? theme}) => OhosVisionScope(
  child: OhosTheme(
    data: theme ?? OhosThemeData.light(),
    child: MaterialApp(home: OhosScaffold(body: child)),
  ),
);

bool focused(WidgetTester t, String text) =>
    Focus.of(t.element(find.text(text))).hasFocus;

void main() {
  testWidgets('默认走焦，跳过禁用，按方向不提交，确认键只提交一次', (t) async {
    var taps = 0;
    await t.pumpWidget(
      screen(
        Column(
          children: [
            Row(
              children: [
                OhosButton(onPressed: () => taps++, child: const Text('A')),
                const OhosButton(onPressed: null, child: Text('off')),
                OhosButton(onPressed: () => taps += 10, child: const Text('B')),
              ],
            ),
            OhosButton(onPressed: () => taps += 100, child: const Text('C')),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(focused(t, 'A'), isTrue);
    expect(t.getTopLeft(find.byType(OhosButton).first), const Offset(56, 27));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(focused(t, 'B'), isTrue);
    expect(taps, 0);
    await t.sendKeyDownEvent(
      LogicalKeyboardKey.select,
      physicalKey: PhysicalKeyboardKey.select,
    );
    await t.sendKeyRepeatEvent(
      LogicalKeyboardKey.select,
      physicalKey: PhysicalKeyboardKey.select,
    );
    await t.sendKeyUpEvent(
      LogicalKeyboardKey.select,
      physicalKey: PhysicalKeyboardKey.select,
    );
    await t.pumpAndSettle();
    expect(taps, 10);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(focused(t, 'C'), isTrue);
    const raw = LogicalKeyboardKey(0x019000007e0);
    // WidgetTester.sendKeyEvent maps through Android's code table. Use
    // the engine's message dispatcher for a key absent from that table.
    // ignore: deprecated_member_use
    ServicesBinding.instance.keyEventManager.keyMessageHandler!(
      // ignore: deprecated_member_use
      const KeyMessage([
        KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.select,
          logicalKey: raw,
          timeStamp: Duration.zero,
        ),
      ], null),
    );
    await t.pump();
    expect(taps, 110);
  });

  Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(
      key,
      physicalKey: key == LogicalKeyboardKey.goBack
          ? PhysicalKeyboardKey.escape
          : null,
    );
    await t.pumpAndSettle();
  }

  for (final theme in [
    OhosThemeData.light(),
    OhosThemeData.dark(),
    OhosThemeData.ink(),
    OhosThemeData.ink(brightness: Brightness.dark),
  ]) {
    final name =
        '${theme.brightness.name} ${theme.usesOutlines ? "ink" : "color"}';
    testWidgets('指向切换与焦点恢复 $name', (t) async {
      var calls = 0;
      await t.pumpWidget(
        screen(
          Row(
            children: [
              OhosButton(onPressed: () => calls++, child: const Text('left')),
              OhosButton(
                onPressed: () => calls += 10,
                child: const Text('right'),
              ),
            ],
          ),
          theme: theme,
        ),
      );
      await t.pumpAndSettle();
      expect(focused(t, 'left'), isTrue);
      final pointer = await t.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(t.getCenter(find.text('right')));
      await t.pumpAndSettle();
      expect(focused(t, 'right'), isTrue);
      expect(calls, 0);
      await key(t, LogicalKeyboardKey.arrowLeft);
      expect(focused(t, 'left'), isTrue);
      expect(calls, 0);
      await key(t, LogicalKeyboardKey.enter);
      expect(calls, 1);
      await t.tap(find.text('right'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(calls, 11);
    });
    testWidgets('对话框隔离、返回和菜单焦点恢复 $name', (t) async {
      final trigger = GlobalKey();
      int? pick;
      await t.pumpWidget(
        screen(
          Column(
            children: [
              OhosButton(onPressed: () {}, child: const Text('skip')),
              OhosButton(
                key: trigger,
                onPressed: () {
                  final c = trigger.currentContext!;
                  showOhosDialog<void>(
                    context: c,
                    title: 'Title',
                    content: 'Body',
                    actions: [
                      OhosDialogAction(
                        label: 'leave',
                        onPressed: () => Navigator.pop(c),
                      ),
                      OhosDialogAction(
                        label: 'ok',
                        onPressed: () => Navigator.pop(c),
                      ),
                    ],
                  );
                },
                child: const Text('open'),
              ),
              OhosListTile(
                title: const Text('item'),
                onTap: () {},
                onContextMenu: (_) async {
                  pick = await showOhosMenu<int>(
                    context: trigger.currentContext!,
                    anchor: trigger,
                    items: const [
                      OhosMenuItem(value: 1, label: 'one'),
                      OhosMenuItem(value: 2, label: 'two'),
                    ],
                  );
                },
              ),
            ],
          ),
          theme: theme,
        ),
      );
      await t.pumpAndSettle();
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.enter);
      expect(find.text('Title'), findsOneWidget);
      expect(focused(t, 'leave'), isTrue);
      final horizontal =
          t.getCenter(find.text('ok')).dy == t.getCenter(find.text('leave')).dy;
      await key(
        t,
        horizontal
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowDown,
      );
      expect(focused(t, 'ok'), isTrue);
      await key(t, LogicalKeyboardKey.goBack);
      expect(find.text('Title'), findsNothing);
      expect(focused(t, 'open'), isTrue);
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.contextMenu);
      expect(find.text('one'), findsOneWidget);
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.enter);
      expect(pick, 2);
      expect(focused(t, 'item'), isTrue);
    });
  }

  testWidgets('连续滚动、追加数据与移除当前焦点后仍有落点', (t) async {
    final items = List.generate(18, (i) => i);
    late StateSetter rebuild;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      screen(
        StatefulBuilder(
          builder: (_, set) {
            rebuild = set;
            return ListView.builder(
              controller: scroll,
              itemExtent: 72,
              itemCount: items.length,
              itemBuilder: (_, i) => OhosListTile(
                key: ValueKey(items[i]),
                title: Text('row ${items[i]}'),
                onTap: () {},
              ),
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(focused(t, 'row 0'), isTrue);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    for (var i = 0; i < 12; i++) {
      await t.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    expect(scroll.offset, greaterThan(0));
    expect(focused(t, 'row 13'), isTrue);
    rebuild(() {
      items.remove(13);
      items.addAll([18, 19]);
    });
    await t.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
    final focus = FocusManager.instance.primaryFocus!;
    expect(focus.rect.center.dy, inInclusiveRange(27, 573));
    await key(t, LogicalKeyboardKey.arrowDown);
    expect(FocusManager.instance.primaryFocus, isNot(same(focus)));
  });

  testWidgets('滑动条和评分可调值并用垂直方向退出，单选需确认才改变', (t) async {
    double slider = 50;
    double stars = 2;
    var selected = 0;
    await t.pumpWidget(
      screen(
        StatefulBuilder(
          builder: (_, set) => Column(
            children: [
              OhosSlider(
                value: slider,
                divisions: 10,
                onChanged: (v) => set(() => slider = v),
              ),
              OhosRatingBar(
                value: stars,
                onChanged: (v) => set(() => stars = v),
              ),
              OhosRadioGroup(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < 2; i++)
                      OhosRadio(
                        value: selected == i,
                        onChanged: (_) => set(() => selected = i),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await key(t, LogicalKeyboardKey.arrowRight);
    expect(slider, 60);
    await key(t, LogicalKeyboardKey.arrowDown);
    await key(t, LogicalKeyboardKey.arrowRight);
    expect(stars, greaterThan(2));
    await key(t, LogicalKeyboardKey.arrowDown);
    await key(t, LogicalKeyboardKey.arrowLeft);
    await key(t, LogicalKeyboardKey.arrowRight);
    expect(selected, 0);
    await key(t, LogicalKeyboardKey.enter);
    expect(selected, 1);
  });

  testWidgets('输入框和搜索框只有确认后进入编辑，返回保留草稿和走焦', (t) async {
    await t.pumpWidget(
      screen(const Column(children: [OhosTextField(), OhosSearchBar()])),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      expect(t.testTextInput.isVisible, isFalse);
      await key(t, LogicalKeyboardKey.enter);
      expect(t.testTextInput.isVisible, isTrue);
      t.testTextInput.enterText('draft $i');
      await t.pump();
      await key(t, LogicalKeyboardKey.goBack);
      expect(t.testTextInput.isVisible, isFalse);
      expect(find.text('draft $i'), findsOneWidget);
      if (i == 0) await key(t, LogicalKeyboardKey.arrowDown);
    }
  });

  testWidgets('图案锁用确认选点、再次确认提交，返回清除当前输入', (t) async {
    final submits = <List<int>>[];
    await t.pumpWidget(
      screen(
        OhosPatternLock(size: 220, onCompleted: (v) => submits.add(List.of(v))),
      ),
    );
    await t.pumpAndSettle();
    await key(t, LogicalKeyboardKey.enter);
    await key(t, LogicalKeyboardKey.goBack);
    expect(submits, isEmpty);
    for (final k in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.enter,
    ]) {
      await key(t, k);
    }
    expect(submits.single, hasLength(3));
  });

  testWidgets('标定命中区、正文对比度、安全区取交集和重复嵌套', (t) async {
    final host = GlobalKey();
    final target = GlobalKey();
    var changes = 0;
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1280, 720);
    t.view.padding = const FakeViewPadding(left: 78, top: 8, bottom: 31);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      OhosVisionScope(
        logicalPixelsPerMillimeter: 2,
        child: OhosTheme(
          data: OhosThemeData.dark(),
          child: MaterialApp(
            home: OhosScaffold(
              body: OhosScaffold(
                body: Center(
                  key: host,
                  child: OhosCheckbox(
                    key: target,
                    value: false,
                    onChanged: (_) => changes++,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(host)), const Rect.fromLTRB(78, 27, 1224, 689));
    final box = t.getRect(find.byKey(target));
    expect(box.size, const Size.square(80));
    await t.tapAt(
      box.topLeft + const Offset(1, 1),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    expect(changes, 1);
    final theme = OhosTheme.of(host.currentContext!);
    for (final bg in [theme.cardColor, theme.backgroundColor]) {
      final ratio =
          (theme.textPrimaryColor.computeLuminance() + .05) /
          (bg.computeLuminance() + .05);
      expect(ratio, inInclusiveRange(11, 15.1));
    }
  });

  testWidgets('异步首屏加载后走焦，方向键在末端交给相邻控件', (t) async {
    final visible = ValueNotifier(false);
    addTearDown(visible.dispose);
    await t.pumpWidget(
      screen(
        ValueListenableBuilder(
          valueListenable: visible,
          builder: (_, v, _) => v
              ? Row(
                  children: [
                    OhosPageIndicator(
                      count: 3,
                      currentIndex: 2,
                      onSelected: (_) => fail('越界选择'),
                    ),
                    OhosButton(onPressed: () {}, child: const Text('next')),
                  ],
                )
              : const Text('wait'),
        ),
      ),
    );
    await t.pumpAndSettle();
    visible.value = true;
    await t.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
    await key(t, LogicalKeyboardKey.arrowRight);
    expect(focused(t, 'next'), isTrue);
  });

  testWidgets('有可操作行时滚动条不夺走列表方向键', (t) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var selected = -1;
    await t.pumpWidget(
      screen(
        OhosScrollbar(
          controller: controller,
          child: ListView.builder(
            controller: controller,
            itemCount: 20,
            itemExtent: 72,
            itemBuilder: (_, i) => OhosButton(
              onPressed: () => selected = i,
              child: Text('row $i'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(focused(t, 'row 0'), isTrue);
    await key(t, LogicalKeyboardKey.arrowDown);
    await key(t, LogicalKeyboardKey.enter);
    expect(selected, 1);
    expect(controller.offset, 0);
  });

  testWidgets('指向图案锁只预览，确认才选中光标所在的点', (t) async {
    final selected = <int>[];
    await t.pumpWidget(
      screen(
        Center(
          child: OhosPatternLock(
            size: 220,
            onDotConnect: selected.add,
            onCompleted: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final pointer = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(pointer.removePointer);
    await pointer.addPointer(location: Offset.zero);
    await pointer.moveTo(t.getCenter(find.byType(OhosPatternLock)));
    await t.pumpAndSettle();
    expect(selected, isEmpty);
    await key(t, LogicalKeyboardKey.enter);
    expect(selected, [4]);
    await key(t, LogicalKeyboardKey.goBack);
  });

  testWidgets('小窗长弹框先读标题，翻页进入按钮，再向上回读', (t) async {
    addTearDown(t.view.reset);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(480, 360);
    final trigger = GlobalKey();
    var submitted = false;
    await t.pumpWidget(
      screen(
        OhosButton(
          key: trigger,
          onPressed: () {
            showOhosDialog<void>(
              context: trigger.currentContext!,
              title: 'Title',
              contentWidget: const SizedBox(height: 630),
              actions: [
                OhosDialogAction(
                  label: 'OK',
                  onPressed: () => submitted = true,
                ),
              ],
            );
          },
          child: const Text('open'),
        ),
      ),
    );
    await t.pumpAndSettle();
    await key(t, LogicalKeyboardKey.enter);
    expect(t.getTopLeft(find.text('Title')).dy, greaterThan(22));
    for (var n = 0; n < 8 && !focused(t, 'OK'); n++) {
      await key(t, LogicalKeyboardKey.arrowDown);
    }
    expect(focused(t, 'OK'), isTrue);
    expect(submitted, isFalse);
    await key(t, LogicalKeyboardKey.arrowUp);
    expect(focused(t, 'OK'), isFalse);
    await key(t, LogicalKeyboardKey.enter);
    expect(focused(t, 'OK'), isTrue);
    expect(submitted, isFalse);
    await key(t, LogicalKeyboardKey.enter);
    expect(submitted, isTrue);
  });
}
