import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget host(Widget child, {OhosThemeData? theme}) => OhosTheme(
  data: theme ?? OhosThemeData.light(),
  child: MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);
void main() {
  testWidgets('勾选聚焦不改尺寸，取消按压和半选激活', (t) async {
    final calls = <bool>[];
    await t.pumpWidget(
      host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OhosCheckbox(
              value: false,
              shape: OhosCheckboxShape.roundedSquare,
              onChanged: calls.add,
            ),
            OhosCheckboxGroup(selectedCount: 1, total: 2, onChanged: calls.add),
          ],
        ),
      ),
    );
    final box = find.byType(OhosCheckbox);
    final before = t.getRect(box);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(t.getRect(box), before);
    final ring = find.descendant(of: box, matching: find.byType(CustomPaint));
    expect(t.getSize(ring).width, before.width + 6);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(calls, [true, true]);
    final g = await t.startGesture(before.center);
    await t.pump();
    final feedback = find.descendant(
      of: box,
      matching: find.byType(AnimatedOpacity),
    );
    expect(t.widget<AnimatedOpacity>(feedback).opacity, 1);
    await g.cancel();
    await t.pump();
    expect(t.widget<AnimatedOpacity>(feedback).opacity, 0);
    expect(calls, hasLength(2));
  });

  testWidgets('方向键只在组内选择可用项，选中后空格不重复提交', (t) async {
    int choice = 0;
    final calls = <int>[];
    await t.pumpWidget(
      host(
        StatefulBuilder(
          builder: (c, set) => OhosRadioGroup(
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  OhosRadio(
                    value: choice == i,
                    onChanged: i == 1
                        ? null
                        : (_) {
                            calls.add(i);
                            set(() => choice = i);
                          },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    for (final key in [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }
    expect(calls, [2, 3, 0]);
  });

  testWidgets('开关中间帧混色，取消后恢复原色', (t) async {
    await t.pumpWidget(
      host(
        OhosSwitch(
          value: false,
          size: const Size(100, 30),
          activeColor: Colors.blue,
          inactiveColor: Colors.black,
          onChanged: (_) {},
        ),
      ),
    );
    final bar = find.byType(OhosSwitch);
    Color? track() =>
        (t
                    .widget<AnimatedContainer>(
                      find.descendant(
                        of: bar,
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    final g = await t.startGesture(t.getCenter(bar) - const Offset(40, 0));
    await g.moveBy(const Offset(40, 0));
    await t.pump();
    expect(track(), Color.lerp(Colors.black, Colors.blue, .5));
    await g.cancel();
    await t.pumpAndSettle();
    expect(track(), Colors.black);
  });

  testWidgets('分段拖动只预览，取消不提交', (t) async {
    final changes = <int>[];
    await t.pumpWidget(
      host(
        OhosSegmentedButton<int>(
          segments: [
            for (int i = 0; i < 3; i++) OhosSegment(value: i, label: '项$i'),
          ],
          selected: 0,
          onSelected: changes.add,
        ),
      ),
    );
    for (final cancel in [true, false]) {
      final g = await t.startGesture(t.getCenter(find.text('项0')));
      await g.moveTo(t.getCenter(find.text('项2')));
      await t.pump();
      expect(find.byType(FractionallySizedBox), findsOneWidget);
      expect(changes, isEmpty);
      if (cancel) {
        await g.cancel();
      } else {
        await g.up();
      }
      await t.pumpAndSettle();
    }
    expect(changes, [2]);
  });

  testWidgets('评分 0.1 步进与反向布局', (t) async {
    final values = <double>[];
    await t.pumpWidget(
      host(
        Directionality(
          textDirection: TextDirection.rtl,
          child: OhosRatingBar(
            value: 2.3,
            stepSize: 0.1,
            onChanged: values.add,
          ),
        ),
      ),
    );
    final bar = find.byType(OhosRatingBar);
    final semantics = t.widget<Semantics>(
      find.descendant(of: bar, matching: find.byType(Semantics)).first,
    );
    semantics.properties.onIncrease!();
    semantics.properties.onDecrease!();
    await t.tapAt(t.getRect(bar).centerRight - const Offset(4, 0));
    expect(values, [2.4, 2.2, 0.2]);
  });

  testWidgets('紧凑下拉在搜索框旁省空间并可选长项', (t) async {
    int? result;
    await t.pumpWidget(
      host(
        OhosSelect<int>(
          compact: true,
          options: [
            const OhosSelectOption(value: 1, label: '年'),
            OhosSelectOption(value: 2, label: '第二项' * 12),
          ],
          value: 1,
          onChanged: (i) => result = i,
        ),
      ),
    );
    expect(t.getSize(find.byType(OhosSelect<int>)).width, lessThan(110));
    await t.tap(find.text('年'));
    await t.pumpAndSettle();
    await t.tap(find.text('第二项' * 12));
    await t.pumpAndSettle();
    expect(result, 2);
  });

  testWidgets('灰页内白卡不误画同色线，内联首焦全选', (t) async {
    final theme = OhosThemeData.light();
    for (final color in [theme.backgroundColor, theme.cardColor]) {
      await t.pumpWidget(
        host(
          ColoredBox(
            color: color,
            child: OhosTextField(
              key: ValueKey(color),
              variant: OhosTextFieldVariant.filled,
            ),
          ),
        ),
      );
      final border = t
          .widget<TextField>(find.byType(TextField))
          .decoration!
          .enabledBorder!;
      expect(border.borderSide.color.a > 0, color == theme.backgroundColor);
    }
    await t.pumpWidget(
      host(
        const OhosTextField(
          initialValue: '测试',
          variant: OhosTextFieldVariant.inline,
        ),
      ),
    );
    await t.tap(find.byType(TextField));
    await t.pump();
    final field = t.widget<TextField>(find.byType(TextField));
    expect(
      field.controller!.selection,
      const TextSelection(baseOffset: 0, extentOffset: 2),
    );
    expect(field.cursorColor, theme.highlightColor);
  });

  testWidgets('半模态拖标题升档，正文滚动不会收起', (t) async {
    await t.pumpWidget(host(const Text('打开')));
    showOhosBottomSheet(
      context: t.element(find.text('打开')),
      title: '档位',
      type: OhosSheetType.bottom,
      detents: const [OhosSheetDetent.value(250), OhosSheetDetent.value(450)],
      content: const SizedBox(height: 900, child: Text('滚动内容')),
    );
    await t.pumpAndSettle();
    final title = find.text('档位');
    final y = t.getTopLeft(title).dy;
    await t.drag(title, const Offset(0, -170));
    await t.pumpAndSettle();
    expect(t.getTopLeft(title).dy, closeTo(y - 200, 1));
    final top = t.getTopLeft(find.text('滚动内容')).dy;
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -80));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('滚动内容')).dy, lessThan(top));
    expect(t.getTopLeft(title).dy, closeTo(y - 200, 1));
  });

  testWidgets('选择弹窗返回下标，加载弹窗展示并能主动关闭', (t) async {
    await t.pumpWidget(host(const Text('打开')));
    final c = t.element(find.text('打开'));
    final result = showOhosSelectionDialog(
      context: c,
      title: '选择',
      options: ['本地', '云端'],
      selectedIndex: 0,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('云端'));
    await t.pumpAndSettle();
    expect(await result, 1);
    showOhosLoadingDialog(context: c, message: '下载中');
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(OhosLoadingIndicator), findsOneWidget);
    Navigator.of(c).pop();
    await t.pumpAndSettle();
    expect(find.text('下载中'), findsNothing);
  });

  testWidgets('右侧子菜单翻向，返回保留父层，选择仅返回叶子', (t) async {
    await t.pumpWidget(host(const Text('菜单入口')));
    final result = showOhosMenu<int>(
      context: t.element(find.text('菜单入口')),
      position: const RelativeRect.fromLTRB(550, 100, 20, 500),
      items: const [
        OhosMenuItem(
          label: '编辑',
          value: 0,
          children: [OhosMenuItem(label: '复制', value: 7)],
        ),
      ],
    );
    await t.pumpAndSettle();
    for (int i = 0; i < 2; i++) {
      await t.tap(find.text('编辑'));
      await t.pumpAndSettle();
      expect(
        t.getCenter(find.text('复制')).dx,
        lessThan(t.getCenter(find.text('编辑')).dx),
      );
      if (i == 0) {
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
    }
    await t.tap(find.text('复制'));
    await t.pumpAndSettle();
    expect(await result, 7);
    expect(find.text('编辑'), findsNothing);
  });

  testWidgets('交互气泡可点，重复关闭与超时不会误删下个浮层', (t) async {
    final key = GlobalKey();
    int calls = 0;
    await t.pumpWidget(host(Text('按钮', key: key)));
    final closed = showOhosPopup(
      context: key.currentContext!,
      targetKey: key,
      content: '提示',
      contentBuilder: (c, dismiss) => TextButton(
        onPressed: () {
          calls++;
          dismiss();
          dismiss();
        },
        child: const Text('知道了'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('知道了'));
    await t.pumpAndSettle();
    await closed;
    expect(calls, 1);
    expect(find.text('知道了'), findsNothing);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('即时操作常驻与撤销共存，定时条滚动消失', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      host(
        ListView(controller: scroll, children: const [SizedBox(height: 1400)]),
      ),
    );
    final c = t.element(find.byType(ListView));
    int called = 0;
    showOhosSnackBar(
      c,
      message: '已删除',
      duration: Duration.zero,
      actionLabel: '撤销',
      showActionArrow: true,
      onAction: () => called++,
      dismissOnScroll: scroll,
    );
    await t.pumpAndSettle();
    scroll.jumpTo(100);
    await t.pump();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await t.tap(find.text('撤销'));
    await t.pumpAndSettle();
    expect(called, 1);
    showOhosSnackBar(c, message: '已保存', dismissOnScroll: scroll);
    await t.pumpAndSettle();
    expect(
      t.widget<SnackBar>(find.byType(SnackBar)).duration,
      const Duration(seconds: 5),
    );
    scroll.jumpTo(0);
    await t.pumpAndSettle();
    expect(find.text('已保存'), findsNothing);
  });

  testWidgets('选择菜单可显示文字并触发扩展命令', (t) async {
    int count = 0;
    await t.pumpWidget(
      host(
        OhosSelectionToolbar.anchored(
          showLabels: true,
          anchorAbove: const Offset(140, 240),
          anchorBelow: const Offset(140, 280),
          items: [
            OhosSelectionMenuItem(
              id: 'translate',
              label: '翻译',
              icon: Icons.translate,
              onSelected: () => count++,
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('翻译'));
    expect(count, 1);
  });

  testWidgets('大标题 138 到 56，回顶恢复，半模态保留 8vp', (t) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    for (final mode in [OhosTitleMode.free, OhosTitleMode.modal]) {
      await t.pumpWidget(
        host(
          CustomScrollView(
            controller: c,
            slivers: [
              OhosSliverAppBar(title: '设置', subtitle: '设备', mode: mode),
              const SliverToBoxAdapter(child: SizedBox(height: 1500)),
            ],
          ),
        ),
      );
      double h() => t
          .getSize(
            find
                .descendant(
                  of: find.byType(OhosSliverAppBar),
                  matching: find.byType(ColoredBox),
                )
                .first,
          )
          .height;
      expect(h(), mode == OhosTitleMode.free ? 138 : 80);
      if (mode == OhosTitleMode.free) {
        c.jumpTo(41);
        await t.pump();
        expect(h(), 97);
        c.jumpTo(120);
        await t.pump();
        expect(h(), 56);
        c.jumpTo(0);
        await t.pump();
        expect(h(), 138);
      }
    }
  });

  testWidgets('导航点可点击，超长折叠限制为六个且不触发', (t) async {
    final calls = <int>[];
    for (final n in [3, 24]) {
      await t.pumpWidget(
        host(
          OhosPageIndicator(
            count: n,
            currentIndex: 0,
            maxDisplayCount: 6,
            onSelected: calls.add,
          ),
        ),
      );
      final dots = find.byType(OhosPageIndicator);
      expect(
        find.descendant(of: dots, matching: find.byType(AnimatedScale)),
        findsNWidgets(n == 3 ? 3 : 6),
      );
      await t.tapAt(t.getRect(dots).centerRight - const Offset(2, 0));
      await t.pumpAndSettle();
    }
    expect(calls, [2]);
  });

  testWidgets('短边图案锁逐点反馈，取消不提交', (t) async {
    final dots = <int>[];
    final results = <List<int>>[];
    await t.pumpWidget(
      host(
        SizedBox.square(
          dimension: 160,
          child: OhosPatternLock(
            onCompleted: results.add,
            onDotConnect: dots.add,
          ),
        ),
      ),
    );
    final start =
        t.getTopLeft(find.byType(OhosPatternLock)) + const Offset(40, 40);
    final g = await t.startGesture(start);
    await t.pump();
    await g.moveTo(start + const Offset(40, 0));
    await t.pump();
    await g.moveTo(start);
    await t.pump(const Duration(milliseconds: 40));
    expect(dots, [0, 1]);
    await g.cancel();
    await t.pumpAndSettle();
    expect(results, isEmpty);
  });

  testWidgets('数据面板开放环两端圆帽，单点、零值、满环和超额边界', (t) async {
    Future<Finder> draw(List<double> values) async {
      await t.pumpWidget(
        host(
          SizedBox.square(
            dimension: 180,
            child: OhosDataPanel(values: values, max: 100, closeEffect: true),
          ),
        ),
      );
      return find
          .descendant(
            of: find.byType(OhosDataPanel),
            matching: find.byType(CustomPaint),
          )
          .first;
    }

    expect(
      await draw([0, 30, 0, 20, 0]),
      paints
        ..circle()
        ..circle(),
    );
    expect(await draw([.01]), paints..circle());
    for (final values in <List<double>>[
      [0],
      [70, 30],
      [80, 50],
    ]) {
      expect(await draw(values), isNot(paints..circle()));
    }
  });

  testWidgets('方码非就绪态不编码旧载荷，仅过期能刷新', (t) async {
    int n = 0;
    for (final state in [
      OhosQrCodeState.expired,
      OhosQrCodeState.loading,
      OhosQrCodeState.unavailable,
      OhosQrCodeState.ready,
    ]) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 140,
            height: 100,
            child: OhosQrCode(
              data: state == OhosQrCodeState.ready ? 'harmony_ui' : 'a' * 6000,
              state: state,
              onRefresh: () => n++,
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 80));
      expect(
        find.byType(OhosLoadingIndicator),
        state == OhosQrCodeState.loading ? findsOneWidget : findsNothing,
      );
      await t.tapAt(t.getCenter(find.byType(OhosQrCode)));
      await t.pump();
      expect(n, 1);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('连续方格、透明度、色值往返与宿主取色取消', (t) async {
    final colors = <Color>[];
    Color? picked;
    await t.pumpWidget(
      host(
        SizedBox(
          width: 280,
          child: OhosColorPicker(
            colors: const [Colors.red, Colors.green],
            selectedColor: const Color(0x80000000),
            onChanged: colors.add,
            gridColumns: 4,
            showEditor: true,
            onPickColor: () async => picked,
          ),
        ),
      ),
    );
    final field = find.byType(EditableText);
    Future<void> submit(String text) async {
      await t.enterText(field, text);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
    }

    await submit('xyz');
    expect(colors, isEmpty);
    await submit('#123456');
    expect(colors.last.toARGB32(), 0x80123456);
    await submit('ff123456');
    expect(colors.last.toARGB32(), 0xff123456);
    await t.tap(find.byKey(const Key('ohos-color-picker-bar-track')));
    await t.pumpAndSettle();
    expect(colors.last.a, closeTo(.5, .01));
    final n = colors.length;
    await t.tap(find.byIcon(Icons.colorize));
    await t.pumpAndSettle();
    expect(colors.length, n);
    picked = Colors.red;
    await t.tap(find.byIcon(Icons.colorize));
    await t.pumpAndSettle();
    expect(colors.last, picked);
  });
}
