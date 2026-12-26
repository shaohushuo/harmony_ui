import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Future<BuildContext> _host(
  WidgetTester tester,
  OhosDeviceType device,
  Size size,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final anchor = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      home: OhosDeviceScope(
        device: device,
        child: Center(child: SizedBox(key: anchor, width: 44, height: 44)),
      ),
    ),
  );
  return anchor.currentContext!;
}

void main() {
  for (final device in OhosDeviceType.values) {
    testWidgets('$device 弹框跨短窗、左右安全区和键盘不溢出，显式宽高有效', (tester) async {
      final context = await _host(tester, device, const Size(1200, 800));
      showOhosDialog<void>(
        context: context,
        title: '名称',
        content: '内容',
        actions: [
          OhosDialogAction(
            label: '保存',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      await tester.pumpAndSettle();
      final panel = find
          .descendant(
            of: find.byType(OhosAlertDialog),
            matching: find.byType(ClipRRect),
          )
          .first;
      expect(tester.getSize(panel).width, 400);
      if (device == OhosDeviceType.pc) {
        expect(tester.getSize(panel).height, 240);
      }
      tester.view.physicalSize = const Size(360, 240);
      tester.view.padding = const FakeViewPadding(left: 24);
      tester.view.viewInsets = const FakeViewPadding(bottom: 100);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(panel);
      expect(rect.width, 304);
      expect(rect.left, 40);
      expect(rect.height, lessThanOrEqualTo(126));
      expect(rect.bottom, lessThanOrEqualTo(140));
      await tester.ensureVisible(find.text('保存'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.byType(OhosAlertDialog), findsNothing);
      tester.view.resetViewInsets();
      showOhosDialog<void>(
        context: context,
        title: '名称',
        width: 200,
        height: 100,
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(panel), const Size(200, 100));
    });

    testWidgets('$device 半模态默认位置与显式覆盖，软键盘弹出后继续可见', (tester) async {
      final context = await _host(tester, device, const Size(780, 360));
      Future<void> open({OhosSheetType? type}) async {
        showOhosBottomSheet(
          context: context,
          title: '操作',
          content: const SizedBox(height: 440),
          type: type,
          lightMaterial: false,
        );
        await tester.pumpAndSettle();
      }

      final panel = find
          .ancestor(of: find.text('操作'), matching: find.byType(Material))
          .first;
      await open();
      expect(tester.getSize(panel).width, 480);
      final pc = device == OhosDeviceType.pc;
      if (pc) {
        expect(tester.getCenter(panel).dy, 180);
        expect(tester.getSize(panel).height, lessThanOrEqualTo(324));
      } else {
        expect(tester.getBottomLeft(panel).dy, 360);
      }
      tester.view.viewInsets = const FakeViewPadding(bottom: 150);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(panel).dy, lessThanOrEqualTo(210));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('操作'), findsNothing);
      tester.view.resetViewInsets();
      tester.view.physicalSize = const Size(360, 640);
      await open();
      expect(tester.getSize(panel).width, pc ? 328 : 360);
      Navigator.pop(context);
      await tester.pumpAndSettle();
      await open(type: pc ? OhosSheetType.bottom : OhosSheetType.center);
      expect(tester.getSize(panel).width, pc ? 360 : 328);
    });
  }

  testWidgets('手机键盘不改变竖屏半模态宽度，极短窗口仍可滚到操作区', (tester) async {
    final context = await _host(
      tester,
      OhosDeviceType.phone,
      const Size(540, 760),
    );
    showOhosBottomSheet(
      context: context,
      title: '确认',
      content: const SizedBox(height: 300),
      dismissLabel: '完成',
      lightMaterial: false,
    );
    await tester.pumpAndSettle();
    final panel = find
        .ancestor(of: find.text('确认'), matching: find.byType(Material))
        .first;
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).width, 540);
    tester.view.physicalSize = const Size(360, 420);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('完成'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.text('确认'), findsNothing);
  });

  testWidgets('电脑分栏随缩窗收起，失去触发行的菜单关闭且不误关页面', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 700);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: OhosDeviceScope(
          device: OhosDeviceType.pc,
          child: OhosAdaptivePanes(
            showDetail: true,
            list: SizedBox(key: key),
            detail: const Text('详情'),
          ),
        ),
      ),
    );
    showOhosMenu<int>(
      context: key.currentContext!,
      anchor: key,
      items: const [OhosMenuItem(label: '操作', value: 1)],
    );
    await tester.pumpAndSettle();
    expect(find.text('操作'), findsOneWidget);
    tester.view.physicalSize = const Size(840, 640);
    await tester.pumpAndSettle();
    expect(find.text('操作'), findsOneWidget);
    tester.view.physicalSize = const Size(480, 640);
    await tester.pumpAndSettle();
    expect(find.text('操作'), findsNothing);
    expect(find.text('详情'), findsOneWidget);
  });

  testWidgets('传统布局的独立任务使用自己的弹窗导航器，默认仍走根导航器', (t) async {
    for (final scoped in [false, true]) {
      final root = GlobalKey<NavigatorState>();
      final task = GlobalKey<NavigatorState>();
      final anchor = GlobalKey();
      final navigator = Navigator(
        key: task,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => Center(child: SizedBox(key: anchor)),
        ),
      );
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: root,
          home: OhosDeviceScope(
            enabled: false,
            device: OhosDeviceType.phone,
            child: scoped ? OhosOverlayScope(child: navigator) : navigator,
          ),
        ),
      );
      final context = anchor.currentContext!;
      showOhosDialog<void>(context: context, title: '任务弹窗');
      await t.pumpAndSettle();
      expect(root.currentState!.canPop(), !scoped);
      expect(task.currentState!.canPop(), scoped);
      (scoped ? task : root).currentState!.pop();
      await t.pumpAndSettle();
      expect(find.byKey(anchor), findsOneWidget);
      expect(find.text('任务弹窗'), findsNothing);
    }
  });

  testWidgets('并列 Navigator 的弹框、侧栏和内容覆盖独立，关闭选择框不影响另一窗的编辑', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 640);
    addTearDown(tester.view.reset);
    final left = GlobalKey();
    final right = GlobalKey();
    Widget window(GlobalKey key, OhosDeviceType device) => OhosDeviceScope(
      device: device,
      child: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) =>
              Center(child: SizedBox(key: key, width: 48, height: 48)),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            SizedBox(width: 360, child: window(left, OhosDeviceType.phone)),
            Expanded(child: window(right, OhosDeviceType.pc)),
          ],
        ),
      ),
    );
    showOhosDialog<void>(
      context: right.currentContext!,
      title: '电脑',
      contentWidget: const OhosTextField(),
    );
    await tester.pumpAndSettle();
    final editor = find.byType(OhosTextField);
    await tester.enterText(editor, '独立草稿');
    expect(tester.getCenter(editor).dx, 680);
    final selection = showOhosSelectionDialog(
      context: left.currentContext!,
      title: '手机',
      options: const ['月', '日'],
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('手机')).dx, 180);
    await tester.tap(find.text('月'));
    await tester.pumpAndSettle();
    expect(await selection, 0);
    for (final type in [OhosSheetType.side, OhosSheetType.contentCover]) {
      showOhosBottomSheet(
        context: left.currentContext!,
        title: '手机',
        type: type,
        lightMaterial: false,
        content: const Text('独立面板'),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('独立面板')).right, lessThanOrEqualTo(360));
      Navigator.pop(left.currentContext!);
      await tester.pumpAndSettle();
    }
    expect(find.text('独立草稿'), findsOneWidget);
    expect(Navigator.canPop(right.currentContext!), isTrue);
    expect(Navigator.canPop(left.currentContext!), isFalse);
    Navigator.pop(right.currentContext!);
    await tester.pumpAndSettle();
    expect(find.byType(OhosAlertDialog), findsNothing);
  });

  testWidgets('同一面板调用，PC 跟随触发控件翻转，手机仍贴底，显式 center 优先', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    for (final device in OhosDeviceType.values) {
      for (final type in [null, OhosSheetType.center]) {
        for (final y in [64.0, 690.0]) {
          await tester.pumpWidget(
            MaterialApp(
              home: OhosDeviceScope(
                device: device,
                child: Stack(
                  children: [
                    Positioned(
                      top: y,
                      left: 100,
                      child: SizedBox.square(key: key, dimension: 40),
                    ),
                  ],
                ),
              ),
            ),
          );
          final context = key.currentContext!;
          showOhosBottomSheet(
            context: context,
            anchor: key,
            type: type,
            title: '详情',
            width: 320,
            height: 260,
            content: const Text('内容'),
          );
          await tester.pumpAndSettle();
          final center = tester.getCenter(find.text('内容'));
          if (type != null || device == OhosDeviceType.phone) {
            expect(center.dx, closeTo(600, 8));
            if (type == null) expect(center.dy, greaterThan(530));
          } else {
            expect(center.dx, lessThan(340));
            expect(center.dy, y == 64 ? greaterThan(104) : lessThan(690));
            tester.view.physicalSize = const Size(320, 300);
            await tester.pumpAndSettle();
            expect(
              tester.getRect(find.text('内容')).center.dx,
              inInclusiveRange(0, 320),
            );
            tester.view.physicalSize = const Size(1200, 800);
            await tester.pumpAndSettle();
          }
          Navigator.pop(context);
          await tester.pumpAndSettle();
        }
      }
    }
  });
}
