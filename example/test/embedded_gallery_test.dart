import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/pages/motion_page.dart';
import 'package:ohos_ui_example/scenes/scene_gallery.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).hitTestable().first);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    find.text(label),
    250,
    scrollable: find
        .descendant(
          of: find.byKey(const PageStorageKey('motion-examples')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('场景内切换画廊可返回原分区，保留编辑和滚动位置', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(const OhosUiGalleryApp());
    await _tap(t, '场景演示');
    await _tap(t, '动效与转场');
    expect(find.byType(MotionExamples), findsOneWidget);
    await _tap(t, '共享容器');
    expect(find.text('照片预览'), findsOneWidget);
    await _back(t);
    await _tap(t, '礁岛灯塔');
    await t.enterText(find.byType(TextField), '海风');
    await t.tap(find.byTooltip('确认'));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 3));
    await t.drag(find.byType(MotionExamples), const Offset(0, -150));
    await t.pumpAndSettle();
    final position = t.getTopLeft(find.text('海风'));
    await _tap(t, '完整画廊');
    expect(find.byType(MotionExamples), findsNothing);
    expect(find.text('场景演示'), findsOneWidget);
    await _tap(t, '官方案例');
    expect(find.byType(SceneGallery), findsNothing);
    await _back(t);
    expect(find.byType(GalleryMenu), findsOneWidget);
    await _tap(t, '动效与转场');
    expect(t.getTopLeft(find.text('海风')), position);
    await _tap(t, '应用场景');
    expect(find.text('岛屿散步'), findsOneWidget);
    await _back(t);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('首页直达动效页，弹簧、同层切换、分组重播与弹层可操作', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(const OhosUiGalleryApp());
    await _tap(t, '动效与转场');
    expect(find.byType(MotionPage), findsOneWidget);
    await _scrollTo(t, '弹簧与形变');
    final boat = find.byIcon(Icons.sailing);
    final left = t.getCenter(boat).dx;
    await t.tap(boat);
    await t.pumpAndSettle();
    expect(t.getCenter(boat).dx, greaterThan(left));
    expect(
      t.widget<MotionCurveBars>(find.byType(MotionCurveBars)).expanded,
      isTrue,
    );
    await _scrollTo(t, '同层切换');
    for (final label in ['错时淡变', '共享动势', '交叉淡变']) {
      await _tap(t, label);
    }
    await _scrollTo(t, '分组进出场');
    final group = find.byWidgetPredicate(
      (widget) => widget is OhosStaggeredTransition && widget.animation != null,
    );
    expect(group, findsNWidgets(4));
    double progress() =>
        t.widget<OhosStaggeredTransition>(group.first).animation!.value;
    await _tap(t, '依次退出');
    expect(progress(), 0);
    await _tap(t, '重新入场');
    expect(progress(), 1);
    await _tap(t, '弹窗');
    expect(find.text('照片信息'), findsOneWidget);
    await _tap(t, '知道了');
    await _tap(t, '半模态');
    expect(find.text('沿岸路线'), findsOneWidget);
    await _back(t);
    await t.tap(find.text('气泡'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 180));
    expect(find.text('照片已收藏'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('照片已收藏'), findsNothing);
  });

  testWidgets('320vp 大字墨屏可直接切换内容并收起分组', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 680);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      OhosTheme(
        data: OhosThemeData.ink(),
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const SceneGallery(gallery: GalleryMenu(embedded: true)),
        ),
      ),
    );
    await _tap(t, '动效与转场');
    expect(find.textContaining('关闭装饰动效'), findsOneWidget);
    await _scrollTo(t, '依次退出');
    await _tap(t, '依次退出');
    final group = find.byWidgetPredicate(
      (widget) => widget is OhosStaggeredTransition && widget.animation != null,
    );
    bool visible() => t
        .widgetList<Visibility>(
          find.ancestor(of: group.first, matching: find.byType(Visibility)),
        )
        .every((widget) => widget.visible);
    expect(visible(), isFalse);
    await _tap(t, '重新入场');
    expect(visible(), isTrue);
    await _tap(t, '完整画廊');
    expect(find.text('官方案例'), findsOneWidget);
  });
}
