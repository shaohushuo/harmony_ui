import 'dart:ui' show FrameTiming;
import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/desktop/desktop_page.dart';
import 'package:ohos_ui_example/desktop/experience.dart';
import 'package:ohos_ui_example/desktop/light_page.dart';
import 'package:ohos_ui_example/desktop/settings_page.dart';
import 'package:ohos_ui_example/pages/motion_page.dart';

Future<void> launch(
  WidgetTester t, {
  String device = 'phone',
  Size size = const Size(390, 844),
  ValueChanged<String>? onPage,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    OhosUiGalleryApp(device: device, onPage: onPage, home: const DesktopPage()),
  );
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.tap(f.hitTestable().first);
  await t.pumpAndSettle();
}

Finder app(String name) => find.byKey(ValueKey('app-$name'));
void main() {
  test('按真实刷新率计算帧预算，空样本不报告结果', () {
    FrameTiming frame(int build, int raster) => FrameTiming(
      vsyncStart: 0,
      buildStart: 0,
      buildFinish: build,
      rasterStart: build,
      rasterFinish: build + raster,
      rasterFinishWallTime: build + raster,
    );
    final batch = [
      frame(7000, 7500),
      frame(10000, 10000),
      frame(8000, 12000),
      frame(17000, 8000),
    ];
    for (final (rate, count) in [(60.0, 1), (90.0, 2), (120.0, 3)]) {
      final report = summarizeFrames(batch, rate);
      expect(report['overBudget'], count);
      expect(report['worstMs'], 17);
    }
    expect(summarizeFrames([], 60), isEmpty);
    expect(summarizeFrames(batch, 0), isEmpty);
  });
  testWidgets('手机桌面四列排布，大字下可搜索并切换主题', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await launch(t, size: const Size(320, 650));
    expect(find.text('8 个场景'), findsOneWidget);
    expect(
      t.getCenter(app('完整画廊')).dy,
      closeTo(t.getCenter(app('体验设置')).dy, 1),
    );
    expect(
      t.getCenter(app('动效与转场')).dx,
      closeTo(t.getCenter(app('完整画廊')).dx, 1),
    );
    await tap(t, find.byTooltip('全部功能'));
    await tap(t, find.byTooltip('关闭'));
    await tap(t, find.byTooltip('切换外观'));
    await tap(t, find.byTooltip('切换外观'));
    expect(t.takeException(), isNull);
  });

  testWidgets('通过动效目录定位列表并重排、移除、插入', (t) async {
    await launch(t);
    await tap(t, app('动效与转场'));
    await tap(t, find.text('动效目录').first);
    final entry = find.text('列表增删与重排').last;
    await t.drag(find.byType(ListView).last, const Offset(0, -290));
    await t.pumpAndSettle();
    await tap(t, entry);
    await tap(t, find.text('重排'));
    expect(
      t.getTopLeft(find.text('海岸记录 2')).dy,
      lessThan(t.getTopLeft(find.text('海岸记录 1')).dy),
    );
    await tap(t, find.text('移除'));
    expect(find.text('海岸记录 2'), findsNothing);
    await tap(t, find.text('插入'));
    expect(find.text('海岸记录 4'), findsOneWidget);
  });

  for (final (device, w, h) in [
    ('phone', 320, 650),
    ('fold', 765, 790),
    ('tablet', 1200, 800),
    ('pc', 1320, 800),
    ('tv', 1536, 864),
    ('car', 1280, 640),
    ('phone', 800, 360),
  ]) {
    testWidgets('桌面 $device $w × $h', (t) async {
      await launch(t, device: device, size: Size(w.toDouble(), h.toDouble()));
      if (device == 'car') {
        expect(app('完整画廊'), findsNothing);
        await t.longPress(app('智能座舱'));
        await t.pumpAndSettle();
        expect(find.text('全部功能'), findsNothing);
        // Without a long-press action the release opens the one allowed app.
        expect(find.byTooltip('返回桌面'), findsOneWidget);
        expect(find.byTooltip('最近任务'), findsNothing);
        await tap(t, find.byTooltip('返回桌面'));
        await tap(t, find.textContaining('切换至驻车'));
      }
      expect(app('完整画廊'), findsOneWidget);
      await tap(t, app('完整画廊'));
      expect(find.byType(HomePage), findsOneWidget);
      if (device == 'pc') {
        await tap(t, find.byTooltip('切换窗口大小'));
        expect(t.getSize(find.byType(HomePage)).width, lessThan(w));
        await tap(t, find.byTooltip('最小化'));
      } else {
        await tap(t, find.byTooltip('返回桌面'));
      }
      expect(find.byType(HomePage), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
  for (final size in const [
    Size(360, 466),
    Size(736, 466),
    Size(747, 753),
    Size(1137, 737),
  ]) {
    testWidgets('折叠屏沿用手机卡片与四列布局 $size', (t) async {
      await launch(t, device: 'fold', size: size);
      expect(find.text('8 个场景'), findsOneWidget);
      expect(
        t.getCenter(app('完整画廊')).dy,
        closeTo(t.getCenter(app('体验设置')).dy, 1),
      );
      expect(
        t.getCenter(app('动效与转场')).dx,
        closeTo(t.getCenter(app('完整画廊')).dx, 1),
      );
      expect(app('体验设置').hitTestable(), findsOneWidget);
      expect(find.byTooltip('全局搜索').hitTestable(), findsOneWidget);
    });
  }
  testWidgets('电脑保留桌面菜单，移除重复的快捷栏', (t) async {
    await launch(t, device: 'pc', size: const Size(1320, 800));
    expect(find.byTooltip('最近任务'), findsNothing);
    await tap(t, find.byTooltip('桌面菜单'));
    for (final name in ['全部功能', '全局搜索', '应用文件夹', '最近任务', '切换外观']) {
      expect(find.text(name), findsWidgets);
    }
    await tap(t, find.text('应用文件夹'));
    expect(find.text('应用文件夹'), findsOneWidget);
    expect(find.byTooltip('关闭'), findsOneWidget);
  });
  testWidgets('平板从日历进入船票场景，回桌面后可恢复任务', (t) async {
    final pages = <String>[];
    await launch(
      t,
      device: 'tablet',
      size: const Size(1200, 800),
      onPage: pages.add,
    );
    expect(find.text('常用场景'), findsOneWidget);
    await tap(t, find.byTooltip('打开海湾船票日历'));
    expect(pages.last, contains('船票'));
    await tap(t, find.byTooltip('返回桌面'));
    await tap(t, find.byTooltip('最近任务'));
    expect(find.textContaining('船票'), findsWidgets);
  });
  testWidgets('智慧屏用遥控器确认放映室', (t) async {
    final pages = <String>[];
    await launch(
      t,
      device: 'tv',
      size: const Size(1536, 864),
      onPage: pages.add,
    );
    expect(find.text('海岸放映室'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.select);
    await t.pumpAndSettle();
    expect(pages.last, '智慧屏');
    await tap(t, find.byTooltip('返回桌面'));
    expect(pages.last, '体验桌面');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(pages.last, contains('相册'));
  });
  testWidgets('车机行驶时仅保留基础操作，驻车可用控制中心', (t) async {
    await launch(t, device: 'car', size: const Size(1280, 720));
    expect(find.text('25.0°'), findsNWidgets(2));
    await tap(t, find.byTooltip('下一台'));
    expect(find.text('城市漫游'), findsOneWidget);
    await tap(t, find.byTooltip('主驾升温'));
    expect(find.text('25.5°'), findsOneWidget);
    expect(find.text('25.0°'), findsOneWidget);
    expect(find.byTooltip('控制中心').hitTestable(), findsNothing);
    await tap(t, find.textContaining('切换至驻车'));
    await tap(t, find.byTooltip('控制中心'));
    await tap(t, find.widgetWithText(FilledButton, '驾驶模式'));
    await tap(t, find.text('运动'));
    expect(find.text('运动'), findsOneWidget);
    await tap(t, find.textContaining('切换至行驶'));
    expect(app('完整画廊'), findsNothing);
    expect(find.byTooltip('最近任务'), findsNothing);
  });
  testWidgets('车机主屏的导航、电台和除雾快捷方式与底栏同步', (t) async {
    await launch(t, device: 'car', size: const Size(1280, 720));
    final turn = find.text('右转进入滨海大道');
    expect(t.getBottomRight(turn).dx, lessThan(320));
    expect(t.getBottomRight(turn).dy, lessThan(t.getTopLeft(app('智能座舱')).dy));
    await tap(t, find.text('收起导航'));
    expect(turn, findsNothing);
    await tap(t, find.byTooltip('显示导航'));
    expect(turn, findsOneWidget);
    await tap(t, find.text('播放电台'));
    expect(find.byTooltip('暂停'), findsOneWidget);
    await tap(t, find.byTooltip('暂停电台'));
    expect(find.byTooltip('播放'), findsOneWidget);
    await tap(t, find.text('前窗除雾'));
    await tap(t, find.byTooltip('关闭除雾'));
    expect(find.text('前窗除雾'), findsOneWidget);
    await tap(t, find.byTooltip('开启制冷'));
    await tap(t, find.byTooltip('关闭内循环'));
    expect(find.byTooltip('关闭制冷'), findsOneWidget);
    expect(find.byTooltip('开启内循环'), findsOneWidget);
    expect(app('动效与转场'), findsNothing);
    await tap(t, find.textContaining('切换至驻车'));
    expect(app('动效与转场').hitTestable(), findsOneWidget);
    await tap(t, find.byTooltip('控制中心'));
    await tap(t, find.widgetWithText(FilledButton, '桌面编辑'));
    await tap(t, find.text('海岸蓝'));
    await t.longPressAt(const Offset(960, 200));
    await t.pumpAndSettle();
    await tap(t, find.text('暮色花田'));
    expect(turn, findsOneWidget);
  });
  testWidgets('车机大字号下驻车入口可用，返回行驶状态时收起', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.45;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await launch(t, device: 'car', size: const Size(1280, 720));
    await tap(t, find.textContaining('切换至驻车'));
    expect(app('完整画廊').hitTestable(), findsOneWidget);
    expect(app('动效与转场').hitTestable(), findsOneWidget);
    await tap(t, find.textContaining('切换至行驶'));
    expect(app('动效与转场'), findsNothing);
    expect(t.takeException(), isNull);
  });
  for (final (device, size) in const [
    ('tablet', Size(390, 780)),
    ('tablet', Size(800, 1148)),
    ('tv', Size(520, 500)),
    ('car', Size(1280, 640)),
  ]) {
    testWidgets('大字体 $device $size', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.35;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await launch(t, device: device, size: size);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('应用导航同步文档，切换任务保留编辑状态', (t) async {
    final pages = <String>[];
    await launch(t, onPage: pages.add);
    await tap(t, app('完整画廊'));
    await tap(t, find.text('动效与转场'));
    expect(pages.last, '动效与转场');
    await tap(t, find.text('礁岛灯塔'));
    await t.enterText(find.byType(TextField), '保留草稿');
    await tap(t, find.byTooltip('返回桌面'));
    expect(pages.last, '体验桌面');
    await tap(t, find.byTooltip('最近任务'));
    await tap(t, find.text('完整画廊'));
    expect(find.text('保留草稿'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(MotionPage), findsOneWidget);
    await tap(t, find.byTooltip('后退'));
    expect(pages.last, '完整画廊');
  });
  testWidgets('场景分段在任务恢复和页面返回时同步，根弹窗不改变文档', (t) async {
    final pages = <String>[];
    final root = ExampleObserver(pages.add, fallback: '体验桌面');
    await t.pumpWidget(
      OhosUiGalleryApp(
        device: 'phone',
        onPage: pages.add,
        observers: [root],
        home: const DesktopPage(),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, app('场景演示'));
    await tap(t, find.text('完整画廊'));
    expect(pages.last, '完整画廊');
    await tap(t, find.text('动效与转场').last);
    expect(pages.last, '动效与转场');
    await tap(t, find.byTooltip('后退'));
    expect(pages.last, '完整画廊');
    showDialog<void>(
      context: t.element(find.byType(DesktopPage)),
      builder: (_) => const AlertDialog(title: Text('弹窗')),
    );
    await t.pumpAndSettle();
    expect(pages.last, '完整画廊');
    root.navigator!.pop();
    await t.pumpAndSettle();
    expect(pages.last, '完整画廊');
    await tap(t, find.byTooltip('返回桌面'));
    await tap(t, app('场景演示'));
    expect(pages.last, '完整画廊');
  });
  testWidgets('平板动效中心弹窗在当前任务内关闭并保留源码定位', (t) async {
    await launch(t, device: 'tablet', size: const Size(900, 800));
    await tap(t, app('动效与转场'));
    final target = find.byKey(const ValueKey('sample:showOhosDialog'));
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await tap(t, target);
    expect(find.text('照片信息'), findsOneWidget);
    await tap(t, find.text('知道了'));
    expect(find.text('照片信息'), findsNothing);
    expect(find.byType(MotionPage), findsOneWidget);
    expect(target, findsOneWidget);
  });
  testWidgets('搜索控件、文件夹、长按菜单和滑屏', (t) async {
    await launch(t);
    await tap(t, find.byTooltip('全局搜索'));
    await t.enterText(find.byType(TextField), '二维码');
    await t.pumpAndSettle();
    await tap(t, find.text('二维码').last);
    await tap(t, find.byTooltip('返回桌面'));
    await tap(t, find.byTooltip('应用文件夹'));
    await tap(t, find.text('沿岸相册'));
    await tap(t, find.byTooltip('返回桌面'));
    await t.longPress(app('动效与转场'));
    await t.pumpAndSettle();
    await tap(t, find.text('打开动效中心'));
    expect(find.byType(MotionPage), findsOneWidget);
    await tap(t, find.byTooltip('返回桌面'));
    await t.drag(find.byType(PageView).first, const Offset(-340, 0));
    await t.pumpAndSettle();
    expect(app('沿岸相册').hitTestable(), findsOneWidget);
  });
  testWidgets('光感、动效和设置跨应用生效', (t) async {
    await launch(t);
    await tap(t, app('沉浸光感'));
    expect(find.byType(LightPage), findsOneWidget);
    await tap(t, find.text('强'));
    await tap(t, find.byTooltip('返回桌面'));
    await tap(t, app('体验设置'));
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(
      OhosMotionScope.maybeOf(
        t.element(find.byType(SettingsPage)),
      )!.lightStrength,
      OhosLightStrength.strong,
    );
    await t.ensureVisible(find.text('减少动态效果'));
    await tap(t, find.byType(OhosSwitch).first);
    expect(OhosMotion.enabledOf(t.element(find.byType(SettingsPage))), isFalse);
  });
}
