part of 'desktop_page.dart';

/// A single shaded ribbon on the tablet desktop.
class _Ribbon extends CustomPainter {
  const _Ribbon(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffefa9b9), Color(0xfff5cebc), Color(0xffe4dd90)],
        ).createShader(bounds),
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00fff4ef), Color(0xbaf9e5ed)],
        ).createShader(bounds),
    );
    canvas.save();
    canvas.scale(size.width / 1000, size.height / 645);
    final ribbon = Path()
      ..moveTo(111, 567)
      ..cubicTo(115, 398, 184, 242, 340, 236)
      ..cubicTo(439, 232, 411, 405, 496, 405)
      ..cubicTo(599, 405, 571, 159, 457, 208)
      ..cubicTo(411, 228, 466, 368, 604, 385)
      ..cubicTo(798, 410, 702, 170, 839, 189)
      ..cubicTo(966, 208, 897, 430, 764, 411)
      ..cubicTo(635, 400, 657, 151, 516, 184)
      ..cubicTo(385, 216, 361, 462, 220, 428)
      ..cubicTo(106, 400, 205, 214, 246, 307)
      ..cubicTo(285, 396, 438, 236, 306, 191)
      ..cubicTo(237, 168, 169, 205, 89, 258);
    final arc = ribbon.computeMetrics().first;
    const tint = [
      Color(0xffebbeb8),
      Color(0xffe35470),
      Color(0xfff89482),
      Color(0xfffff29a),
      Color(0xffb8ca48),
      Color(0xffff9395),
      Color(0xfff9d06e),
      Color(0xffdeeb75),
      Color(0xffde4559),
      Color(0xffff9b9e),
      Color(0xffe74854),
    ];
    // Join the five colour stops of adjacent cross sections into one mesh.
    // Separate strokes leave thin seams on outer bends when the canvas scales.
    const stops = [0.0, .14, .52, .83, 1.0];
    final points = <Offset>[];
    final colors = <Color>[];
    final indices = <int>[];
    final steps = (arc.length / 2).ceil();
    for (var step = 0; step <= steps; step++) {
      final fraction = step / steps;
      final t = arc.getTangentForOffset(arc.length * fraction)!;
      final k = fraction * (tint.length - 1);
      final i = math.min(k.floor(), tint.length - 2);
      final base = Color.lerp(tint[i], tint[i + 1], k - i)!;
      final normal = Offset(-t.vector.dy, t.vector.dx);
      final light = normal.dy * .7 + normal.dx * .3;
      final shades = [
        Color.lerp(base, Colors.white, .52 + light * .4)!,
        Color.lerp(base, Colors.white, .29 + light * .35)!,
        base,
        Color.lerp(base, const Color(0xff781442), .19 + light * .12)!,
        Color.lerp(base, Colors.white, .50 - light * .47)!,
      ];
      if (step == 0 || step == steps) {
        final cap = Rect.fromCircle(center: t.position, radius: 44);
        final gradient = LinearGradient(
          begin: Alignment(-normal.dx, -normal.dy),
          end: Alignment(normal.dx, normal.dy),
          colors: shades,
          stops: stops,
        );
        canvas.drawOval(cap, Paint()..shader = gradient.createShader(cap));
      }
      colors.addAll(shades);
      for (final (index, stop) in stops.indexed) {
        final j = points.length;
        points.add(t.position + normal * (stop * 88 - 44));
        if (step == 0 || index == 0) continue;
        final prev = j - stops.length;
        indices.addAll([prev - 1, prev, j, prev - 1, j, j - 1]);
      }
    }
    final mesh = Vertices(
      VertexMode.triangles,
      points,
      colors: colors,
      indices: indices,
    );
    canvas.drawVertices(mesh, BlendMode.dst, Paint());
    mesh.dispose();
    canvas.restore();
    if (dark) canvas.drawRect(bounds, Paint()..color = const Color(0xb41b102f));
  }

  @override
  bool shouldRepaint(_Ribbon oldDelegate) => dark != oldDelegate.dark;
}

class _Starlight extends CustomPainter {
  const _Starlight();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, 1.42),
          radius: 1.13,
          colors: [
            Color(0xff020c24),
            Color(0xff052a59),
            Color(0xff0a58a4),
            Color(0xff70d9ff),
            Color(0xff0c78c2),
            Color(0xff052759),
            Color(0xff010617),
            Color(0xff000310),
          ],
          stops: [0, .52, .609, .632, .647, .69, .81, 1],
        ).createShader(bounds),
    );
    final random = math.Random(353);
    final paint = Paint();
    for (int i = 0; i < 5300; i++) {
      final near = i > 1450;
      final x = random.nextDouble() * w;
      final y = near
          ? h * 1.21 -
                math.sqrt(
                  math.max(
                    0,
                    math.pow(.715 * h, 2) - (x - w / 2) * (x - w / 2),
                  ),
                ) +
                (random.nextDouble() - random.nextDouble()) * h * .105
          : random.nextDouble() * h;
      final r = random.nextDouble();
      paint.color = Color.lerp(
        const Color(0xff428afe),
        Colors.white,
        r,
      )!.withValues(alpha: r * .76);
      canvas.drawCircle(Offset(x, y), r * r * 1.25 + .18, paint);
    }
  }

  @override
  bool shouldRepaint(_Starlight oldDelegate) => false;
}

class _Aurora extends CustomPainter {
  const _Aurora(this.violet);
  final bool violet;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, .52),
          radius: 1.1,
          colors: [
            violet ? const Color(0xff633e8d) : const Color(0xff1c4d80),
            const Color(0xff0b1b36),
            const Color(0xff050812),
          ],
        ).createShader(bounds),
    );
    final paint = Paint()..style = PaintingStyle.stroke;
    for (final side in [-1, 1]) {
      canvas.save();
      if (side == 1) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      for (int i = 0; i < 145; i++) {
        final t = i / 144;
        final path = Path()
          ..moveTo(-w * .05, h * (.05 + .45 * t))
          ..cubicTo(
            w * (.34 - .28 * t),
            h * (-.05 + .16 * t),
            w * (.20 + .06 * t),
            h * (.91 - .6 * t),
            w * .96,
            h * (.75 + .46 * t),
          );
        paint
          ..strokeWidth = 1.5
          ..shader = LinearGradient(
            colors: [
              violet ? const Color(0xff976aff) : const Color(0xff5c88ff),
              const Color(0xffb8e8ff),
              const Color(0xff3262e9),
              const Color(0x001f47cc),
            ],
          ).createShader(bounds)
          ..color = Colors.white.withValues(
            alpha: .025 + .35 * math.pow(math.sin(t * math.pi * 3), 12),
          );
        canvas.drawPath(path, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Aurora oldDelegate) => violet != oldDelegate.violet;
}
