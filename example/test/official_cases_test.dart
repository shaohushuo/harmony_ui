import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/official/case_frame.dart';
import 'package:ohos_ui_example/official/catalog.dart';
import 'package:ohos_ui_example/official/official_gallery.dart';

const _output = String.fromEnvironment('OFFICIAL_OUT');
const _font = String.fromEnvironment('SCENE_FONT');
const _icons = String.fromEnvironment('SCENE_ICON_FONT');

Future<void> _frame(WidgetTester tester, GlobalKey key, String slug) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_output/$slug.png').writeAsBytes(data!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  final light = OhosThemeData.light(
    fontFamily: _font.isEmpty ? null : 'CaseFont',
  );
  setUpAll(() async {
    if (_output.isEmpty) return;
    Directory(_output).createSync(recursive: true);
    for (final (name, file) in [
      ('CaseFont', _font),
      ('MaterialIcons', _icons),
    ]) {
      if (file.isNotEmpty) {
        await (FontLoader(name)..addFont(
              Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
            ))
            .load();
      }
    }
    await (FontLoader('packages/harmony_icons/HMSymbol')..addFont(
          rootBundle.load('packages/harmony_icons/assets/fonts/HMSymbol.ttf'),
        ))
        .load();
  });

  test('官方案例和逐项清单的名称、图号、标识一一对应', () {
    final source =
        jsonDecode(File('../doc/visual/review.json').readAsStringSync()) as Map;
    expect(
      officialCases.map((item) => item.slug),
      unorderedEquals(source.keys),
    );
    for (final item in officialCases) {
      expect(item.label, source[item.slug]['name']);
      expect(item.figure, source[item.slug]['image']);
      expect(item.hint, isNotEmpty);
    }
  });

  testWidgets('按名称和标识筛选，切换半星后复位', (tester) async {
    await tester.pumpWidget(
      OhosTheme(
        data: light,
        child: const MaterialApp(home: OfficialGallery()),
      ),
    );
    await tester.enterText(find.byType(TextField), '评分');
    await tester.pumpAndSettle();
    expect(find.text('评分条'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'rating');
    await tester.pumpAndSettle();
    await tester.tap(find.text('评分条'));
    await tester.pumpAndSettle();
    final rating = find.byType(OhosRatingBar);
    expect(tester.widget<OhosRatingBar>(rating).value, 3);
    await tester.tapAt(tester.getCenter(rating) - const Offset(1, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<OhosRatingBar>(rating).value, 2.5);
    await tester.tap(find.byTooltip('复位'));
    await tester.pumpAndSettle();
    expect(tester.widget<OhosRatingBar>(rating).value, 3);
  });

  for (final item in officialCases) {
    final slug = item.slug;
    testWidgets('代表图 $slug · 窄屏大字、横屏与四主题', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      final shadows = debugDisableShadows;
      try {
        debugDisableShadows = false;
        for (final (size, theme, scale) in [
          (const Size(360, 780), light, 1.0),
          if (_output.isEmpty) ...[
            (const Size(320, 640), OhosThemeData.dark(), 1.3),
            (const Size(800, 360), OhosThemeData.ink(), 1.15),
            (
              const Size(840, 960),
              OhosThemeData.ink(brightness: Brightness.dark),
              1.3,
            ),
          ],
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: OhosTheme(
                data: theme,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: ThemeData(fontFamily: theme.typography.fontFamily),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: OfficialDetail(item),
                ),
              ),
            ),
          );
          if (_output.isNotEmpty) {
            final context = tester.element(find.byType(MaterialApp));
            await tester.runAsync(() async {
              for (final path in [
                'official/citrus.png',
                'official/penida.jpg',
                for (int i = 0; i < 6; i++) 'scenes/coast_$i.jpg',
              ]) {
                await precacheImage(AssetImage('assets/$path'), context);
              }
            });
          }
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 450));
          await tester.pump(const Duration(milliseconds: 230));
          expect(tester.takeException(), isNull, reason: '$slug $size');
          if (slug == 'textselection') {
            await tester.longPress(find.byType(OhosTextField));
            await tester.pumpAndSettle();
            expect(find.byType(OhosSelectionToolbar), findsOneWidget);
          }
          final target = _subject(slug);
          expect(target, findsAtLeastNWidgets(1), reason: '$slug $size');
          if (size.width == 360) {
            final bounds = tester.getRect(target.first);
            // Blank contributes horizontal space and can be zero-height.
            if (slug == 'blank') {
              expect(bounds.width, greaterThan(0));
            } else {
              expect(
                bounds.overlaps(Offset.zero & size),
                isTrue,
                reason: '$slug $bounds',
              );
            }
            if (_output.isNotEmpty) await _frame(tester, boundary, slug);
            await _operate(tester, slug, boundary);
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 7));
          expect(tester.takeException(), isNull, reason: '$slug $size');
        }
      } finally {
        debugDisableShadows = shadows;
      }
    });
  }
}

