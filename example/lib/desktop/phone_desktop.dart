part of 'desktop_page.dart';

// Source and column order are documented in doc/DEMO-DEPLOYMENT.md.
// The downloaded strip stays intact. Sample a single 300 px icon per tile.
const _systemIcons = {
  '完整画廊': 0,
  '沿岸相册': 0,
  '沉浸光感': 9,
  '主题中心': 13,
  '体验设置': 14,
  '图标库': 7,
  '阅读显示': 10,
  '岛上通讯录': 15,
  '岸边唱片': 12,
  '潮汐手记': 2,
  '离线资料': 1,
};

class _SystemGlyph extends StatelessWidget {
  const _SystemGlyph(this.index, this.extent, this.fallback);
  final int index;
  final double extent;
  final IconData fallback;
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    Widget plain() => Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(extent * .28),
        border: Border.all(color: theme.textPrimaryColor),
      ),
      child: Icon(fallback, size: extent * .54, color: theme.textPrimaryColor),
    );
    return SizedBox.square(
      dimension: extent,
      child: theme.usesOutlines
          ? plain()
          : Image.asset(
              'assets/desktop/harmony-os-5-premium-apps2.webp',
              cacheWidth: 3030,
              fit: BoxFit.cover,
              alignment: Alignment(index / 7.5 - 1, 0),
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => plain(),
            ),
    );
  }
}

class _PhoneApps extends StatelessWidget {
  const _PhoneApps({required this.icon, required this.unit});
  final Widget Function(_App, {Widget? tile, double? extent}) icon;
  final double unit;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final ink = theme.usesOutlines;
    final scale = MediaQuery.textScalerOf(context).scale(13);
    return LayoutBuilder(
      builder: (context, box) {
        final step = box.maxWidth * .23;
        final width = step + unit;
        final row = unit + scale * 1.45 + 6;
        final gap = unit * .28;
        final cardHeight = unit + row + gap;
        final radius = BorderRadius.circular(unit * .53);
        Widget small(int index) => SizedBox(
          width: step,
          child: icon(_apps[index], extent: unit),
        );
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: step * 2,
                  child: icon(
                    _apps[1],
                    tile: ClipRRect(
                      borderRadius: radius,
                      child: SizedBox(
                        width: width,
                        height: cardHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const ScenePhoto(0, label: '沿岸灯塔'),
                            if (!ink)
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.center,
                                    colors: [
                                      Color(0x66003068),
                                      Color(0x00003068),
                                    ],
                                  ),
                                ),
                              ),
                            Positioned(
                              left: 12,
                              top: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ink
                                      ? theme.cardColor
                                      : const Color(0x99405268),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '8 个场景',
                                  style: TextStyle(
                                    color: ink
                                        ? theme.textPrimaryColor
                                        : Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: step * 2,
                      child: icon(
                        _apps[4],
                        tile: Container(
                          width: width,
                          height: unit,
                          padding: EdgeInsets.symmetric(horizontal: unit * .18),
                          decoration: BoxDecoration(
                            border: ink
                                ? Border.all(color: theme.textPrimaryColor)
                                : null,
                            color: ink
                                ? theme.cardColor
                                : theme.isDark
                                ? const Color(0xff263550)
                                : const Color(0xffedf5ff),
                            borderRadius: radius,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text.rich(
                                    TextSpan(
                                      text: '42 ',
                                      style: TextStyle(
                                        color: theme.textPrimaryColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 22,
                                      ),
                                      children: const [
                                        TextSpan(
                                          text: '个控件',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              CircleAvatar(
                                radius: unit * .31,
                                backgroundColor: ink
                                    ? theme.textPrimaryColor
                                    : const Color(0xffff8425),
                                child: Icon(
                                  Icons.widgets_rounded,
                                  size: unit * .39,
                                  color: ink ? theme.cardColor : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: gap),
                    Row(children: [small(2), small(3)]),
                  ],
                ),
              ],
            ),
            SizedBox(height: gap),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [small(5), small(7), small(0), small(8)],
            ),
          ],
        );
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Align(alignment: Alignment.bottomCenter, child: content),
          ),
        );
      },
    );
  }
}

class _Glass extends CustomPainter {
  const _Glass(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final w = size.width, h = size.height;
    void fill(Gradient g, Rect rect) =>
        canvas.drawOval(rect, Paint()..shader = g.createShader(rect));
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xff102448), Color(0xff0f3359), Color(0xff11223c)]
              : const [Color(0xff5999c1), Color(0xff7297bf), Color(0xff86b2cc)],
        ).createShader(bounds),
    );
    final r = h * .378;
    final outer = Rect.fromCircle(center: Offset(w * .51, h * .508), radius: r);
    fill(
      RadialGradient(
        stops: const [0, .63, .81, .90, .95, .985, 1],
        colors: dark
            ? const [
                Color(0xff0f325a),
                Color(0xff102748),
                Color(0xff033b6b),
                Color(0xff0066ad),
                Color(0xff697095),
                Color(0xff2f4d94),
                Color(0xff06143d),
              ]
            : const [
                Color(0xff679dc1),
                Color(0xff5d94be),
                Color(0xff058cd1),
                Color(0xff168cd6),
                Color(0xffe9d8bc),
                Color(0xff84a0c2),
                Color(0xff204983),
              ],
      ),
      outer,
    );
    final inner = Rect.fromCircle(
      center: Offset(w * .51, h * .61),
      radius: h * .317,
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(outer));
    fill(
      RadialGradient(
        stops: const [0, .70, .83, .923, .966, .99, 1],
        colors: dark
            ? const [
                Color(0xff162849),
                Color(0xff162849),
                Color(0xff172e50),
                Color(0xff2563a3),
                Color(0xff634e6c),
                Color(0xff5d7ba9),
                Color(0xff14305e),
              ]
            : const [
                Color(0xff6788ae),
                Color(0xff7094b9),
                Color(0xff6091bf),
                Color(0xff5693bf),
                Color(0xffc1afb1),
                Color(0xff7192bb),
                Color(0xff23437b),
              ],
      ),
      inner,
    );
    final lens = Path()
      ..moveTo(.15 * w, .383 * h)
      ..cubicTo(.28 * w, .265 * h, .74 * w, .246 * h, 1.06 * w, .468 * h)
      ..cubicTo(.72 * w, .309 * h, .49 * w, .332 * h, .18 * w, .383 * h)
      ..close();
    canvas.drawPath(
      lens,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-.9, -.5),
          end: Alignment(.58, .6),
          stops: [0, .11, .22, .48, .78, 1],
          colors: [
            Color(0x665fd7ff),
            Color(0xee13267a),
            Color(0xdde99424),
            Color(0xaaf4e1da),
            Color(0x55e2e7ff),
            Color(0x00c0deff),
          ],
        ).createShader(lens.getBounds()),
    );
    fill(
      RadialGradient(
        stops: const [0, .854, .917, .962, .992, 1],
        colors: dark
            ? const [
                Color(0x00002555),
                Color(0x00002555),
                Color(0x440480fc),
                Color(0x776195f6),
                Color(0x606883a9),
                Color(0xdd102352),
              ]
            : const [
                Color(0x0000597f),
                Color(0x0000597f),
                Color(0x641696ca),
                Color(0x99eee4cd),
                Color(0xbba1909c),
                Color(0x99244c83),
              ],
      ),
      outer,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Glass oldDelegate) => oldDelegate.dark != dark;
}
