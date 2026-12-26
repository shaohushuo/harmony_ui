import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget app(
  OhosCockpitData data,
  Widget child, {
  OhosThemeData? theme,
  bool rtl = false,
}) => OhosCockpitScope(
  data: data,
  child: OhosTheme(
    data: theme ?? OhosThemeData.light(),
    child: MaterialApp(
      builder: (context, child) => Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: OhosScaffold(body: Center(child: child)),
    ),
  ),
);

void main() {
  final parked = OhosCockpitData(
    seat: OhosCockpitSeat.driver,
    travel: OhosTravelState.parked,
  );
  final driving = OhosCockpitData(
    seat: OhosCockpitSeat.driver,
    travel: OhosTravelState.moving,
  );
  test('可用能力只随宿主授权，行驶时区分独立副驾屏和共享屏', () {
    for (final seat in OhosCockpitSeat.values) {
      for (final state in OhosTravelState.values) {
        for (final isolated in [true, false]) {
          final data = OhosCockpitData(
            seat: seat,
            travel: state,
            passengerIsolated: isolated,
          );
          final available =
              (state == OhosTravelState.parked &&
                  seat != OhosCockpitSeat.unknown) ||
              (state == OhosTravelState.moving &&
                  seat == OhosCockpitSeat.passenger &&
                  isolated);
          expect(data.restricted, !available, reason: '$seat $state $isolated');
        }
      }
    }
  });
  testWidgets('开始行车撤销编辑、软键盘和敏感语义，恢复驻车保留草稿', (t) async {
    const field = OhosTextField();
    await t.pumpWidget(app(parked, field));
    await t.enterText(find.byType(TextField), '私密草稿');
    await t.pump();
    for (final data in [
      driving,
      OhosCockpitData(),
      OhosCockpitData(travel: OhosTravelState.disconnected),
    ]) {
      await t.pumpWidget(app(data, field));
      await t.pumpAndSettle();
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('私密草稿'), findsNothing);
      expect(t.testTextInput.isVisible, isFalse);
    }
    await t.pumpWidget(app(parked, field));
    await t.pumpAndSettle();
    expect(find.text('私密草稿'), findsOneWidget);
  });
  testWidgets('触控、键盘和语音在调用时复核权限，失联撤销', (t) async {
    final key = GlobalKey();
    var n = 0;
    void command({bool voice = false}) => OhosCockpitScope.invoke(
      key.currentContext!,
      'play',
      () => n++,
      voice: voice,
    );
    final b = OhosCockpitGate(
      action: 'play',
      child: OhosButton(onPressed: command, child: const Text('播放')),
    );
    final tree = SizedBox(key: key, child: b);
    await t.pumpWidget(app(driving, tree));
    expect(find.text('播放'), findsNothing);
    command();
    command(voice: true);
    expect(n, 0);
    await t.pumpWidget(
      app(
        OhosCockpitData(
          seat: OhosCockpitSeat.driver,
          travel: OhosTravelState.moving,
          approvedActions: {'play'},
          voiceAvailable: true,
        ),
        tree,
      ),
    );
    await t.tap(find.text('播放'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    command(voice: true);
    expect(n, 3);
    await t.pumpWidget(
      app(
        OhosCockpitData(
          travel: OhosTravelState.disconnected,
          approvedActions: {'play'},
          voiceAvailable: true,
        ),
        tree,
      ),
    );
    command(voice: true);
    command();
    expect(n, 3);
    expect(find.text('播放'), findsNothing);
  });

  test('授权不可变、失联和未知座席始终保守，复杂动作不能靠语音放行', () {
    final ids = {'play', 'search'};
    final a = OhosCockpitData(
      seat: OhosCockpitSeat.shared,
      travel: OhosTravelState.moving,
      approvedActions: ids,
      voiceAvailable: true,
    );
    ids.add('other');
    expect(a.allows('other'), isFalse);
    expect(a.allows('play'), isTrue);
    expect(a.allows('play', voice: true), isTrue);
    expect(a.allows('search', complex: true, voice: true), isFalse);
    expect(a.allows('search', complex: true), isFalse);
    expect(parked.allows('play'), isFalse);
    for (final s in OhosCockpitSeat.values) {
      for (final state in [
        OhosTravelState.unknown,
        OhosTravelState.disconnected,
      ]) {
        final data = OhosCockpitData(
          seat: s,
          travel: state,
          passengerIsolated: true,
          voiceAvailable: true,
          approvedActions: ids,
        );
        expect(data.allows('play', voice: true), isFalse);
        expect(data.allows('play'), isFalse);
      }
    }
    final b = OhosCockpitData(
      seat: a.seat,
      travel: a.travel,
      approvedActions: {'search', 'play'},
      voiceAvailable: true,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });
  test('HiCar 系统条与遮挡按窗口坐标取交集，边界和异常区域不放大', () {
    final data = OhosCockpitData(hiCar: true);
    expect(
      data.viewport(const Size(800, 480), EdgeInsets.zero),
      const Rect.fromLTRB(64, 0, 800, 480),
    );
    expect(
      data.viewport(const Size(1600, 600), EdgeInsets.zero),
      const Rect.fromLTRB(0, 0, 1600, 536),
    );
    expect(
      data.viewport(const Size(1200, 600), EdgeInsets.zero),
      const Rect.fromLTRB(64, 0, 1200, 536),
    );
    expect(
      OhosCockpitData(
        hiCar: true,
        systemInsets: const EdgeInsets.only(bottom: 80),
        usableArea: const Rect.fromLTRB(88, 0, 1136, 574),
      ).viewport(
        const Size(1200, 600),
        const EdgeInsets.only(top: 36, left: 60),
      ),
      const Rect.fromLTRB(88, 36, 1136, 520),
    );
    expect(
      OhosCockpitData(
        usableArea: const Rect.fromLTWH(-800, 0, 120, 240),
      ).viewport(const Size(1200, 600), EdgeInsets.zero).isEmpty,
      isTrue,
    );
  });
  testWidgets('四主题正文与图标对比度、命中区标定和日夜热切换', (t) async {
    double contrast(Color ink, Color fill) {
      final l = Color.alphaBlend(ink, fill).computeLuminance() + .05;
      final bg = fill.computeLuminance() + .05;
      return l > bg ? l / bg : bg / l;
    }

    final key = GlobalKey();
    for (final theme in [
      OhosThemeData.light(),
      OhosThemeData.dark(),
      OhosThemeData.ink(),
      OhosThemeData.ink(brightness: Brightness.dark),
    ]) {
      var n = 0;
      await t.pumpWidget(
        app(
          OhosCockpitData(logicalPixelsPerMillimeter: 4),
          OhosButton(key: key, onPressed: () => n++, child: const Text('Go')),
          theme: theme,
        ),
      );
      final data = OhosTheme.of(key.currentContext!);
      expect(data.brightness, theme.brightness);
      expect(data.typography.bodyLarge!.fontSize, greaterThanOrEqualTo(15));
      expect(data.typography.labelSmall!.fontSize, greaterThanOrEqualTo(9));
      for (final fill in [data.backgroundColor, data.cardColor]) {
        for (final ink in [
          data.textPrimaryColor,
          data.typography.bodyLarge!.color!,
        ]) {
          expect(
            contrast(ink, fill),
            theme.isDark ? inInclusiveRange(10, 17) : greaterThanOrEqualTo(7),
          );
        }
        expect(contrast(data.highlightColor, fill), greaterThanOrEqualTo(3));
      }
      final r = t.getRect(find.byKey(key));
      expect(r.height, closeTo(61.6, .01));
      await t.tapAt(r.centerLeft + const Offset(1, 0));
      await t.pump();
      expect(n, 1);
      await t.tapAt(r.centerRight + const Offset(2, 0));
      await t.pumpAndSettle();
      expect(n, 1);
    }
  });
  testWidgets('失去副驾隔离权限后关闭多层弹窗，不能重新打开或触发回调', (t) async {
    final c = GlobalKey();
    var n = 0;
    final source = SizedBox(key: c, child: const Text('root'));
    final passenger = OhosCockpitData(
      seat: OhosCockpitSeat.passenger,
      travel: OhosTravelState.moving,
      passengerIsolated: true,
    );
    await t.pumpWidget(app(passenger, source));
    Future<int?> show() => showOhosDialog<int>(
      context: c.currentContext!,
      title: 'details',
      onWillDismiss: (_) {},
      actions: [OhosDialogAction(label: 'accept', onPressed: () => n++)],
    );
    final result = show();
    await t.pumpAndSettle();
    final menu = showOhosMenu<int>(
      context: c.currentContext!,
      position: const RelativeRect.fromLTRB(2, 2, 2, 2),
      items: const [OhosMenuItem(value: 1, label: 'more')],
    );
    await t.pumpAndSettle();
    expect(find.text('more'), findsOneWidget);
    await t.pumpWidget(
      app(
        OhosCockpitData(
          seat: OhosCockpitSeat.passenger,
          travel: OhosTravelState.moving,
        ),
        source,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('details'), findsNothing);
    expect(find.text('more'), findsNothing);
    expect(await result, isNull);
    expect(await menu, isNull);
    expect(await show(), isNull);
    expect(n, 0);
    expect(Navigator.of(c.currentContext!).canPop(), isFalse);
  });
  testWidgets('所有面板和选择器在行驶后退出，不弹出底层业务路由', (t) async {
    final c = GlobalKey();
    final source = SizedBox(key: c, child: const Text('root'));
    for (final type in OhosSheetType.values) {
      await t.pumpWidget(app(parked, source));
      final future = showOhosBottomSheet(
        context: c.currentContext!,
        title: 'title',
        type: type,
        content: const Text('detail'),
      );
      await t.pumpAndSettle();
      expect(find.text('detail'), findsOneWidget);
      await t.pumpWidget(app(driving, source));
      await t.pumpAndSettle();
      expect(find.text('detail'), findsNothing, reason: '$type');
      expect(
        Navigator.of(c.currentContext!).canPop(),
        isFalse,
        reason: '$type',
      );
      await future;
    }
    await t.pumpWidget(app(parked, source));
    final future = showOhosPicker<int>(
      context: c.currentContext!,
      title: 'title',
      items: const [OhosPickerItem(value: 1, label: 'pick')],
    );
    await t.pumpAndSettle();
    expect(find.text('pick'), findsOneWidget);
    await t.pumpWidget(app(driving, source));
    await t.pumpAndSettle();
    expect(find.text('pick'), findsNothing);
    expect(await future, isNull);
  });
  testWidgets('物理驾驶侧与 RTL 分开，主操作优先，回调绑定不变', (t) async {
    for (final rtl in [true, false]) {
      for (final right in [true, false]) {
        final c = GlobalKey();
        int? selected;
        await t.pumpWidget(
          app(
            OhosCockpitData(
              travel: OhosTravelState.parked,
              seat: OhosCockpitSeat.driver,
              rightHandDrive: right,
            ),
            SizedBox(key: c),
            rtl: rtl,
          ),
        );
        showOhosDialog<void>(
          context: c.currentContext!,
          title: 'Title',
          actions: [
            OhosDialogAction(label: 'Later', onPressed: () => selected = 0),
            OhosDialogAction(
              label: 'Now',
              primary: true,
              onPressed: () => selected = 1,
            ),
          ],
        );
        await t.pumpAndSettle();
        expect(
          t.getCenter(find.text('Now')).dx > t.getCenter(find.text('Later')).dx,
          right,
        );
        await t.tap(find.text('Now'));
        expect(selected, 1);
        Navigator.pop(c.currentContext!);
        await t.pumpAndSettle();
      }
    }
  });
  testWidgets('切换行驶中断长按和轮播，滑条改用受限范围内的离散按钮', (t) async {
    int increments = 0, pages = 0;
    double? changed;
    final source = Column(
      children: [
        OhosCounter(value: 2, onChanged: (_) => increments++),
        OhosSwiper(
          height: 80,
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 2),
          children: const [Text('one'), Text('two')],
          onPageChanged: (_) => pages++,
        ),
        OhosSlider(value: 40, divisions: 10, onChanged: (v) => changed = v),
      ],
    );
    await t.pumpWidget(app(parked, source));
    await t.pump();
    final finger = await t.startGesture(
      t.getCenter(find.byIcon(Icons.add_rounded)),
    );
    await t.pump(const Duration(milliseconds: 750));
    expect(increments, greaterThan(0));
    final old = increments;
    await t.pumpWidget(app(driving, source));
    await t.pump(const Duration(seconds: 6));
    await finger.up();
    expect(increments, old);
    expect(pages, 0);
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(Slider), findsNothing);
    await t.tap(find.byIcon(Icons.add));
    await t.pumpAndSettle();
    expect(changed, 50);
    await t.pumpWidget(app(parked, source));
    await t.pump();
    expect(find.byType(PageView), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('独立导航点在行驶时撤销拖选并在驻车后恢复', (t) async {
    final selections = <int>[];
    final dots = OhosPageIndicator(
      count: 5,
      currentIndex: 2,
      onSelected: selections.add,
    );
    await t.pumpWidget(app(parked, dots));
    final rect = t.getRect(find.byWidget(dots));
    final point = rect.centerRight - const Offset(2, 0);
    final finger = await t.startGesture(point);
    await t.pumpWidget(app(driving, dots));
    await finger.moveBy(const Offset(-52, 0));
    await finger.up();
    await t.tapAt(point);
    await t.pumpAndSettle();
    expect(selections, isEmpty);
    expect(find.bySemanticsLabel('当前操作受限'), findsOneWidget);
    await t.pumpWidget(app(parked, dots));
    await t.tapAt(point);
    await t.pumpAndSettle();
    expect(selections, [4]);
  });

  testWidgets('行驶中撤销整行滑删和分段拖选，保留点选', (t) async {
    var deletes = 0;
    final selection = <int>[];
    final row = OhosListItem(
      fullDelete: true,
      onFullDelete: () => deletes++,
      actions: const [OhosSwipeAction(icon: Icon(Icons.delete), width: 160)],
      child: const SizedBox(width: 340, height: 84, child: Text('Title')),
    );
    final segments = OhosSegmentedButton<int>(
      segments: const [
        OhosSegment(label: 'one', value: 1),
        OhosSegment(label: 'two', value: 2),
      ],
      selected: 1,
      onSelected: selection.add,
    );
    final source = Column(children: [row, segments]);
    await t.pumpWidget(app(parked, source));
    await t.drag(find.byWidget(row), const Offset(-146, 0));
    await t.pump();
    expect(
      t.getTopLeft(find.text('Title')).dx,
      lessThan(t.getTopLeft(find.byWidget(row)).dx - 104),
    );
    await t.pumpWidget(app(driving, source));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.delete), findsNothing);
    await t.drag(find.byWidget(row), const Offset(-200, 0));
    await t.pumpAndSettle();
    expect(deletes, 0);
    await t.drag(find.text('one'), const Offset(220, 0));
    await t.pumpAndSettle();
    expect(selection, isEmpty);
    await t.tap(find.text('two'));
    await t.pumpAndSettle();
    expect(selection, [2]);
    await t.pumpWidget(app(parked, source));
    await t.drag(find.byWidget(row), const Offset(-146, 0));
    await t.pumpAndSettle();
    expect(deletes, 1);
  });
}
