import 'dart:ui' as ui;

import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget _host(Widget child, OhosThemeData theme, {bool reduced = false}) =>
    OhosTheme(
      data: theme,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child!,
        ),
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  testWidgets('沉浸分类逐项绘制、独立点按，普通组和墨屏不增加材质', (tester) async {
    int? choice;
    for (final theme in [OhosThemeData.light(), OhosThemeData.ink()]) {
      for (final light in [false, true]) {
        await tester.pumpWidget(
          _host(
            OhosChipGroup(
              lightMaterial: light,
              onSelected: (i) => choice = i,
              items: const [
                OhosChipItem(label: Text('策略')),
                OhosChipItem(label: Text('动作')),
              ],
            ),
            theme,
          ),
        );
        await tester.pumpAndSettle();
        final count = light && theme.policy.allowsGlow ? 2 : 0;
        expect(find.byType(OhosLightMaterial), findsNWidgets(count));
        expect(find.byType(OhosPressShadow), findsNWidgets(count));
        choice = null;
        await tester.tap(find.text('动作'));
        await tester.pumpAndSettle();
        expect(choice, 1);
      }
    }
  });

  for (final effect in [
    OhosAppBarScrollEffectType.commonBlur,
    OhosAppBarScrollEffectType.gradientBlur,
    OhosAppBarScrollEffectType.transitionBlur,
  ]) {
    testWidgets('滚动后标题栏按钮可操作，色罩与分割线不拦截点击 · $effect', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      int calls = 0;
      for (final theme in [OhosThemeData.dark(), OhosThemeData.ink()]) {
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 320,
              child: Column(
                children: [
                  OhosAppBar(
                    title: const Text('标题'),
                    scrollController: controller,
                    scrollEffect: OhosAppBarScrollEffectOptions(effect: effect),
                    actions: [
                      OhosIconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => calls++,
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView(
                      controller: controller,
                      children: const [SizedBox(height: 1600)],
                    ),
                  ),
                ],
              ),
            ),
            theme,
          ),
        );
        controller.jumpTo(64);
        await tester.pumpAndSettle();
        final bar = find.byType(OhosAppBar);
        expect(tester.getSize(bar), const Size(320, 56));
        final blur =
            theme.policy.allowsBlur &&
            effect != OhosAppBarScrollEffectType.transitionBlur;
        final filters = find.descendant(
          of: bar,
          matching: find.byType(BackdropFilter),
        );
        expect(filters, blur ? findsOneWidget : findsNothing);
        if (blur && effect == OhosAppBarScrollEffectType.gradientBlur) {
          expect(tester.getSize(filters).height, 88);
        }
        final prior = calls;
        expect(find.byIcon(Icons.add).hitTestable(), findsOneWidget);
        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();
        expect(calls, prior + 1);
        controller.jumpTo(0);
        await tester.pumpAndSettle();
        expect(filters, findsNothing);
      }
    });
  }

  testWidgets('按住开关有反馈，移出或取消恢复，不提交', (tester) async {
    int changes = 0;
    await tester.pumpWidget(
      _host(
        OhosSwitch(value: false, onChanged: (_) => changes++),
        OhosThemeData.light(),
      ),
    );
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find
              .descendant(
                of: find.byType(OhosSwitch),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(OhosSwitch)),
    );
    await tester.pumpAndSettle();
    expect(opacity(), 1);
    await gesture.moveBy(const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(opacity(), 0);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(changes, 0);
  });

  testWidgets('侧滑越过删除阈值后系统取消，列表回到原位', (tester) async {
    int deleted = 0;
    const row = ValueKey('row');
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          height: 60,
          child: OhosListItem(
            fullDelete: true,
            onFullDelete: () => deleted++,
            actions: const [OhosSwipeAction(icon: Icon(Icons.delete))],
            child: const ColoredBox(
              key: row,
              color: Colors.white,
              child: SizedBox.expand(),
            ),
          ),
        ),
        OhosThemeData.light(),
      ),
    );
    final target = find.byKey(row);
    final start = tester.getCenter(target);
    final gesture = await tester.startGesture(start);
    await gesture.moveBy(const Offset(-24, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-72, 0));
    await tester.pump();
    expect(tester.getCenter(target).dx, start.dx - 72);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(deleted, 0);
    expect(tester.getCenter(target), start);
  });

  testWidgets('选中态覆盖不透明列表底色，墨屏只描边且保持内容位置', (tester) async {
    for (final theme in [OhosThemeData.ink(), OhosThemeData.light()]) {
      final key = GlobalKey();
      await tester.pumpWidget(
        _host(
          RepaintBoundary(
            key: key,
            child: const SizedBox(
              width: 100,
              height: 44,
              child: OhosListItem(
                isSelected: true,
                child: ColoredBox(
                  color: Colors.white,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
          theme,
        ),
      );
      final render = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      await tester.runAsync(() async {
        final ui.Image image = await render.toImage();
        try {
          final pixels = (await image.toByteData())!;
          expect(pixels.getUint32(50 * 4), isNot(0xffffffff));
          expect(
            pixels.getUint32((22 * 100 + 50) * 4) == 0xffffffff,
            theme.usesOutlines,
          );
        } finally {
          image.dispose();
        }
      });
    }
  });

  testWidgets('减少动态效果时选择和导航立即到位，加载游标仍传达状态', (tester) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OhosCheckbox(value: true, onChanged: (_) {}),
            OhosSwitch(value: true, onChanged: (_) {}),
            const OhosPageIndicator(count: 4, currentIndex: 1),
            const OhosProgressIndicator.ring(),
          ],
        ),
        OhosThemeData.light(),
        reduced: true,
      ),
    );
    for (final type in [OhosCheckbox, OhosSwitch, OhosPageIndicator]) {
      final widgets = tester.widgetList<AnimatedContainer>(
        find.descendant(
          of: find.byType(type),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(widgets, isNotEmpty, reason: '$type');
      for (final widget in widgets) {
        expect(widget.duration, Duration.zero, reason: '$type');
      }
    }
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('单选底板点击滑动，中途改选从当前帧继续，减少动态效果时立即就位', (tester) async {
    Widget control(int selected, {bool reduced = false}) => _host(
      SizedBox(
        width: 310,
        child: OhosSegmentedButton<int>(
          segments: [
            for (int i = 0; i < 3; i++) OhosSegment(value: i, label: '区域$i'),
          ],
          selected: selected,
          onSelected: (_) {},
        ),
      ),
      OhosThemeData.light(),
      reduced: reduced,
    );
    final body = find.descendant(
      of: find.byType(FractionallySizedBox),
      matching: find.byType(DecoratedBox),
    );
    await tester.pumpWidget(control(0));
    final from = tester.getCenter(find.text('区域0')).dx;
    final to = tester.getCenter(find.text('区域2')).dx;
    await tester.pumpWidget(control(2));
    await tester.pump(const Duration(milliseconds: 80));
    final mid = tester.getCenter(body).dx;
    expect(mid, inExclusiveRange(from, to));
    await tester.pumpWidget(control(0));
    expect(tester.getCenter(body).dx, closeTo(mid, .01));
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getCenter(body).dx, lessThan(mid));
    await tester.pumpAndSettle();
    expect(body, findsNothing);
    await tester.pumpWidget(control(2, reduced: true));
    await tester.pump();
    expect(body, findsNothing);
  });
}
