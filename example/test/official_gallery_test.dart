import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/official/immersive_sample.dart';

void main() {
  testWidgets('官方案例与原页分开，探索搜索收起，游戏分类从封面下方移入标题栏', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OhosUiGalleryApp());
    expect(find.text('场景演示'), findsOneWidget);
    expect(find.text('导航类'), findsOneWidget);
    await tester.tap(find.text('官方案例'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('探索 · 滚动'));
    await tester.pumpAndSettle();
    final bar = find.byType(OhosNavigationBar);
    final categories = find.byType(OhosChipGroup);
    expect(tester.getTopLeft(categories).dy, 50);
    await tester.enterText(find.byType(TextField), '热门');
    await tester.pumpAndSettle();
    expect(find.text('热门推荐'), findsOneWidget);
    expect(find.text('每日更新'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    final list = find.byType(ListView);
    ScrollController controller() => tester.widget<ListView>(list).controller!;
    controller().jumpTo(25);
    await tester.pump();
    expect(tester.getTopLeft(categories).dy, 25);
    controller().jumpTo(76);
    await tester.pumpAndSettle();
    expect(find.byType(OhosSearchBar), findsNothing);
    expect(tester.getTopLeft(categories).dy, 0);
    await tester.tap(find.descendant(of: bar, matching: find.text('游戏')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(categories).dy, 248);
    await tester.tap(find.text('动作'));
    await tester.pumpAndSettle();
    await tester.drag(categories, const Offset(-130, 0));
    await tester.pumpAndSettle();
    final x = tester.getTopLeft(find.text('动作')).dx;
    controller().jumpTo(300);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(categories).dy, 0);
    expect(tester.getTopLeft(find.text('动作')).dx, x);
    expect(tester.widget<OhosChipGroup>(categories).selectedIndex, 1);
    await tester.tap(find.bySemanticsLabel('搜索游戏'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '专题');
    await tester.pumpAndSettle();
    expect(find.text('精选专题'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: bar, matching: find.text('探索')));
    await tester.pumpAndSettle();
    expect(controller().offset, 76);
    expect(tester.takeException(), isNull);
  });

  for (final game in [true, false]) {
    testWidgets('典型场景 game=$game 跨主题尺寸与字体', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (size, theme) in [
        (const Size(320, 680), OhosThemeData.light()),
        (const Size(800, 360), OhosThemeData.dark()),
        (const Size(840, 960), OhosThemeData.ink()),
        (const Size(360, 780), OhosThemeData.ink(brightness: Brightness.dark)),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          OhosTheme(
            data: theme,
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: ImmersiveSample(game: game),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -340));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
