import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/example_qr_code.dart';
import 'package:ohos_ui_example/scenes/scene_gallery.dart';

const _directory = String.fromEnvironment('SCENE_CAPTURE');
const _font = String.fromEnvironment('SCENE_FONT');
const _icons = String.fromEnvironment('SCENE_ICON_FONT');

void main() {
  testWidgets('按控件采集场景中的实际状态', (tester) async {
    final collector = _SceneCollector(tester);
    await collector.setup();
    final previousShadows = debugDisableShadows;
    debugDisableShadows = false;
    try {
      for (final scene in SceneGallery.scenes) {
        await collector.open(scene);
        switch (scene.title) {
          case '岛屿散步':
            await collector.shot('bottomtab');
            await collector.tap(find.text('山间小径'));
            await collector.shot('chipsgroup');
            await collector.tap(find.text('全部路线'));
            await collector.tap(find.text('只看海边'));
            await collector.shot('chips');
            await collector.tap(find.text('只看海边'));
            await tester.drag(find.byType(PageView), const Offset(-240, 0));
            await tester.pumpAndSettle();
            await collector.shot(
              'swiper',
              target: find.byType(OhosPageIndicator),
            );
            await collector.shot('subheader', target: find.text('查看封面地点'));
            await collector.tap(find.text('查看封面地点'));
            await collector.shot(
              'bindsheet',
              target: find.text('海岸步道 · 步行约 35 分钟'),
            );
            await collector.close();
            await collector.tap(find.bySemanticsLabel('离线指南'));
            await collector.shot('popup', target: find.textContaining('收藏地点后'));
            await tester.pump(const Duration(seconds: 4));
            await tester.pumpAndSettle();
            await collector.tap(
              find.bySemanticsLabel('收藏地点').hitTestable().first,
            );
            await collector.shot('badge', target: find.byType(OhosBadge));
          case '沿岸相册':
            await collector.shot('image');
            await collector.shot('blank');
            await collector.shot('togglebutton');
            await collector.shot('toolbar');
            await collector.tap(find.bySemanticsLabel('相册菜单'));
            await collector.shot('menu', target: find.text('最新拍摄'));
            await collector.close();
            await collector.tap(find.text('分享'));
            await collector.tap(find.text('显示分享码'));
            await collector.shot('qrcode', target: find.byType(ExampleQrCode));
            await collector.close();
            await collector.tap(find.text('移除'));
            await collector.shot('component_snackbar', target: find.text('撤销'));
            await collector.tap(find.text('撤销'));
          case '阅读显示':
            await collector.shot('titlebar');
            await collector.shot('button', target: find.text('保存偏好'));
            await collector.shot('radio', target: find.byType(OhosRadioGroup));
            await collector.tap(find.byType(OhosSwitch).first);
            await collector.shot('toggleswitch', target: find.text('定时调整'));
            await collector.tap(find.byType(OhosCheckbox));
            await collector.shot('checkbox', target: find.byType(OhosCheckbox));
            await collector.shot('list', target: find.text('柔和色彩'));
            final list = find.descendant(
              of: find.byType(OhosScrollbar),
              matching: find.byType(Scrollable),
            );
            await tester.drag(list, const Offset(0, -118));
            await tester.pump(const Duration(milliseconds: 200));
            await collector.shot(
              'scrollbar',
              target: find.byType(OhosScrollbar),
            );
            await collector.tap(find.text('图案锁演示'));
            final lock = find.byType(OhosPatternLock);
            final grid = tester.getRect(lock);
            final dot = grid.topLeft + Offset(grid.width / 4, grid.height / 4);
            final gesture = await tester.startGesture(dot);
            await tester.pump();
            await gesture.moveBy(Offset(grid.width / 4, 0));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 180));
            await collector.shot('patternlock', target: lock);
            await gesture.cancel();
            await collector.close();
            await collector.tap(find.text('清理预览缓存'));
            await collector.shot(
              'dialog',
              target: find.byType(OhosAlertDialog),
            );
            await collector.close();
            await collector.tap(find.text('保存偏好'));
            await collector.shot('toast', target: find.text('显示偏好已保存'));
          case '岛上通讯录':
            final indexer = find.byType(OhosAlphabetIndexer);
            final rect = tester.getRect(indexer);
            final drag = await tester.startGesture(
              rect.topCenter + const Offset(0, 12),
            );
            await drag.moveBy(const Offset(0, 110));
            await tester.pump();
            await drag.moveBy(const Offset(0, 30));
            await tester.pump(const Duration(milliseconds: 160));
            await collector.shot('alphabetindexer', target: indexer);
            await drag.up();
            await tester.pumpAndSettle();
            await collector.tap(find.text('星标'));
            await collector.shot('segmentbutton');
            await collector.tap(find.text('所有联系人'));
            await tester.enterText(find.byType(EditableText), '白晓');
            await tester.pump(const Duration(milliseconds: 240));
            await collector.shot(
              'search',
              target: find.byKey(const ValueKey('clear')),
            );
            await collector.tap(find.bySemanticsLabel('添加联系人'));
            await tester.enterText(find.byType(OhosTextField).first, '林海');
            await tester.pump(const Duration(milliseconds: 240));
            await collector.shot(
              'textinput',
              target: find.byType(OhosTextField).first,
            );
            await collector.close();
          case '岸边唱片':
            await collector.tap(find.bySemanticsLabel('播放'));
            await collector.shot(
              'component_actionbar',
              target: find.bySemanticsLabel('暂停'),
            );
            final slider = find.byType(OhosSlider);
            final thumb = await tester.startGesture(tester.getCenter(slider));
            await tester.pump();
            await thumb.moveBy(const Offset(42, 0));
            await tester.pump(const Duration(milliseconds: 200));
            await collector.shot('slider', target: slider);
            await thumb.up();
            await collector.tap(find.bySemanticsLabel('暂停'));
          case '潮汐手记':
            await collector.shot('text');
            await collector.shot('divider', target: find.byType(OhosDivider));
            await collector.shot(
              'textclock',
              target: find.byType(OhosTextClock),
            );
            await collector.tap(find.bySemanticsLabel('编辑文字'));
            await collector.reveal(find.byType(OhosTextField));
            await tester.longPress(find.byType(OhosTextField));
            await tester.pumpAndSettle();
            await collector.shot(
              'textselection',
              target: find.byType(OhosSelectionToolbar),
            );
            await collector.tap(find.bySemanticsLabel('选择标题颜色'));
            await collector.shot('color', target: find.byType(OhosColorPicker));
            await collector.close();
          case '海湾船票':
            await collector.tap(find.text('午后航线'));
            await collector.shot('select', target: find.text('晨间航线'));
            await collector.close();
            await collector.shot('counter', target: find.byType(OhosCounter));
            await collector.reveal(find.byType(OhosRatingBar));
            await tester.tapAt(
              tester.getRect(find.byType(OhosRatingBar)).center,
            );
            await tester.pumpAndSettle();
            await collector.shot('rating', target: find.byType(OhosRatingBar));
            await collector.tap(find.text('出发日'));
            await collector.shot('picker', target: find.text('选择出发日'));
            await collector.close();
          case '离线资料':
            await collector.shot(
              'datapanel',
              target: find.byType(OhosDataPanel),
            );
            await tester.tap(find.text('缓存下一个区域'));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 240));
            expect(
              tester
                  .widget<OhosProgressIndicator>(
                    find.byType(OhosProgressIndicator),
                  )
                  .variant,
              OhosProgressIndicatorVariant.ring,
            );
            await collector.shot(
              'progress',
              target: find.byType(OhosProgressIndicator),
            );
            await tester.pump(const Duration(milliseconds: 1200));
            await tester.pumpAndSettle();
            expect(find.text('75%'), findsAtLeastNWidgets(1));
        }
      }
      expect(
        collector.captured,
        unorderedEquals(SceneGallery.scenes.expand((s) => s.controls)),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
    } finally {
      debugDisableShadows = previousShadows;
    }
  });
}

