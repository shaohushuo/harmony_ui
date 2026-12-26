import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget _host(
  Widget child, {
  OhosDeviceType device = OhosDeviceType.phone,
  bool rtl = false,
  bool ink = false,
  bool reduced = false,
}) => OhosTheme(
  data: ink ? OhosThemeData.ink() : OhosThemeData.light(),
  child: OhosDeviceScope(
    device: device,
    child: MaterialApp(
      builder: (context, child) => Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child!,
        ),
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  ),
);

const _target = ValueKey('target');

void main() {
  test('全屏下限含边界和未知物理尺寸', () {
    for (final (inches, ms) in <(double?, int)>[
      (7, 200),
      (8.5, 250),
      (12, 250),
      (12.1, 300),
      (null, 300),
      (double.nan, 300),
    ]) {
      expect(OhosMotion.minimumPageDuration(inches).inMilliseconds, ms);
    }
  });

  for (final (kind, device, rtl, axis) in [
    (OhosPageTransition.hierarchy, OhosDeviceType.phone, false, 'right'),
    (OhosPageTransition.hierarchy, OhosDeviceType.phone, true, 'left'),
    (OhosPageTransition.hierarchy, OhosDeviceType.pc, false, 'fade'),
    (OhosPageTransition.create, OhosDeviceType.phone, false, 'bottom'),
    (OhosPageTransition.createFromSide, OhosDeviceType.pc, false, 'fade'),
    (OhosPageTransition.createInHierarchy, OhosDeviceType.pc, false, 'right'),
    (OhosPageTransition.search, OhosDeviceType.phone, false, 'fade'),
    (OhosPageTransition.edit, OhosDeviceType.phone, false, 'fade'),
    (OhosPageTransition.shared, OhosDeviceType.phone, false, 'fade'),
  ]) {
    testWidgets('$kind $axis 进出方向、透明度与返回值', (t) async {
      await t.pumpWidget(_host(const Text('home'), device: device, rtl: rtl));
      final context = t.element(find.text('home'));
      final route = OhosPageRoute<int>(
        context: context,
        transition: kind,
        builder: (_) => const SizedBox.expand(key: _target),
      );
      final result = Navigator.of(context).push(route);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final target = find.byKey(_target);
      final offset = t.getTopLeft(target);
      final opacity = t
          .widget<Opacity>(
            find.ancestor(of: target, matching: find.byType(Opacity)).last,
          )
          .opacity;
      if (axis == 'fade') {
        expect(opacity, inExclusiveRange(0, 1));
        expect(offset, Offset.zero);
      } else if (axis == 'bottom') {
        expect(offset.dx, 0);
        expect(offset.dy, inExclusiveRange(0, 600));
      } else {
        expect(offset.dx * (rtl ? -1 : 1), inExclusiveRange(0, 800));
        expect(offset.dy, 0);
      }
      await t.pumpAndSettle();
      expect(t.getTopLeft(target), Offset.zero);
      Navigator.of(context).pop(42);
      await t.pump();
      await t.pump(const Duration(milliseconds: 250));
      expect((t.getTopLeft(target) - offset).distance, lessThan(.01));
      await t.pumpAndSettle();
      expect(await result, 42);
      expect(target, findsNothing);
    });
  }

  testWidgets('局部端覆盖和自定义转场，系统减动与墨屏均优先', (t) async {
    for (final mode in ['custom', 'ink', 'reduced']) {
      await t.pumpWidget(
        _host(
          const OhosDeviceScope(device: OhosDeviceType.pc, child: Text('open')),
          ink: mode == 'ink',
          reduced: mode == 'reduced',
        ),
      );
      final context = t.element(find.text('open'));
      var calls = 0;
      final route = OhosPageRoute<void>(
        context: context,
        duration: const Duration(milliseconds: 1),
        transitionsBuilder: (_, animation, _, child) {
          calls++;
          return FadeTransition(opacity: animation, child: child);
        },
        builder: (context) =>
            Text(OhosDeviceScope.deviceOf(context).toString()),
      );
      Navigator.of(context).push(route);
      await t.pumpAndSettle();
      expect(find.text('OhosDeviceType.pc'), findsOneWidget);
      expect(
        route.transitionDuration.inMilliseconds,
        mode == 'custom' ? 300 : 0,
      );
      expect(calls > 0, mode == 'custom');
      Navigator.of(context).pop();
      await t.pumpAndSettle();
    }
  });

  testWidgets('分组入场有时间差，倒放时顺序反转', (t) async {
    final c = AnimationController(vsync: t);
    addTearDown(c.dispose);
    await t.pumpWidget(
      _host(
        Column(
          children: [
            for (int i = 0; i < 3; i++)
              OhosStaggeredTransition(
                index: i,
                count: 3,
                animation: c,
                child: Text('item$i'),
              ),
          ],
        ),
      ),
    );
    double opacity(int i) => t
        .widget<Opacity>(
          find
              .ancestor(of: find.text('item$i'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    for (final stage in [.25, .9, .25]) {
      c.value = stage;
      await t.pump();
      expect(opacity(0), greaterThan(opacity(2)));
      if (stage < .4) expect(opacity(2), 0);
    }
  });

  testWidgets('共享容器飞行中宽度和圆角同时插值，反向打断不残留', (t) async {
    Widget card(double size, double radius) => Center(
      child: SizedBox.square(
        dimension: size,
        child: OhosSharedContainer(
          tag: 'card',
          radius: radius,
          child: const SizedBox.expand(),
        ),
      ),
    );
    await t.pumpWidget(_host(card(80, 8)));
    final context = t.element(find.byType(OhosSharedContainer));
    Navigator.of(context).push(
      OhosPageRoute<void>(
        context: context,
        transition: OhosPageTransition.shared,
        builder: (_) => card(320, 32),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 110));
    final flight = find.byWidgetPredicate(
      (w) =>
          w is Material &&
          w.borderRadius is BorderRadius &&
          (w.borderRadius! as BorderRadius).topLeft.x > 8 &&
          (w.borderRadius! as BorderRadius).topLeft.x < 32,
    );
    expect(flight, findsOneWidget);
    expect(t.getSize(flight).width, inExclusiveRange(80, 320));
    Navigator.of(context).pop();
    await t.pumpAndSettle();
    expect(flight, findsNothing);
    expect(find.byType(OhosSharedContainer), findsOneWidget);
  });

  testWidgets('弹簧被打断时继承速度，减少动态效果立即收敛', (t) async {
    double value = 0;
    Widget frame(double target, {bool reduced = false}) => _host(
      OhosSpringBuilder(
        value: target,
        builder: (_, x, _) {
          value = x;
          return const SizedBox();
        },
      ),
      reduced: reduced,
    );
    await t.pumpWidget(frame(0));
    await t.pumpWidget(frame(1));
    await t.pump(const Duration(milliseconds: 40));
    final mid = value;
    expect(mid, inExclusiveRange(0, 1));
    await t.pumpWidget(frame(0));
    expect(value, closeTo(mid, .0001));
    await t.pump(const Duration(milliseconds: 5));
    expect(value, greaterThan(mid));
    await t.pumpWidget(frame(0, reduced: true));
    expect(value, 0);
    expect(t.hasRunningAnimations, isFalse);
  });

  test('越界阻力递增，离手减速和回弹到位', () {
    const physics = OhosScrollPhysics();
    FixedScrollMetrics metrics(double pixels) => FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 1000,
      pixels: pixels,
      viewportDimension: 500,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 1,
    );
    expect(
      physics.applyPhysicsToUserOffset(metrics(-100), 20),
      lessThan(physics.applyPhysicsToUserOffset(metrics(-20), 20)),
    );
    final fling = physics.createBallisticSimulation(metrics(100), 600)!;
    expect(fling.dx(0), closeTo(600, .01));
    expect(fling.dx(.2), inExclusiveRange(0, 600));
    expect(
      physics.createBallisticSimulation(metrics(-90), 0)!.x(2),
      closeTo(0, .01),
    );
  });

  testWidgets('下拉渐进阻尼，取消不返回，短拉回弹，长拉只返回一次', (t) async {
    var pops = 0;
    await t.pumpWidget(
      _host(
        OhosGestureTransition(
          onDismiss: () => pops++,
          elastic: true,
          child: const SizedBox.square(key: _target, dimension: 260),
        ),
      ),
    );
    final target = find.byKey(_target);
    final origin = t.getCenter(target);
    for (final action in ['cancel', 'short', 'long']) {
      final g = await t.startGesture(origin);
      await g.moveBy(const Offset(0, 26));
      await t.pump();
      await g.moveBy(Offset(0, action == 'short' ? 12 : 158));
      await t.pump();
      final distance = t.getCenter(target).dy - origin.dy;
      expect(distance, inExclusiveRange(0, 158));
      if (action == 'cancel') {
        await g.cancel();
      } else {
        await g.up();
      }
      await t.pumpAndSettle();
      expect(pops, action == 'long' ? 1 : 0);
      expect(t.getCenter(target), origin);
    }
  });

  testWidgets('双指缩放和旋转，分次抬手后恢复，不误触返回', (t) async {
    var pops = 0;
    await t.pumpWidget(
      _host(
        OhosGestureTransition(
          onDismiss: () => pops++,
          child: const SizedBox.square(key: _target, dimension: 280),
        ),
      ),
    );
    final target = find.byKey(_target);
    final start = t.getTopLeft(target);
    final center = t.getCenter(target);
    final a = await t.startGesture(center - const Offset(40, 0));
    final b = await t.startGesture(center + const Offset(40, 0));
    await a.moveBy(const Offset(-30, -12));
    await b.moveBy(const Offset(40, 40));
    await t.pump();
    final edge = t.getTopRight(target) - t.getTopLeft(target);
    expect(edge.distance, greaterThan(280));
    expect(edge.dy.abs(), greaterThan(5));
    await a.up();
    await t.pump();
    await b.up();
    await t.pumpAndSettle();
    expect(t.getTopLeft(target), start);
    expect(pops, 0);
  });
  testWidgets('大标题越界时跟随部分位移，松手后恢复', (t) async {
    await t.pumpWidget(
      _host(
        const CustomScrollView(
          physics: OhosScrollPhysics(),
          slivers: [
            OhosSliverAppBar(title: '照片'),
            SliverToBoxAdapter(child: SizedBox(key: _target, height: 1500)),
          ],
        ),
      ),
    );
    final title = find.text('照片').last;
    final y = t.getTopLeft(title).dy;
    final content = t.getTopLeft(find.byKey(_target)).dy;
    final g = await t.startGesture(const Offset(300, 300));
    await g.moveBy(const Offset(0, 30));
    await g.moveBy(const Offset(0, 80));
    await t.pump();
    final shift = t.getTopLeft(find.byKey(_target)).dy - content;
    expect(t.getTopLeft(title).dy - y, inExclusiveRange(0, shift));
    await g.up();
    await t.pumpAndSettle();
    expect(t.getTopLeft(title).dy, closeTo(y, .01));
  });

  testWidgets('关闭装饰动画时轮播不自动翻动，手势仍能翻页', (t) async {
    final pages = <int>[];
    await t.pumpWidget(
      _host(
        OhosSwiper(
          height: 160,
          autoPlay: true,
          loop: false,
          onPageChanged: pages.add,
          children: const [Text('第一页'), Text('第二页')],
        ),
        reduced: true,
      ),
    );
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(pages, isEmpty);
    await t.drag(find.byType(PageView), const Offset(-600, 0));
    await t.pumpAndSettle();
    expect(pages, [1]);
  });

  testWidgets('普通侧滑过界有阻尼，抬起后吸附到操作区', (t) async {
    await t.pumpWidget(
      _host(
        const SizedBox(
          width: 320,
          height: 60,
          child: OhosListItem(
            actions: [OhosSwipeAction(icon: Icon(Icons.share))],
            child: SizedBox.expand(key: _target),
          ),
        ),
      ),
    );
    final target = find.byKey(_target);
    final center = t.getCenter(target);
    final g = await t.startGesture(center);
    await g.moveBy(const Offset(-30, 0));
    await g.moveBy(const Offset(-140, 0));
    await t.pump();
    expect(center.dx - t.getCenter(target).dx, inExclusiveRange(72, 112));
    await g.up();
    await t.pumpAndSettle();
    expect(center.dx - t.getCenter(target).dx, closeTo(72, .001));
  });

  testWidgets('交叉与错时淡变分离，退出项不可点，动势支持快速反向', (t) async {
    var taps = 0;
    Widget frame(int id, OhosTransitionType type) => _host(
      OhosTransitionSwitcher(
        type: type,
        turns: .1,
        child: GestureDetector(
          key: ValueKey(id),
          onTap: () => taps += id,
          child: Text('item$id'),
        ),
      ),
    );
    double alpha(int id) => t
        .widget<Opacity>(
          find
              .ancestor(
                of: find.text('item$id'),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    for (final type in OhosTransitionType.values) {
      await t.pumpWidget(frame(1, type));
      await t.pumpWidget(frame(2, type));
      await t.pump(const Duration(milliseconds: 75));
      expect(alpha(1), inExclusiveRange(0, 1));
      if (type == OhosTransitionType.fadeThrough) {
        expect(alpha(2), 0);
      } else {
        expect(alpha(2), greaterThan(0));
      }
      expect(find.text('item1').hitTestable(), findsNothing);
      await t.pumpWidget(frame(1, type));
      await t.pumpAndSettle();
      expect(find.text('item1'), findsOneWidget);
      expect(find.text('item2'), findsNothing);
      await t.tap(find.text('item1'));
    }
    expect(taps, 3);
  });

  testWidgets('气泡自动淡出包含在总时长内，替换信号即时清理', (t) async {
    final key = GlobalKey();
    final signal = ValueNotifier(0);
    addTearDown(signal.dispose);
    await t.pumpWidget(_host(Text('anchor', key: key)));
    Future<void> show() => showOhosPopup(
      context: key.currentContext!,
      targetKey: key,
      content: '气泡',
      dismissSignal: signal,
      duration: const Duration(seconds: 1),
    );
    final first = show();
    await t.pump();
    await t.pump(const Duration(milliseconds: 850));
    await t.pump(const Duration(milliseconds: 75));
    final opacity = t.widget<Opacity>(
      find.ancestor(of: find.text('气泡'), matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, inExclusiveRange(0, 1));
    await t.pump(const Duration(milliseconds: 75));
    await first;
    expect(find.text('气泡'), findsNothing);
    final second = show();
    await t.pump();
    signal.value++;
    await second;
    await t.pump();
    expect(find.text('气泡'), findsNothing);
  });
  testWidgets('单栏切换保持编辑器，横向移动中扩大为双栏立即停止', (t) async {
    Widget panes(double width, bool detail) => _host(
      SizedBox(
        width: width,
        child: OhosAdaptivePanes(
          list: const Text('list'),
          detail: const TextField(key: _target),
          showDetail: detail,
        ),
      ),
    );
    await t.pumpWidget(panes(360, false));
    await t.pumpWidget(panes(360, true));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.getTopLeft(find.byKey(_target)).dx, inExclusiveRange(220, 580));
    expect(find.text('list').hitTestable(), findsNothing);
    final editor = t.state(find.byKey(_target));
    await t.pumpWidget(panes(800, true));
    expect(t.state(find.byKey(_target)), same(editor));
    // 只观察分栏自身的轨迹，编辑器内部可能仍有独立的 ticker。
    for (final ms in [0, 80, 350]) {
      await t.pump(Duration(milliseconds: ms));
      expect(t.getTopLeft(find.byKey(_target)).dx, 281);
      expect(t.getTopLeft(find.text('list')).dx, 0);
    }
  });

  testWidgets('非线性投影随受力方向变化，墨屏禁用且命中区域不变', (t) async {
    var taps = 0;
    Widget frame(double x, {bool ink = false}) => _host(
      SizedBox.square(
        dimension: 150,
        child: OhosElasticTransform(
          displacement: Offset(x, 0),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: const SizedBox.expand(key: _target),
          ),
        ),
      ),
      ink: ink,
    );
    final matrix = find.descendant(
      of: find.byType(OhosElasticTransform),
      matching: find.byType(Transform),
    );
    for (final x in [80.0, -80.0]) {
      await t.pumpWidget(frame(x));
      final transform = t.widget<Transform>(matrix);
      expect(transform.transform.entry(3, 0) * x, lessThan(0));
      expect(transform.transformHitTests, isFalse);
      await t.tapAt(const Offset(330, 300));
    }
    expect(taps, 2);
    await t.pumpWidget(frame(100, ink: true));
    expect(t.widget<Transform>(matrix).transform.isIdentity(), isTrue);
  });
}
