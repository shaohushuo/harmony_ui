import 'dart:ui' as ui;

import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

ui.DisplayFeature fold(Rect bounds, {bool flat = false, bool hinge = false}) =>
    ui.DisplayFeature(
      bounds: bounds,
      type: hinge ? ui.DisplayFeatureType.hinge : ui.DisplayFeatureType.fold,
      state: flat
          ? ui.DisplayFeatureState.postureFlat
          : ui.DisplayFeatureState.postureHalfOpened,
    );

Widget host(
  Widget child,
  List<ui.DisplayFeature> features, {
  double keyboard = 0,
  bool pc = false,
  bool rtl = false,
}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      displayFeatures: features,
      viewInsets: EdgeInsets.only(bottom: keyboard),
    ),
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: OhosDeviceScope(
        device: pc ? OhosDeviceType.pc : OhosDeviceType.phone,
        child: OhosTheme(data: OhosThemeData.light(), child: child!),
      ),
    ),
  ),
  home: child,
);

void main() {
  const line = Rect.fromLTRB(0, 300, 800, 300);
  const spine = Rect.fromLTRB(400, 0, 400, 600);

  testWidgets('悬停、展开、键盘、书本原位往返，编辑状态不丢失', (tester) async {
    final key = GlobalKey();
    final page = OhosScaffold(
      body: SizedBox.expand(key: key, child: const TextField()),
    );
    Future<Rect> pose(
      List<ui.DisplayFeature> f, {
      double keyboard = 0,
      bool rtl = false,
    }) async {
      await tester.pumpWidget(host(page, f, keyboard: keyboard, rtl: rtl));
      return tester.getRect(find.byKey(key));
    }

    const full = Rect.fromLTWH(0, 0, 800, 600);
    expect(await pose([]), full);
    await tester.enterText(find.byType(TextField), 'Harmony');
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    state.widget.controller.selection = const TextSelection(
      baseOffset: 1,
      extentOffset: 4,
    );
    expect(await pose([fold(line)]), const Rect.fromLTRB(0, 340, 800, 600));
    expect(MediaQuery.sizeOf(key.currentContext!), const Size(800, 260));
    expect(
      await pose([fold(line)], keyboard: 280),
      const Rect.fromLTRB(0, 0, 800, 284),
    );
    expect(await pose([fold(spine)]), const Rect.fromLTRB(0, 0, 384, 600));
    expect(
      await pose([fold(spine)], rtl: true),
      const Rect.fromLTRB(416, 0, 800, 600),
    );
    expect(await pose([fold(spine, flat: true)]), full);
    expect(tester.state(find.byType(EditableText)), same(state));
    expect(state.widget.controller.text, 'Harmony');
    expect(
      state.widget.controller.selection,
      const TextSelection(baseOffset: 1, extentOffset: 4),
    );
    expect(state.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('双折、三折及桌面同屏，主从栏跨姿态保留滚动和选择', (tester) async {
    final list = GlobalKey();
    final detail = GlobalKey();
    final navigation = GlobalKey();
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final page = OhosScaffold(
      body: OhosAdaptivePanes(
        navigation: SizedBox.expand(key: navigation),
        list: ListView.builder(
          key: list,
          controller: scroll,
          itemCount: 80,
          itemExtent: 44,
          itemBuilder: (_, i) => Text('row $i'),
        ),
        detail: SizedBox.expand(key: detail, child: const Text('current')),
        showDetail: true,
      ),
    );
    await tester.pumpWidget(host(page, [fold(spine)]));
    expect(
      tester.getRect(find.byKey(list)),
      const Rect.fromLTRB(0, 0, 384, 600),
    );
    expect(
      tester.getRect(find.byKey(detail)),
      const Rect.fromLTRB(416, 0, 800, 600),
    );
    scroll.jumpTo(590);
    final state = tester.state<ScrollableState>(find.byType(Scrollable));
    await tester.pumpWidget(host(page, [fold(line)]));
    expect(
      tester.getRect(find.byKey(detail)),
      const Rect.fromLTRB(0, 0, 800, 284),
    );
    expect(
      tester.getRect(find.byKey(list)),
      const Rect.fromLTRB(0, 340, 800, 600),
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpWidget(host(page, []));
    expect(find.byKey(list), findsNothing);
    expect(find.text('current'), findsOneWidget);
    tester.view.physicalSize = const Size(1320, 800);
    await tester.pumpWidget(
      host(page, [
        fold(const Rect.fromLTRB(880, 0, 880, 800)),
        fold(const Rect.fromLTRB(440, 0, 440, 800)),
      ], pc: true),
    );
    expect(
      tester.getRect(find.byKey(navigation)),
      const Rect.fromLTRB(0, 0, 408, 800),
    );
    expect(
      tester.getRect(find.byKey(list)),
      const Rect.fromLTRB(472, 0, 848, 800),
    );
    expect(
      tester.getRect(find.byKey(detail)),
      const Rect.fromLTRB(912, 0, 1320, 800),
    );
    await tester.pumpWidget(host(page, []));
    expect(tester.state<ScrollableState>(find.byType(Scrollable)), same(state));
    expect(scroll.offset, 590);
  });

  testWidgets('遮挡区取并集，忽略非贯通、挖孔和窗口外的折痕，嵌套不重复扣减', (tester) async {
    final key = GlobalKey();
    final page = OhosScaffold(
      body: OhosFoldLayout(child: SizedBox.expand(key: key)),
    );
    await tester.pumpWidget(
      host(page, [
        fold(const Rect.fromLTRB(0, 250, 800, 350), hinge: true),
        fold(const Rect.fromLTRB(200, 30, 203, 600)),
        fold(const Rect.fromLTRB(-40, 0, -20, 600)),
        const ui.DisplayFeature(
          bounds: Rect.fromLTRB(380, 0, 420, 24),
          type: ui.DisplayFeatureType.cutout,
          state: ui.DisplayFeatureState.unknown,
        ),
      ]),
    );
    expect(
      tester.getRect(find.byKey(key)),
      const Rect.fromLTRB(0, 350, 800, 600),
    );
    expect(MediaQuery.sizeOf(key.currentContext!), const Size(800, 250));
    await tester.pumpWidget(
      host(page, [
        fold(const Rect.fromLTRB(372, 0, 410, 600), hinge: true, flat: true),
      ]),
    );
    expect(
      tester.getRect(find.byKey(key)),
      const Rect.fromLTRB(410, 0, 800, 600),
    );
    await tester.pumpWidget(host(page, [fold(line)], pc: true));
    expect(
      tester.getRect(find.byKey(key)),
      const Rect.fromLTRB(0, 332, 800, 600),
    );
  });

  testWidgets('手机悬停时上屏触发对话框落在下屏，电脑跟随触发屏', (tester) async {
    final trigger = GlobalKey();
    final page = OhosAdaptivePanes(
      list: const SizedBox.expand(),
      detail: SizedBox.expand(key: trigger),
      showDetail: true,
    );
    for (final pc in [false, true]) {
      await tester.pumpWidget(host(page, [fold(line)], pc: pc));
      showOhosDialog<void>(
        context: trigger.currentContext!,
        title: 'dialog',
        content: 'message',
        actions: [OhosDialogAction(label: 'ok', onPressed: () {})],
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.text('dialog'));
      expect(
        pc ? rect.bottom <= 268 : rect.top >= 340,
        isTrue,
        reason: '$rect',
      );
      Navigator.pop(trigger.currentContext!);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('已打开的对话框随悬停与键盘重新选择可操作区域', (tester) async {
    final key = GlobalKey();
    final page = OhosScaffold(body: SizedBox.expand(key: key));
    await tester.pumpWidget(host(page, []));
    showOhosDialog<void>(
      context: key.currentContext!,
      title: 'draft',
      content: 'message',
      actions: [OhosDialogAction(label: 'ok', onPressed: () {})],
    );
    await tester.pumpAndSettle();
    final dialog = tester.element(find.text('draft'));
    for (final keyboard in [0.0, 280.0, 0.0]) {
      await tester.pumpWidget(host(page, [fold(line)], keyboard: keyboard));
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.text('draft'));
      expect(
        keyboard == 0 ? rect.top >= 340 : rect.bottom <= 284,
        isTrue,
        reason: '$keyboard $rect',
      );
      expect(tester.element(find.text('draft')), same(dialog));
    }
    await tester.pumpWidget(host(page, []));
    await tester.pumpAndSettle();
    expect(tester.element(find.text('draft')), same(dialog));
  });

  testWidgets('系统栏已经由 SafeArea 扣除时，按窗口坐标平移折痕', (tester) async {
    final key = GlobalKey();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        SafeArea(
          child: OhosFoldLayout(child: SizedBox.expand(key: key)),
        ),
        [fold(line)],
      ),
    );
    expect(
      tester.getRect(find.byKey(key)),
      const Rect.fromLTRB(0, 340, 800, 584),
    );
  });
}
