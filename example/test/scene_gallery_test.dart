import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/example_qr_code.dart';
import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/scenes/scene_gallery.dart';

const _captureDirectory = String.fromEnvironment('SCENE_CAPTURE');
const _captureFont = String.fromEnvironment('SCENE_FONT');
const _iconFont = String.fromEnvironment('SCENE_ICON_FONT');

Widget _host(Widget child, OhosThemeData theme, {double scale = 1}) =>
    OhosTheme(
      data: theme,
      child: MaterialApp(
        theme: ThemeData(fontFamily: theme.typography.fontFamily),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: child,
      ),
    );

void main() {
  test('场景中的 42 个主控件与视觉对照一一对应', () {
    final controls = SceneGallery.scenes
        .expand((scene) => scene.controls)
        .toList();
    final file = File('../doc/visual/review.json');
    final review = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    expect(controls, unorderedEquals(review.keys));
  });

  for (final scene in SceneGallery.scenes) {
    testWidgets('${scene.title} 可在窄窗、大字、横屏和平板展示', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (size, theme, scale) in [
        (const Size(320, 680), OhosThemeData.light(), 1.3),
        (const Size(800, 360), OhosThemeData.dark(), 1.15),
        (const Size(840, 960), OhosThemeData.ink(), 1.3),
        (
          const Size(360, 780),
          OhosThemeData.ink(brightness: Brightness.dark),
          1.15,
        ),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(_host(scene.body, theme, scale: scale));
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text(scene.title), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '${scene.title} $size');
        for (int screen = 0; screen < 4; screen++) {
          final scrolls = find.byType(Scrollable);
          if (scrolls.evaluate().isEmpty) break;
          await tester.drag(scrolls.first, const Offset(0, -180));
          await tester.pump(const Duration(milliseconds: 350));
          expect(
            tester.takeException(),
            isNull,
            reason: '${scene.title} $size',
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets('首页进入相册，移除后可以撤销恢复', (tester) async {
    await tester.pumpWidget(const OhosUiGalleryApp());
    await tester.tap(find.text('场景演示'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('沿岸相册'));
    await tester.pumpAndSettle();
    expect(find.text('已选 1 张'), findsOneWidget);
    await tester.tap(find.text('移除'));
    await tester.pumpAndSettle();
    expect(find.text('已选 0 张'), findsOneWidget);
    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('选择礁岛灯塔').hitTestable(), findsOneWidget);
  });

  testWidgets('通讯录筛选、清空和新建', (tester) async {
    final scene = SceneGallery.scenes.firstWhere((s) => s.title == '岛上通讯录');
    await tester.pumpWidget(_host(scene.body, OhosThemeData.light()));
    await tester.enterText(find.byType(EditableText), '白晓');
    await tester.pumpAndSettle();
    expect(find.text('白晓'), findsAtLeastNWidgets(1));
    expect(find.text('安宁'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('clear')));
    await tester.pumpAndSettle();
    expect(find.text('安宁'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('添加联系人'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(OhosTextField).first, '唐海');
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '唐海');
    await tester.pumpAndSettle();
    expect(find.text('唐海'), findsNWidgets(2));
  });

  testWidgets('路线封面和收藏页签共享当前状态', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(SceneGallery.scenes[0].body, OhosThemeData.light()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('查看封面地点'));
    await tester.pumpAndSettle();
    expect(find.text('海岸步道 · 步行约 35 分钟'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    final photos = find.bySemanticsLabel('收藏地点').hitTestable();
    await tester.tap(photos.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('收藏').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('我的收藏'), findsOneWidget);
    expect(find.bySemanticsLabel('取消收藏'), findsOneWidget);
  });

  testWidgets('相册工具栏可打开分享面板和真实二维码', (tester) async {
    await tester.pumpWidget(
      _host(SceneGallery.scenes[1].body, OhosThemeData.light()),
    );
    await tester.tap(find.text('分享'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('显示分享码'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ExampleQrCode>(find.byType(ExampleQrCode)).data,
      'harmony_ui:coast:0',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('手记长按编辑文字出现选择菜单，并能打开调色面板', (tester) async {
    await tester.pumpWidget(
      _host(SceneGallery.scenes[5].body, OhosThemeData.light()),
    );
    await tester.tap(find.bySemanticsLabel('编辑文字'));
    await tester.pumpAndSettle();
    final field = find.byType(OhosTextField);
    await tester.ensureVisible(field);
    await tester.longPress(field);
    await tester.pumpAndSettle();
    expect(find.byType(OhosSelectionToolbar), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('选择标题颜色'));
    await tester.pumpAndSettle();
    expect(find.byType(OhosColorPicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320vp 大字日期滚轮取消回滚，确定后写回', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.reset);
    final booking = SceneGallery.scenes.firstWhere(
      (scene) => scene.title == '海湾船票',
    );
    await tester.pumpWidget(
      _host(booking.body, OhosThemeData.light(), scale: 1.3),
    );
    final entry = find.text('出发日');
    for (final confirm in [false, true]) {
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      final picker = find.byType(OhosDatePicker);
      expect(picker, findsOneWidget);
      final initial = tester.widget<OhosDatePicker>(picker).day;
      final wheels = find.descendant(
        of: picker,
        matching: find.byType(ListWheelScrollView),
      );
      expect(wheels, findsNWidgets(3));
      await tester.drag(wheels.last, const Offset(0, -55));
      await tester.pumpAndSettle();
      final day = tester.widget<OhosDatePicker>(picker).day;
      expect(day, isNot(initial));
      await tester.tap(find.text(confirm ? '确定' : '取消'));
      await tester.pumpAndSettle();
      expect(find.text('2028年5月${confirm ? day : initial}日'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('场景截图采集', (tester) async {
    final out = Directory(_captureDirectory)..createSync(recursive: true);
    for (final (family, path) in [
      ('SceneFont', _captureFont),
      ('MaterialIcons', _iconFont),
    ]) {
      if (path.isNotEmpty) {
        await (FontLoader(family)..addFont(
              Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
            ))
            .load();
      }
    }
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    for (final (index, scene) in SceneGallery.scenes.indexed) {
      final key = GlobalKey();
      await tester.pumpWidget(
        _host(
          RepaintBoundary(key: key, child: scene.body),
          OhosThemeData.light(
            fontFamily: _captureFont.isEmpty ? null : 'SceneFont',
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() async {
        // Wait for the bundled gallery photos to decode before capturing.
        final context = key.currentContext!;
        for (int i = 0; i < 6; i++) {
          await precacheImage(
            AssetImage('assets/scenes/coast_$i.jpg'),
            context,
          );
        }
      });
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        try {
          final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
          await File(
            '${out.path}/scene_$index.png',
          ).writeAsBytes(png.buffer.asUint8List());
        } finally {
          image.dispose();
        }
      });
    }
  }, skip: _captureDirectory.isEmpty);
}