class _SceneCollector {
  _SceneCollector(this.tester);

  final WidgetTester tester;
  final captured = <String>{};
  final _key = GlobalKey();

  Future<void> setup() async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    for (final (family, file) in [
      ('SceneFont', _font),
      ('MaterialIcons', _icons),
    ]) {
      if (file.isNotEmpty) {
        await (FontLoader(family)..addFont(
              Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
            ))
            .load();
      }
    }
    if (_directory.isNotEmpty) {
      Directory(_directory).createSync(recursive: true);
    }
  }

  Future<void> open(GalleryScene scene) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
    final theme = OhosThemeData.light(
      fontFamily: _font.isEmpty ? null : 'SceneFont',
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: _key,
        child: OhosTheme(
          data: theme,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: theme.typography.fontFamily),
            home: scene.body,
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (int i = 0; i < 6; i++) {
        await precacheImage(
          AssetImage('assets/scenes/coast_$i.jpg'),
          tester.element(find.byType(MaterialApp)),
        );
      }
    });
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Future<void> reveal(Finder finder) async {
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pump();
  }

  Future<void> tap(Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) await reveal(finder);
    expect(finder.hitTestable(), findsOneWidget);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> close() async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
  }

  Future<void> shot(String slug, {Finder? target}) async {
    if (target != null) {
      expect(target, findsOneWidget, reason: slug);
      final viewport =
          Offset.zero &
          (tester.view.physicalSize / tester.view.devicePixelRatio);
      expect(tester.getRect(target).overlaps(viewport), isTrue, reason: slug);
    }
    expect(captured.add(slug), isTrue, reason: slug);
    expect(tester.takeException(), isNull, reason: slug);
    if (_directory.isEmpty) return;
    await tester.runAsync(() async {
      final boundary =
          _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      try {
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        await File(
          '$_directory/$slug.png',
        ).writeAsBytes(png.buffer.asUint8List());
      } finally {
        image.dispose();
      }
    });
  }
}
