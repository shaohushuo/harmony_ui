import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/example_qr_code.dart';
import 'package:ohos_ui_example/official/case_frame.dart';
import 'package:ohos_ui_example/official/catalog.dart';
import 'package:ohos_ui_example/official/official_gallery.dart';
import 'package:ohos_ui_example/official/overlay_cases.dart';

const _output = String.fromEnvironment('OFFICIAL_OUT');
const _folds = bool.fromEnvironment('FOLD_MATRIX');
const _car = String.fromEnvironment('HARMONY_UI_DEVICE') == 'car';
final _windows =
    (jsonDecode(
              File('../test/fixtures/cockpit_windows.json').readAsStringSync(),
            )
            as List)
        .cast<List>();
Widget _host(Widget child, [Size? size]) {
  if (!_car) return child;
  final kind = size == null
      ? 'car'
      : _windows.firstWhere((w) => w[1] == size.width)[3];
  return OhosCockpitScope(
    data: OhosCockpitData(
      travel: OhosTravelState.parked,
      seat: OhosCockpitSeat.driver,
      rightHandDrive: kind == 'right',
      hiCar: kind == 'hicar' || kind == 'edge',
      systemInsets: kind == 'edge' ? const EdgeInsets.only(bottom: 76) : null,
      usableArea: switch (kind) {
        'right' => const Rect.fromLTRB(16, 24, 856, 516),
        'left' => const Rect.fromLTRB(124, 28, 1416, 840),
        _ => null,
      },
    ),
    child: child,
  );
}

