import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Future<GlobalKey> _host(
  WidgetTester tester,
  Size size, {
  Alignment alignment = Alignment.center,
  double? paneWidth,
  OhosThemeData? theme,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final target = Align(
    alignment: alignment,
    child: SizedBox(key: key, width: 48, height: 48),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: OhosTheme(
        data: theme ?? OhosThemeData.light(),
        child: paneWidth == null
            ? target
            : Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: paneWidth,
                  child: Navigator(
                    onGenerateRoute: (_) =>
                        MaterialPageRoute<void>(builder: (_) => target),
                  ),
                ),
              ),
      ),
    ),
  );
  return key;
}

Finder get _bubble =>
    find.ancestor(of: find.text('提示'), matching: find.byType(Container)).first;

void main() {
  for (final width in [55.0, 56.0]) {
    testWidgets('气泡两侧圆角间能容纳完整箭头才绘制 $width', (tester) async {
      final key = await _host(tester, const Size(320, 640));
      showOhosPopup(
        context: key.currentContext!,
        content: '字',
        targetKey: key,
        maxWidth: width,
        placement: OhosPopupPlacement.top,
      );
      await tester.pump();
      final body = tester.getRect(
        find
            .ancestor(of: find.text('字'), matching: find.byType(Container))
            .first,
      );
      expect(
        tester.getRect(find.byKey(key)).top - body.bottom,
        width < 56 ? 8 : 16,
      );
      await tester.pump(const Duration(seconds: 4));
    });
  }
  testWidgets('双操作任一项过长时纵排', (tester) async {
    final key = await _host(tester, const Size(320, 640));
    const label = '确认永久删除已选中的全部文件';
    showOhosDialog<void>(
      context: key.currentContext!,
      title: '删除？',
      actions: [
        OhosDialogAction(label: '取消', onPressed: () {}),
        OhosDialogAction(label: label, onPressed: () {}),
      ],
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text(label)).top,
      greaterThan(tester.getRect(find.text('取消')).bottom),
    );
  });
  testWidgets('二维码在矩形紧约束内保持正方形并留下四模块净空', (tester) async {
    await tester.pumpWidget(
      OhosTheme(
        data: OhosThemeData.light(),
        child: const Center(
          child: SizedBox(
            width: 104,
            height: 58,
            child: OhosQrCode(data: 'a', size: 290),
          ),
        ),
      ),
    );
    final qr = find.byType(OhosQrCode);
    final paint = find.descendant(of: qr, matching: find.byType(CustomPaint));
    final box = tester.renderObject<RenderBox>(paint);
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    // 短载荷为 21 个模块，含净空共 29 个模块，缩放后每模块为 2。
    expect(rect.width, closeTo(42, 0.001));
    expect(rect.height, closeTo(42, 0.001));
    expect(rect.center, tester.getCenter(qr));
  });
  for (final top in [false, true]) {
    testWidgets('气泡避让后，箭头与宿主只留一次 8vp 间距 top=$top', (tester) async {
      final key = await _host(
        tester,
        const Size(320, 640),
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
      );
      showOhosPopup(
        context: key.currentContext!,
        content: '提示',
        targetKey: key,
        placement: top ? OhosPopupPlacement.top : OhosPopupPlacement.bottom,
      );
      await tester.pump();
      final target = tester.getRect(find.byKey(key));
      final bubble = tester.getRect(_bubble);
      final paint = find
          .ancestor(of: _bubble, matching: find.byType(CustomPaint))
          .first;
      final size = tester.getSize(paint);
      final x = size.width / 2;
      expect(
        paint,
        paints..path(
          includes: [Offset(x, top ? 1 : size.height - 1)],
          excludes: [Offset(x, top ? size.height - 1 : 1)],
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(top ? bubble.top - target.bottom : target.top - bubble.bottom, 16);
      expect(bubble.width, lessThan(200), reason: '短提示随内容收窄');
    });
  }
  testWidgets('右侧嵌套 Navigator 的气泡使用局部坐标和可用宽度', (tester) async {
    final key = await _host(tester, const Size(1280, 720), paneWidth: 320);
    showOhosPopup(
      context: key.currentContext!,
      content: '提示',
      targetKey: key,
      maxWidth: 600,
    );
    await tester.pump();
    final bubble = tester.getRect(_bubble);
    await tester.pump(const Duration(seconds: 2));
    expect(bubble.center.dx, 1120);
    expect(bubble.width, lessThanOrEqualTo(308));
  });
  testWidgets('横屏长气泡避让系统栏和键盘', (tester) async {
    final key = await _host(tester, const Size(640, 320));
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewInsets = const FakeViewPadding(bottom: 100);
    await tester.pump();
    final text = '内容很长，' * 100;
    showOhosPopup(context: key.currentContext!, content: text, targetKey: key);
    await tester.pump();
    final bubble = tester.getRect(
      find
          .ancestor(of: find.text(text), matching: find.byType(Container))
          .first,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(bubble.top, greaterThanOrEqualTo(30));
    expect(bubble.bottom, lessThanOrEqualTo(214));
  });
  testWidgets('分栏内打开半模态按本栏断点贴底', (tester) async {
    final key = await _host(tester, const Size(1280, 720), paneWidth: 360);
    showOhosBottomSheet(
      context: key.currentContext!,
      title: '面板',
      content: const Text('内容'),
      lightMaterial: false,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('内容')).bottom, 704);
  });
  testWidgets('已打开的半模态在跨断点缩放时重排', (tester) async {
    final key = await _host(tester, const Size(360, 720));
    showOhosBottomSheet(
      context: key.currentContext!,
      title: '面板',
      content: const Text('内容'),
      lightMaterial: false,
    );
    await tester.pumpAndSettle();
    for (final width in [600.0, 840.0, 1280.0, 599.0]) {
      tester.view.physicalSize = Size(width, 720);
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.text('内容'));
      expect(rect.center.dx, width / 2);
      expect(rect.bottom, width >= 600 ? lessThan(360) : equals(704));
    }
  });
  testWidgets('横屏居中面板的顶边避开状态栏', (tester) async {
    final key = await _host(tester, const Size(740, 320));
    tester.view.padding = const FakeViewPadding(top: 24);
    await tester.pump();
    showOhosBottomSheet(
      context: key.currentContext!,
      title: '面板',
      content: const Text('内容'),
      type: OhosSheetType.center,
      lightMaterial: false,
    );
    await tester.pumpAndSettle();
    final rect = tester.getRect(
      find.ancestor(of: find.text('内容'), matching: find.byType(Material)).first,
    );
    expect(rect.top, 32);
    expect(rect.bottom, lessThanOrEqualTo(320));
  });

  testWidgets('侧边面板在 md 区间取半宽，到 840 改为 400', (tester) async {
    final key = await _host(tester, const Size(768, 700));
    showOhosBottomSheet(
      context: key.currentContext!,
      title: '面板',
      content: const Text('内容'),
      type: OhosSheetType.side,
      lightMaterial: false,
    );
    await tester.pumpAndSettle();
    for (final width in [768.0, 839.0, 840.0, 1280.0]) {
      tester.view.physicalSize = Size(width, 700);
      await tester.pumpAndSettle();
      final panel = tester.getRect(
        find
            .ancestor(of: find.text('内容'), matching: find.byType(Material))
            .first,
      );
      expect(panel.right, width);
      expect(panel.width, width < 840 ? width / 2 : 400);
    }
  });

  testWidgets('跟手弹窗下滑不关闭', (tester) async {
    final key = await _host(tester, const Size(1024, 700));
    showOhosBottomSheet(
      context: key.currentContext!,
      title: '面板',
      content: const Text('内容'),
      type: OhosSheetType.popup,
    );
    await tester.pumpAndSettle();
    await tester.fling(find.text('面板'), const Offset(0, 480), 1800);
    await tester.pumpAndSettle();
    expect(find.text('面板'), findsOneWidget);
  });
  for (final type in OhosSheetType.values) {
    testWidgets('局部墨屏主题传入 $type', (tester) async {
      final ink = OhosThemeData.ink();
      final key = await _host(tester, const Size(900, 700), theme: ink);
      showOhosBottomSheet(
        context: key.currentContext!,
        title: '面板',
        content: const Text('内容'),
        type: type,
      );
      await tester.pumpAndSettle();
      expect(OhosTheme.of(tester.element(find.text('内容'))), ink);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  }
  testWidgets('局部主题传到对话框内容', (tester) async {
    final dark = OhosThemeData.dark();
    final key = await _host(tester, const Size(360, 700), theme: dark);
    showOhosDialog<void>(
      context: key.currentContext!,
      title: '标题',
      contentWidget: const Text('内容'),
    );
    await tester.pumpAndSettle();
    expect(OhosTheme.of(tester.element(find.text('内容'))), dark);
  });
  testWidgets('分栏菜单对准本栏触发点，并响应墨屏策略', (tester) async {
    final key = await _host(
      tester,
      const Size(1280, 720),
      paneWidth: 480,
      theme: OhosThemeData.ink(),
    );
    showOhosMenu<int>(
      context: key.currentContext!,
      anchor: key,
      items: const [OhosMenuItem(label: '选项', value: 1)],
    );
    await tester.pumpAndSettle();
    final item = find.byType(PopupMenuItem<int>);
    expect(tester.getRect(item).left, tester.getRect(find.byKey(key)).left);
    final menu = find.ancestor(of: item, matching: find.byType(Material)).first;
    expect(tester.widget<Material>(menu).elevation, 0);
  });
  testWidgets('菜单 minWidth 单独指定时是下限', (tester) async {
    final key = await _host(tester, const Size(1280, 720));
    showOhosMenu<int>(
      context: key.currentContext!,
      anchor: key,
      minWidth: 320,
      items: const [OhosMenuItem(label: '选项', value: 1)],
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(PopupMenuItem<int>)).width,
      greaterThanOrEqualTo(320),
    );
  });
}