// Check the demo itself, not the permanently visible gallery chrome.
Finder _subject(String slug) => switch (slug) {
  'alphabetindexer' => find.byType(OhosAlphabetIndexer),
  'badge' => find.byType(OhosBadge),
  'bindsheet' => find.text('Subtitle'),
  'blank' => find.byType(OhosBlank),
  'bottomtab' => find.byType(OhosNavigationBar),
  'button' => find.text('SAVE'),
  'checkbox' => find.byType(OhosCheckbox),
  'chips' => find.byType(OhosChip),
  'chipsgroup' => find.byType(OhosChipGroup),
  'color' => find.byType(OhosColorPicker),
  'component_actionbar' => find.byType(OhosActionBar),
  'component_snackbar' => find.text('Text button'),
  'counter' => find.byType(OhosCounter),
  'datapanel' => find.byType(OhosDataPanel),
  'dialog' => find.text('Ultra battery saver'),
  'divider' => find.byType(OhosDivider),
  'image' => find.byType(OhosImage),
  'list' => find.byType(OhosListTile),
  'menu' => find.text('Menu Item'),
  'patternlock' => find.byType(OhosPatternLock),
  'picker' => find.byType(OhosDatePicker),
  'popup' => find.text('AAAAAAAAAAAAA'),
  'progress' => find.byType(OhosProgressIndicator),
  'qrcode' => find.byType(OhosQrCode),
  'radio' => find.byType(OhosRadio),
  'rating' => find.byType(OhosRatingBar),
  'scrollbar' => find.byType(OhosScrollbar),
  'search' => find.byIcon(Icons.search),
  'segmentbutton' => find.byType(OhosSegmentedButton<int>),
  'select' => find.byType(OhosSelect<int>),
  'slider' => find.byType(OhosSlider),
  'subheader' => find.byType(OhosSubheader),
  'swiper' => find.byType(OhosPageIndicator),
  'text' => find.byType(OhosText),
  'textclock' => find.byType(OhosTextClock),
  'textinput' => find.byType(OhosTextField),
  'textselection' => find.byType(OhosSelectionToolbar),
  'titlebar' => find.text('Title'),
  'toast' => find.byType(OhosToast),
  'togglebutton' => find.byType(OhosToggleButton),
  'toggleswitch' => find.byType(OhosSwitch),
  'toolbar' => find.byType(OhosToolbar),
  _ => throw StateError(slug),
};

Future<void> _operate(
  WidgetTester tester,
  String slug,
  GlobalKey boundary,
) async {
  final subject = _subject(slug);
  switch (slug) {
    case 'radio':
      await tester.tap(subject.at(3));
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<OhosRadio>(subject).where((item) => item.value),
        hasLength(1),
      );
      expect(tester.widget<OhosRadio>(subject.at(3)).value, true);
    case 'picker':
      await tester.tap(find.text('显示农历'));
      await tester.pumpAndSettle();
      expect(find.textContaining('农历 '), findsOneWidget);
    case 'search':
      await tester.tap(subject);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '5');
      await tester.pump();
      expect(find.text('Item 5'), findsOneWidget);
    case 'qrcode':
      await tester.tap(subject);
      await tester.pump();
      expect(tester.widget<OhosQrCode>(subject).state, OhosQrCodeState.expired);
      await tester.tap(subject);
      await tester.pump();
      expect(tester.widget<OhosQrCode>(subject).state, OhosQrCodeState.ready);
    case 'component_actionbar':
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.pause), findsOneWidget);
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.timer_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('录音'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.bookmark_outline));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('模拟录音 · 1 个标记'), findsOneWidget);
      if (_output.isNotEmpty) await _frame(tester, boundary, 'recording');
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.play_arrow), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.play_arrow).last);
      await tester.pump();
      expect(find.byIcon(Icons.pause), findsOneWidget);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pumpAndSettle();
      expect(find.text('录音'), findsNothing);
    case 'patternlock':
      Future<void> draw(List<int> dots, {bool capture = false}) async {
        final rect = tester.getRect(subject);
        Offset at(int dot) =>
            rect.topLeft +
            Offset(
              (1 + dot % 3) * rect.width / 4,
              (1 + dot ~/ 3) * rect.height / 4,
            );
        final gesture = await tester.startGesture(at(dots.first));
        for (final dot in dots.skip(1)) {
          await gesture.moveTo(at(dot));
        }
        if (capture && _output.isNotEmpty) {
          await gesture.moveTo(Offset.lerp(at(2), at(4), .62)!);
          await tester.pump(const Duration(milliseconds: 180));
          await _frame(tester, boundary, 'confirm');
        }
        await gesture.up();
        await tester.pumpAndSettle();
      }
      await draw([0, 1, 2]);
      expect(find.text('Please try again'), findsOneWidget);
      await draw([0, 1, 2, 4]);
      expect(find.text('Please draw your pattern'), findsOneWidget);
      await draw([0, 1, 2], capture: true);
      expect(find.text('Patterns do not match'), findsOneWidget);
      await draw([0, 1, 2, 4]);
      expect(find.text('Pattern accepted'), findsOneWidget);
    case 'slider':
      await tester.drag(subject, const Offset(42, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<OhosSlider>(subject).value, greaterThan(12));
    case 'titlebar':
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(find.text('Item 1'), findsOneWidget);
    case 'menu':
      await tester.tap(subject.at(1));
      await tester.pumpAndSettle();
      expect(find.text('Menu Item 2'), findsOneWidget);
    case 'image':
      await tester.tap(subject);
      await tester.pump();
      expect(tester.widget<OhosImage>(subject).selected, isTrue);
    case 'dialog':
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('On'), findsOneWidget);
    case 'list':
      await tester.tap(subject.last);
      await tester.pumpAndSettle();
      expect(tester.widget<OhosListTile>(subject.last).selected, isTrue);
    case 'textinput':
      await tester.enterText(find.byType(TextField).first, 'Alan');
      await tester.pump();
      expect(find.text('Alan'), findsOneWidget);
  }
}