const _tv = String.fromEnvironment('HARMONY_UI_DEVICE') == 'tv';
const _devices = bool.fromEnvironment('DEVICE_MATRIX');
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
      _host(
        OhosTheme(
          data: light,
          child: const MaterialApp(home: OfficialGallery()),
        ),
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
          if (_devices)
            for (final size
                in _car
                    ? [
                        for (final w in _windows)
                          Size(
                            (w[1] as num).toDouble(),
                            (w[2] as num).toDouble(),
                          ),
                      ]
                    : _tv
                    ? const [
                        Size(480, 360),
                        Size(640, 360),
                        Size(800, 600),
                        Size(960, 540),
                        Size(1280, 720),
                        Size(1600, 900),
                        Size(1920, 1080),
                        Size(2560, 1080),
                      ]
                    : _folds
                    ? const [Size(800, 780), Size(800, 960)]
                    : const [Size(360, 780), Size(1200, 800)])
              for (final theme in [
                light,
                OhosThemeData.dark(),
                OhosThemeData.ink(),
                OhosThemeData.ink(brightness: Brightness.dark),
              ])
                (
                  size,
                  theme,
                  (_tv && size.width == 800) || (_car && size.width == 960)
                      ? 1.3
                      : 1.0,
                )
          else
            (const Size(360, 780), light, 1.0),
          if (!_devices && _output.isEmpty) ...[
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
          if (_folds) {
            tester.view.displayFeatures = [
              ui.DisplayFeature(
                bounds: size.height == 780
                    ? const Rect.fromLTRB(400, 0, 400, 780)
                    : const Rect.fromLTRB(0, 440, 800, 440),
                type: ui.DisplayFeatureType.fold,
                state: ui.DisplayFeatureState.postureHalfOpened,
              ),
            ];
          }
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: _host(
                OhosTheme(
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
                size,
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
          if (_devices || size.width == 360) {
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
            if (!_devices && _output.isNotEmpty) {
              await _frame(tester, boundary, slug);
            }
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
  'qrcode' => find.byType(ExampleQrCode),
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
  // Short TV and car windows can expose only part of an Exhibit. Bring the
  // actual target into its scroll viewport before sending pointer input.
  Future<void> reveal(Finder target) async {
    if (!_devices ||
        (!_tv && !_car) ||
        target.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    await Scrollable.ensureVisible(tester.element(target), alignment: .5);
    await tester.pump();
  }

  Future<void> tap(Finder target) async {
    await reveal(target);
    await tester.tap(target);
  }

  final subject = _subject(slug);
  switch (slug) {
    case 'bottomtab':
      await tap(find.byIcon(Icons.account_circle).at(2));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<OhosNavigationBar>(subject)
            .map((bar) => bar.currentIndex),
        [2, 2],
      );
    case 'chipsgroup':
      await tap(find.text('Recommended'));
      await tester.pumpAndSettle();
      expect(tester.widget<OhosChipGroup>(subject).selectedIndexes, {1});
    case 'swiper':
      await tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(tester.widget<OhosPageIndicator>(subject).currentIndex, 2);
    case 'subheader':
      await tap(find.text('More').first);
      await tester.pumpAndSettle();
      expect(find.text('App 1'), findsOneWidget);
    case 'toolbar':
      await tap(find.text('Action').first);
      await tester.pumpAndSettle();
      expect(tester.widget<OhosToolbar>(subject).activeIndex, 0);
    case 'alphabetindexer':
      await tester.tapAt(tester.getCenter(subject));
      await tester.pumpAndSettle();
      expect(
        tester.widget<OhosAlphabetIndexer>(subject).selectedIndex,
        greaterThan(0),
      );
    case 'scrollbar':
      await tester.drag(subject, const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(
        tester.widget<OhosScrollbar>(subject).controller.offset,
        greaterThan(0),
      );
    case 'divider':
      await tap(find.text('Single list').first);
      await tester.pump();
      expect(find.byType(OhosToast), findsOneWidget);
      expect(subject, findsAtLeastNWidgets(1));
    case 'blank':
      await tap(find.text('more'));
      await tester.pump();
      expect(find.text('less'), findsOneWidget);
    case 'badge':
      expect(tester.widget<OhosBadge>(subject.at(1)).count, 123);
      await tap(subject.at(1));
      await tester.pump();
      expect(tester.widget<OhosBadge>(subject.at(1)).count, 0);
    case 'text':
      // A lazy ListView may dispose the heading as the passage scrolls.
      final passage = find.byWidgetPredicate(
        (w) => w is OhosText && w.data.startsWith('A bridge begins'),
      );
      await tap(passage);
      await tester.pump();
      expect(tester.widget<OhosText>(passage).level, OhosTextLevel.bodyLarge);
    case 'textclock':
      expect(tester.widget<OhosTextClock>(subject).clockSource, isNotNull);
      await tap(subject);
      await tester.pump();
      expect(tester.widget<OhosTextClock>(subject).clockSource, isNull);
    case 'datapanel':
      await tap(subject);
      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
    case 'progress':
      await tap(subject);
      await tester.pump();
      expect(tester.widget<OhosProgressIndicator>(subject).value, 1);
    case 'button':
      await tap(find.byType(OhosRadio).last);
      await tester.pumpAndSettle();
      await reveal(subject);
      final hold = await tester.startGesture(tester.getCenter(subject));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('Dark · Saved'), findsNothing);
      await hold.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Dark · Saved'), findsOneWidget);
    case 'togglebutton':
      await tap(subject.at(1));
      await tester.pumpAndSettle();
      expect(find.text('Sarah Wilson'), findsNothing);
      expect(find.text('David Davis'), findsOneWidget);
    case 'chips':
      await tap(subject.at(1));
      await tester.pumpAndSettle();
      expect(tester.widget<OhosChip>(subject.at(1)).selected, isTrue);
    case 'select':
      await tap(subject);
      await tester.pumpAndSettle();
      await tap(find.text('Company').last);
      await tester.pumpAndSettle();
      expect(tester.widget<OhosSelect<int>>(subject).value, 2);
    case 'counter':
      await tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(tester.widget<OhosCounter>(subject).value, 1000);
    case 'rating':
      await tester.tapAt(
        tester.getRect(subject).centerRight - const Offset(4, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<OhosRatingBar>(subject).value, 5);
    case 'segmentbutton':
      await tap(find.text('004').first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<OhosSegmentedButton<int>>(subject.at(1)).selected,
        3,
      );
      await tap(find.text('004').last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<OhosSegmentedButton<int>>(subject.last).selectedValues,
        {0, 1, 3},
      );
    case 'checkbox':
      await tap(subject.first);
      await tester.pumpAndSettle();
      expect(tester.widget<OhosCheckbox>(subject.first).value, isFalse);
      expect(tester.widget<OhosCheckbox>(subject.at(1)).onChanged, isNull);
    case 'toggleswitch':
      await tester.drag(subject.first, const Offset(-32, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<OhosSwitch>(subject.first).value, isFalse);
      expect(tester.widget<OhosSwitch>(subject.at(1)).onChanged, isNull);
    case 'textselection':
      final selected = tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .selection;
      expect(selected.isCollapsed, isFalse);
      expect(subject, findsOneWidget);
    case 'color':
      final yellow = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                const Color(0xfffdb822),
      );
      await tester.ensureVisible(yellow);
      await tester.pump();
      await tap(yellow);
      await tester.pumpAndSettle();
      expect(
        tester.widget<OhosColorPicker>(subject).selectedColor,
        const Color(0xfffdb822),
      );
    case 'popup':
      await tap(find.byType(OverlayExample));
      await tester.pumpAndSettle();
      expect(subject, findsNothing);
      for (int i = 0; i < 2; i++) {
        await tap(find.byIcon(Icons.more_horiz));
        await tester.pump();
        expect(subject, findsOneWidget);
      }
      await tester.pump(const Duration(seconds: 3));
      expect(subject, findsNothing);
    case 'bindsheet':
      await tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(subject, findsNothing);
    case 'toast':
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(subject, findsNothing);
      await tap(find.text('Update'));
      await tester.pump();
      expect(subject, findsOneWidget);
    case 'component_snackbar':
      await tap(subject);
      await tester.pumpAndSettle();
      expect(find.text('✓'), findsOneWidget);
    case 'radio':
      await tap(subject.at(3));
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<OhosRadio>(subject).where((item) => item.value),
        hasLength(1),
      );
      expect(tester.widget<OhosRadio>(subject.at(3)).value, true);
    case 'picker':
      await tap(find.text('显示农历'));
      await tester.pumpAndSettle();
      expect(find.textContaining('农历 '), findsOneWidget);
    case 'search':
      await tap(subject);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '5');
      await tester.pump();
      expect(find.text('Item 5'), findsOneWidget);
    case 'qrcode':
      await tap(subject);
      await tester.pump();
      expect(
        tester.widget<ExampleQrCode>(subject).state,
        ExampleQrCodeState.expired,
      );
      await tap(subject);
      await tester.pump();
      expect(
        tester.widget<ExampleQrCode>(subject).state,
        ExampleQrCodeState.ready,
      );
    case 'component_actionbar':
      await tap(find.byIcon(Icons.play_arrow));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.pause), findsOneWidget);
      await tap(find.byIcon(Icons.pause));
      await tester.pumpAndSettle();
      await tap(find.byIcon(Icons.timer_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('录音'), findsOneWidget);
      await tester.ensureVisible(find.byIcon(Icons.bookmark_outline));
      await tester.pump();
      await tap(find.byIcon(Icons.bookmark_outline));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('模拟录音 · 1 个标记'), findsOneWidget);
      if (_output.isNotEmpty) await _frame(tester, boundary, 'recording');
      await tap(find.byIcon(Icons.pause));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.play_arrow), findsNWidgets(2));
      await tap(find.byIcon(Icons.play_arrow).last);
      await tester.pump();
      expect(find.byIcon(Icons.pause), findsOneWidget);
      await tap(find.byIcon(Icons.stop_rounded));
      await tester.pumpAndSettle();
      expect(find.text('录音'), findsNothing);
    case 'patternlock':
      Future<void> draw(List<int> dots, {bool capture = false}) async {
        await reveal(subject);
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
      await tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(find.text('Item 1'), findsOneWidget);
    case 'menu':
      await tap(subject.at(1));
      await tester.pumpAndSettle();
      expect(find.text('Menu Item 2'), findsOneWidget);
    case 'image':
      await tap(subject);
      await tester.pump();
      expect(tester.widget<OhosImage>(subject).selected, isTrue);
    case 'dialog':
      await tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('On'), findsOneWidget);
    case 'list':
      await tap(subject.last);
      await tester.pumpAndSettle();
      expect(tester.widget<OhosListTile>(subject.last).selected, isTrue);
    case 'textinput':
      await tester.enterText(find.byType(TextField).first, 'Alan');
      await tester.pump();
      expect(find.text('Alan'), findsOneWidget);
    default:
      throw StateError('No interaction check for $slug');
  }
}
