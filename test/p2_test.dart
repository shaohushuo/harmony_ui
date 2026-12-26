import "support/test_image_provider.dart";
import 'package:harmony_ui/src/material_compat.dart';
import "package:flutter/services.dart";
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

  testWidgets('操作栏收起中末组不可点击，主键仍居中', (t) async {
    int hits = 0;
    Widget bar(bool open) => host(
      SizedBox(
        width: 320,
        child: OhosActionBar(
          isExpand: open,
          primaryButton: const OhosActionBarButton(
            icon: Icon(Icons.play_arrow),
          ),
          endButtons: [
            OhosActionBarButton(
              icon: const Icon(Icons.add),
              onPressed: () => hits++,
            ),
          ],
        ),
      ),
    );
    await t.pumpWidget(bar(true));
    final p = t.getCenter(find.byIcon(Icons.add));
    await t.pumpWidget(bar(false));
    await t.pump(const Duration(milliseconds: 45));
    await t.tapAt(p);
    expect(hits, 0);
    expect(t.getCenter(find.byIcon(Icons.play_arrow)).dx, 400);
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('悬浮工具栏六项收纳，长按不触发点击', (t) async {
    var n = 0;
    await t.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: OhosToolbar(
            floating: true,
            items: List.generate(
              6,
              (i) => OhosToolbarItem(
                icon: Icons.star,
                label: '项$i',
                iconBuilder: (_) => const Icon(Icons.add),
                onPressed: () => n += 2,
                onLongPress: () => n++,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.add), findsNWidgets(4));
    expect(find.text('更多'), findsOneWidget);
    await t.longPress(find.text('项0'));
    await t.pumpAndSettle();
    expect(n, 1);
  });

  testWidgets('按钮跟手层与按钮同宽，禁用时移除', (t) async {
    for (final enabled in [true, false]) {
      await t.pumpWidget(
        host(
          OhosButton(
            pressShadow: OhosPressShadowType.blendGradient,
            onPressed: enabled ? () {} : null,
            child: const Text('提交'),
          ),
        ),
      );
      final layer = find.byType(OhosPressShadow);
      if (enabled) {
        expect(
          t.getSize(
            find.descendant(of: layer, matching: find.byType(CustomPaint)).last,
          ),
          t.getSize(layer),
        );
      } else {
        expect(layer, findsNothing);
      }
    }
  });

  testWidgets('状态按钮禁用时阻止点击，启用后可键盘切换', (t) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    final calls = <bool>[];
    for (final enabled in [false, true]) {
      await t.pumpWidget(
        host(
          OhosToggleButton(
            value: true,
            enabled: enabled,
            focusNode: node,
            onChanged: calls.add,
            child: const Text('状态'),
          ),
        ),
      );
      if (enabled) {
        node.requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      } else {
        await t.tap(find.text('状态'));
      }
      await t.pumpAndSettle();
      expect(calls, enabled ? [false] : <bool>[]);
    }
  });

  testWidgets('长标签筛选操作块二次点击收起', (t) async {
    var open = false;
    await t.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, set) => SizedBox(
            width: 130,
            child: OhosChip(
              label: Text('筛选' * 18),
              expanded: open,
              onExpansionChanged: (v) => set(() => open = v),
            ),
          ),
        ),
      ),
    );
    for (final target in [true, false]) {
      await t.tap(find.byType(OhosChip));
      await t.pumpAndSettle();
      expect(open, target);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('悬浮搜索长查询可清空并保持焦点，禁用不清空', (t) async {
    final ctl = TextEditingController();
    final node = FocusNode();
    addTearDown(ctl.dispose);
    addTearDown(node.dispose);
    for (final enabled in [false, true]) {
      ctl.text = '查询' * 90;
      await t.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: OhosSearchBar(
              controller: ctl,
              focusNode: node,
              floating: true,
              enabled: enabled,
              searchButtonText: '搜索',
            ),
          ),
        ),
      );
      await t.tapAt(t.getCenter(find.byIcon(Icons.cancel_rounded)));
      await t.pumpAndSettle();
      expect(ctl.text.isEmpty, enabled);
      expect(node.hasFocus, enabled);
    }
  });

  testWidgets('连续提示替换并按总时长摘除', (t) async {
    await t.pumpWidget(host(const Text('页面')));
    final c = t.element(find.text('页面'));
    showOhosToast(c, '旧消息');
    await t.pump();
    showOhosToast(c, '新消息', lightMaterial: true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 420));
    expect(find.text('旧消息'), findsNothing);
    expect(find.text('新消息'), findsOneWidget);
    expect(find.byType(OhosLightMaterial), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pump();
    expect(find.byType(OhosToast), findsNothing);
  });

  testWidgets('列表长按菜单选择不重复触发行点击', (t) async {
    var taps = 0;
    int? result;
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) => OhosListTile(
            title: const Text('条目'),
            pressRadius: 12,
            onTap: () => taps++,
            onLongPress: () async {
              result = await showOhosMenu<int>(
                context: c,
                anchor: c,
                items: const [OhosMenuItem(label: '预览', value: 1)],
              );
            },
          ),
        ),
      ),
    );
    await t.longPress(find.text('条目'));
    await t.pumpAndSettle();
    await t.tap(find.text('预览'));
    await t.pumpAndSettle();
    expect(taps, 0);
    expect(result, 1);
  });

  testWidgets('字母表短屏折叠仍能遍历 26 个字母', (t) async {
    final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
    final hits = <String>[];
    await t.pumpWidget(
      host(
        OhosAlphabetIndexer(
          indexer: letters,
          size: const Size(24, 128),
          autoCollapse: true,
          onSelected: hits.add,
        ),
      ),
    );
    final rect = t.getRect(find.byType(OhosAlphabetIndexer));
    expect(find.text('A'), findsOneWidget);
    expect(find.text('Z'), findsOneWidget);
    for (int y = 1; y < 128; y += 2) {
      await t.tapAt(rect.topLeft + Offset(12, y.toDouble()));
      await t.pump();
    }
    expect(hits.toSet().toList(), letters);
  });

  testWidgets('滚动条按压增宽，取消后复原', (t) async {
    final ctl = ScrollController();
    addTearDown(ctl.dispose);
    await t.pumpWidget(
      host(
        SizedBox(
          width: 220,
          height: 240,
          child: OhosScrollbar(
            controller: ctl,
            thumbVisibility: true,
            expandOnInteraction: true,
            child: ListView(
              controller: ctl,
              children: const [SizedBox(height: 1600)],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final painter =
        t
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) =>
                        w is CustomPaint &&
                        w.foregroundPainter is ScrollbarPainter,
                  ),
                )
                .foregroundPainter
            as ScrollbarPainter;
    expect(painter.thickness, 4);
    final g = await t.startGesture(
      t.getTopRight(find.byType(OhosScrollbar)) + const Offset(-6, 20),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 240));
    expect(painter.thickness, 8);
    await g.cancel();
    await t.pumpAndSettle();
    expect(painter.thickness, 4);
  });

  testWidgets('子标题窄窗图标组和加载态互斥', (t) async {
    for (final loading in [true, false]) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: OhosSubheader(
              title: '子标题' * 20,
              secondaryTitle: '说明',
              loading: loading,
              actions: List.generate(
                4,
                (i) =>
                    IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.add), loading ? findsNothing : findsNWidgets(4));
      expect(
        find.byType(OhosLoadingIndicator),
        loading ? findsOneWidget : findsNothing,
      );
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('子标题短操作仍靠右', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 320,
          child: OhosSubheader(title: '最近', trailing: '更多'),
        ),
      ),
    );
    expect(t.getTopRight(find.text('更多')).dx, greaterThan(500));
  });

  testWidgets('公历月视图可选闰日，范围外不回调', (t) async {
    final dates = <DateTime>[];
    await t.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: OhosCalendarPicker(
            value: DateTime(2024, 2, 10),
            start: DateTime(2024, 2, 10),
            end: DateTime(2024, 2, 29),
            firstDayOfWeek: 1,
            onChanged: dates.add,
          ),
        ),
      ),
    );
    await t.tapAt(t.getCenter(find.text('9').first));
    expect(dates, isEmpty);
    await t.tap(find.text('29').last);
    expect(dates, [DateTime(2024, 2, 29)]);
    await t.tapAt(t.getCenter(find.byIcon(Icons.chevron_right)));
    await t.pumpAndSettle();
    expect(find.text('February 2024'), findsOneWidget);
  });

  testWidgets('列表计数器越界回正并按方向键步进', (t) async {
    int value = 1;
    await t.pumpWidget(
      host(
        StatefulBuilder(
          builder: (c, set) => OhosCounter(
            value: value,
            onChanged: (n) => set(() => value = n),
            max: 9,
            step: 2,
            label: '价格',
            editable: true,
          ),
        ),
      ),
    );
    await t.enterText(find.byType(TextField), '55');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(value, 9);
    await t.tap(find.byType(TextField));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(value, 7);
  });

  testWidgets('竖向滑条反转与有效区间共用映射', (t) async {
    for (final reverse in [true, false]) {
      final calls = <double>[];
      await t.pumpWidget(
        host(
          SizedBox(
            width: 48,
            height: 280,
            child: OhosSlider(
              direction: Axis.vertical,
              reverse: reverse,
              value: 50,
              slideRange: const OhosSlideRange(from: 20, to: 80),
              divisions: 6,
              onChanged: calls.add,
            ),
          ),
        ),
      );
      await t.tapAt(
        t.getTopLeft(find.byType(OhosSlider)) + const Offset(24, 12),
      );
      await t.pumpAndSettle();
      expect(calls.last, reverse ? 80 : 20);
    }
  });

  testWidgets('确定进度平滑过渡并可从中途反向', (t) async {
    Future<void> show(double v) => t.pumpWidget(
      host(
        OhosProgressIndicator.linear(
          value: v,
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),
    );
    double current() =>
        (t
                        .widget<CustomPaint>(
                          find
                              .descendant(
                                of: find.byType(OhosProgressIndicator),
                                matching: find.byType(CustomPaint),
                              )
                              .first,
                        )
                        .painter
                    as dynamic)
                .value
            as double;
    await show(0);
    await show(1);
    await t.pump(const Duration(milliseconds: 100));
    final mid = current();
    expect(mid, inExclusiveRange(0, 1));
    await show(.1);
    expect(current(), closeTo(mid, .001));
    await t.pumpAndSettle();
    expect(current(), closeTo(.1, .001));
  });

  testWidgets('九宫格优先，非法切片回退平铺并应用滤镜', (t) async {
    final image = TestImageProvider(await makeTestImage(30, 30));
    for (final valid in [true, false]) {
      await t.pumpWidget(
        host(
          OhosImage(
            image: image,
            width: 140,
            height: 70,
            repeat: ImageRepeat.repeat,
            centerSlice: Rect.fromLTWH(5, 5, valid ? 20 : 40, 20),
            colorFilter: const ColorFilter.mode(Colors.blue, BlendMode.srcIn),
          ),
        ),
      );
      await t.pumpAndSettle();
      final raw = t.widget<RawImage>(find.byType(RawImage));
      expect(raw.fit, valid ? BoxFit.fill : BoxFit.none);
      expect(raw.repeat, valid ? ImageRepeat.noRepeat : ImageRepeat.repeat);
      expect(find.byType(ColorFiltered), findsOneWidget);
    }
  });

  testWidgets('跑马灯仅在溢出时启动，墨屏可手动滚动', (t) async {
    for (final mode in [0, 1, 2]) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 130,
            child: OhosText(
              mode == 0 ? 'OK' : '中文 Flutter ' * 6,
              marquee: true,
            ),
          ),
          theme: mode == 2 ? OhosThemeData.ink() : OhosThemeData.light(),
        ),
      );
      expect(
        find.byType(ShaderMask),
        mode == 1 ? findsOneWidget : findsNothing,
      );
      if (mode == 2) {
        await t.drag(find.byType(OhosText), const Offset(-60, 0));
        await t.pumpAndSettle();
        expect(
          t.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
          greaterThan(0),
        );
      }
    }
  });
}
