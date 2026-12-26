import 'package:flutter/gestures.dart';
import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/pages/adaptive_workspace_page.dart';

Future<void> _open(
  WidgetTester tester,
  OhosDeviceType device,
  Size size, {
  OhosThemeData? theme,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    OhosTheme(
      data: theme ?? OhosThemeData.light(),
      child: MaterialApp(home: AdaptiveWorkspacePage(initialDevice: device)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _shortcut(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  LogicalKeyboardKey key,
) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

void main() {
  final item = find.byKey(const ValueKey('file-0'));
  final editor = find.descendant(
    of: find.byType(OhosTextField),
    matching: find.byType(EditableText),
  );
  testWidgets('手机长按改名，搜索与草稿跨旋转保留，保存后撤销，返回列表', (tester) async {
    await _open(tester, OhosDeviceType.phone, const Size(360, 780));
    await tester.enterText(find.byType(OhosSearchBar), '设计');
    await tester.pumpAndSettle();
    await tester.longPress(item);
    await tester.pumpAndSettle();
    await tester.tap(find.text('重命名').last);
    await tester.pumpAndSettle();
    await tester.enterText(editor, '设计周报');
    tester.view.physicalSize = const Size(780, 360);
    tester.view.padding = const FakeViewPadding(left: 36);
    tester.view.viewInsets = const FakeViewPadding(bottom: 166);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
    expect(tester.getBottomLeft(find.text('保存')).dy, lessThan(194));
    await tester.tap(find.text('保存'));
    tester.view.resetViewInsets();
    tester.view.resetPadding();
    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpAndSettle();
    expect(find.text('设计周报'), findsOneWidget);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(item, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(item, findsOneWidget);
    expect(find.text('设计'), findsOneWidget);
    await tester.tap(find.byTooltip('撤销重命名'));
    await tester.pumpAndSettle();
    expect(find.text('设计周报'), findsNothing);
    expect(find.text('设计规范'), findsOneWidget);
  });

  testWidgets('电脑鼠标次键改名，跨三档窗口保存一次，选中和搜索结果同步', (tester) async {
    await _open(tester, OhosDeviceType.pc, const Size(1200, 800));
    await tester.tap(
      item,
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('重命名').last);
    await tester.pumpAndSettle();
    await tester.enterText(editor, '工作记录');
    final field = tester.widget<EditableText>(editor);
    field.controller.selection = const TextSelection.collapsed(offset: 2);
    for (final w in [840, 480, 1200]) {
      tester.view.physicalSize = Size(w.toDouble(), 640);
      await tester.pumpAndSettle();
      final current = tester.widget<EditableText>(editor);
      expect(current.focusNode.hasFocus, isTrue);
      expect(current.controller.text, '工作记录');
      expect(current.controller.selection.baseOffset, 2);
    }
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('工作记录'), findsNWidgets(2));
    expect(tester.widget<OhosListTile>(item).focusNode!.hasFocus, isTrue);
    await tester.tap(find.byTooltip('撤销重命名'));
    await tester.pumpAndSettle();
    expect(find.text('设计规范'), findsNWidgets(2));
  });

  for (final (label, theme) in [
    ('light', OhosThemeData.light()),
    ('dark', OhosThemeData.dark()),
    ('ink', OhosThemeData.ink()),
    ('inkDark', OhosThemeData.ink(brightness: Brightness.dark)),
  ]) {
    testWidgets('电脑纯键盘搜索、菜单、改名与回焦 $label', (tester) async {
      await _open(
        tester,
        OhosDeviceType.pc,
        const Size(480, 640),
        theme: theme,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _shortcut(
        tester,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.keyF,
      );
      expect(
        tester
            .widget<OhosSearchBar>(find.byType(OhosSearchBar))
            .focusNode!
            .hasFocus,
        isTrue,
      );
      tester.testTextInput.enterText('设计');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(tester.widget<OhosListTile>(item).focusNode!.hasFocus, isTrue);
      await _shortcut(
        tester,
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.f10,
      );
      expect(find.text('重命名'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(editor, findsOneWidget);
      tester.testTextInput.enterText('设计任务');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('设计任务'), findsOneWidget);
      expect(tester.widget<OhosListTile>(item).focusNode!.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(item, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(item, findsOneWidget);
    });
  }

  testWidgets('预览切换不重置列表，校验空名称、重名和取消不修改资料', (tester) async {
    await _open(tester, OhosDeviceType.phone, const Size(1200, 800));
    await tester.enterText(find.byType(OhosSearchBar), '设计');
    await tester.pumpAndSettle();
    await tester.tap(find.text('手机'));
    await tester.pumpAndSettle();
    expect(find.text('PC'), findsOneWidget);
    expect(find.text('设计'), findsOneWidget);
    expect(find.text('动效设计'), findsOneWidget);
    await tester.tap(find.byTooltip('更多操作').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('重命名'));
    await tester.pumpAndSettle();
    for (final (name, error) in [('  ', '请输入名称'), ('动效设计', '名称已存在')]) {
      await tester.enterText(editor, name);
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text(error), findsOneWidget);
    }
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('设计规范'), findsNWidgets(2));
    expect(find.byTooltip('撤销重命名'), findsNothing);
  });

  testWidgets('嵌入与短窗覆盖两端、双倍字、RTL 和减动', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final device in OhosDeviceType.values) {
      for (final scale in [1.3, 2.0]) {
        for (final width in [
          319,
          320,
          321,
          360,
          599,
          600,
          601,
          839,
          840,
          841,
          1439,
          1440,
          1441,
        ]) {
          tester.view.physicalSize = Size(width.toDouble(), 240);
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true,
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              ),
              home: AdaptiveWorkspacePage(
                key: ValueKey(device),
                initialDevice: device,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$device $scale $width',
          );
        }
      }
    }
  });

  testWidgets('缩窗后恢复滚动位置与选中条目，Esc 先关闭菜单', (tester) async {
    await _open(tester, OhosDeviceType.pc, const Size(1200, 420));
    final bottom = find.byKey(const ValueKey('file-8'));
    await tester.ensureVisible(bottom);
    await tester.pumpAndSettle();
    await tester.tap(bottom);
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(bottom).dy;
    await tester.tap(
      bottom,
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('重命名'), findsNothing);
    for (final w in [840, 480, 1200]) {
      tester.view.physicalSize = Size(w.toDouble(), 420);
      await tester.pumpAndSettle();
      if (w == 480) expect(find.text('评审纪要'), findsOneWidget);
    }
    expect(tester.widget<OhosListTile>(bottom).selected, isTrue);
    expect(tester.getTopLeft(bottom).dy, top);
  });

  testWidgets('从画廊进入适配示例，切换设备后退出不影响画廊', (tester) async {
    await tester.pumpWidget(const OhosUiGalleryApp());
    await tester.pumpAndSettle();
    final entry = find.text('手机与电脑');
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.text('手机'), findsOneWidget);
    await tester.tap(find.text('手机'));
    await tester.pumpAndSettle();
    expect(find.text('PC'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(entry, findsOneWidget);
    expect(OhosDeviceScope.deviceOf(tester.element(entry)), isNull);
  });
}
