import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/pages/layout_page.dart';
import 'package:ohos_ui_example/pages/motion_page.dart';

Future<void> _launch(
  WidgetTester tester, {
  double width = 360,
  OhosThemeData? theme,
  bool reduce = false,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 780));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    OhosTheme(
      data: theme ?? OhosThemeData.light(),
      child: OhosDeviceScope(
        device: width == 920 ? OhosDeviceType.pc : OhosDeviceType.phone,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
            child: child!,
          ),
          home: const LayoutPage(),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开沿岸手记'));
  await tester.pumpAndSettle();
  expect(find.byType(MotionPage), findsOneWidget);
}

Future<void> _back(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
  expect(find.text('沿岸手记'), findsOneWidget);
}

void main() {
  testWidgets('共享元素和容器可正反飞行、下拉返回，中途返回后可再次打开', (t) async {
    await _launch(t);
    for (final name in ['共享元素', '共享容器']) {
      await t.tap(find.text(name));
      await t.pump();
      await t.pump(const Duration(milliseconds: 110));
      await _back(t);
      await t.tap(find.text(name));
      await t.pumpAndSettle();
      expect(find.text('照片预览'), findsOneWidget);
      await t.drag(find.byType(OhosGestureTransition), const Offset(0, 240));
      await t.pumpAndSettle();
      expect(find.text('沿岸手记'), findsOneWidget);
    }
    await t.tap(find.byTooltip('切换照片'));
    await t.pump(const Duration(milliseconds: 60));
    await t.tap(find.byTooltip('切换照片'));
    await t.pumpAndSettle();
    expect(find.text('日落海崖'), findsOneWidget);
  });

  testWidgets('共享搜索框与图标独立进入，输入过滤并取消', (t) async {
    await _launch(t, width: 920, theme: OhosThemeData.dark());
    for (final shared in [true, false]) {
      await t.tap(
        shared
            ? find.byKey(const ValueKey('motion-search'))
            : find.byTooltip('从图标搜索'),
      );
      await t.pumpAndSettle();
      expect(find.text('查找手记'), findsOneWidget);
      expect(
        find.byType(OhosSharedElement),
        shared ? findsOneWidget : findsNothing,
      );
      await t.enterText(find.byType(TextField), '渔村');
      await t.pumpAndSettle();
      expect(find.text('渔村午后'), findsOneWidget);
      expect(find.text('蓝色渔船'), findsNothing);
      await t.tap(find.text('取消'));
      await t.pumpAndSettle();
      expect(find.text('沿岸手记'), findsOneWidget);
    }
  });

  testWidgets('编辑保存、三种新建入口、分组进场与取消', (t) async {
    await _launch(t);
    await t.tap(find.text('礁岛灯塔'));
    await t.pumpAndSettle();
    expect(find.text('编辑手记'), findsOneWidget);
    await t.enterText(find.byType(TextField), '潮水');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('确认'));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 3));
    expect(find.text('潮水'), findsOneWidget);
    for (final name in ['底部新建', '侧边新建', '层级新建']) {
      await Scrollable.ensureVisible(t.element(find.text(name)), alignment: .9);
      await t.tap(find.text(name));
      await t.pumpAndSettle();
      expect(find.text('新建手记'), findsOneWidget);
      await _back(t);
    }
    await t.tap(find.text('全部手记'));
    await t.pumpAndSettle();
    expect(find.byType(OhosSliverAppBar), findsOneWidget);
    expect(find.text('潮水'), findsOneWidget);
    await _back(t);
  });

  for (final dark in [true, false]) {
    testWidgets('窄窗墨屏不产生飞行层 dark=$dark', (t) async {
      await _launch(
        t,
        width: 320,
        theme: OhosThemeData.ink(
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
      );
      await t.tap(find.text('共享容器'));
      await t.pump();
      await t.pump();
      expect(find.text('照片预览'), findsOneWidget);
      await _back(t);
    });
  }
  testWidgets('共享容器每段可见，正反向采集关键帧', (t) async {
    const output = String.fromEnvironment('MOTION_CAPTURE');
    const font = String.fromEnvironment('SCENE_FONT');
    const icons = String.fromEnvironment('SCENE_ICON_FONT');
    if (output.isNotEmpty) {
      for (final (family, file) in [
        ('MotionFont', font),
        ('MaterialIcons', icons),
      ]) {
        if (file.isEmpty) continue;
        await (FontLoader(family)..addFont(
              Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
            ))
            .load();
      }
    }
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 780);
    addTearDown(t.view.reset);
    final key = GlobalKey();
    final theme = OhosThemeData.light(
      fontFamily: font.isEmpty ? null : 'MotionFont',
    );
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: OhosTheme(
          data: theme,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: theme.typography.fontFamily),
            home: const MotionPage(),
          ),
        ),
      ),
    );
    if (output.isNotEmpty) {
      final context = t.element(find.byType(MotionPage));
      await t.runAsync(() async {
        for (var i = 0; i < 2; i++) {
          await precacheImage(
            AssetImage('assets/scenes/coast_$i.jpg'),
            context,
          );
        }
      });
    }
    await t.pumpAndSettle();
    Future<void> capture(String name) async {
      if (output.isEmpty) return;
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        try {
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          final file = File('$output/$name.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(data.buffer.asUint8List());
        } finally {
          image.dispose();
        }
      });
    }

    await capture('00-start');
    await t.tap(find.text('共享容器'));
    for (final direction in ['push', 'pop']) {
      await t.pump();
      for (final ms in [70, 140, 210, 280]) {
        await t.pump(const Duration(milliseconds: 70));
        expect(find.byType(OhosSharedContainer), findsNWidgets(2));
        await capture('$direction-$ms');
      }
      await t.pumpAndSettle();
      expect(find.byType(OhosSharedContainer), findsOneWidget);
      if (direction == 'push') {
        await capture('01-preview');
        await t.binding.handlePopRoute();
      }
    }
    await capture('02-rest');
  });
}
