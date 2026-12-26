import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import '../pages/kit_page.dart';
import 'experience.dart';

class LightPage extends StatefulWidget {
  const LightPage({super.key});
  @override
  State<LightPage> createState() => _LightState();
}

class _LightState extends State<LightPage> with SingleTickerProviderStateMixin {
  int level = 2;
  Alignment light = Alignment.center;
  OhosLightStrength local = OhosLightStrength.balanced;
  late final pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = Experience.maybeOf(context);
    final strength = prefs?.light ?? local;
    final theme = OhosTheme.of(context);
    final enabled = OhosMotion.enabledOf(context) && theme.policy.allowsGlow;
    pulse.duration = OhosMotion.duration(
      context,
      const Duration(milliseconds: 900),
    );
    final shape = BorderRadius.circular(24);
    return SceneFrame(
      title: '沉浸光感',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('在照片上移动光源', style: theme.typography.titleMedium),
          const SizedBox(height: 12),
          OhosMotionScope(
            lightStrength: strength,
            durationScale: OhosMotionScope.maybeOf(context)?.durationScale ?? 1,
            child: ClipRRect(
              borderRadius: shape,
              child: SizedBox(
                height: 224,
                child: LayoutBuilder(
                  builder: (context, box) {
                    void track(Offset p) {
                      if (!enabled) return;
                      setState(
                        () => light = Alignment(
                          (p.dx / box.maxWidth * 2 - 1).clamp(-1, 1),
                          (p.dy / box.maxHeight * 2 - 1).clamp(-1, 1),
                        ),
                      );
                      if (!pulse.isAnimating) pulse.forward(from: 0);
                    }

                    return GestureDetector(
                      onPanDown: (d) => track(d.localPosition),
                      onPanUpdate: (d) => track(d.localPosition),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const ScenePhoto(1, label: '日落海崖'),
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: OhosPressShadow(
                              type: OhosPressShadowType.blendGradient,
                              borderRadius: shape,
                              child: OhosLightMaterial(
                                level: OhosLightMaterialLevel.values[level],
                                borderRadius: shape,
                                glowAlignment: light,
                                animationValue: (light.x + 1) / 2,
                                child: Center(
                                  child: Text(
                                    OhosLightMaterialLevel.values[level].name,
                                    style: theme.typography.titleMedium,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (enabled)
                            IgnorePointer(
                              child: AnimatedBuilder(
                                animation: pulse,
                                builder: (_, _) => CustomPaint(
                                  painter: _LightTrail(
                                    light,
                                    pulse.value,
                                    strength,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OhosSegmentedButton<int>(
            selected: strength.index,
            segments: const [
              OhosSegment(value: 0, label: '弱'),
              OhosSegment(value: 1, label: '均衡'),
              OhosSegment(value: 2, label: '强'),
            ],
            onSelected: (i) {
              final s = OhosLightStrength.values[i];
              if (prefs != null) {
                prefs.change(() => prefs.strength = s);
              } else {
                setState(() => local = s);
              }
              if (enabled) pulse.forward(from: 0);
            },
          ),
          OhosSlider(
            value: level.toDouble(),
            min: 0,
            max: 4,
            divisions: 4,
            onChanged: (v) => setState(() => level = v.round()),
          ),
          const Text('拖动滑块切换五档材质。强档叠加跟随触点的粒子。'),
          const SizedBox(height: 20),
          Text('点光源与受光面', style: theme.typography.titleMedium),
          const PointLightDemo(),
          Text('按压阴影', style: theme.typography.titleMedium),
          const PressShadowDemo(),
        ],
      ),
    );
  }
}

class _LightTrail extends CustomPainter {
  const _LightTrail(this.light, this.t, this.strength);
  final Alignment light;
  final double t;
  final OhosLightStrength strength;
  @override
  void paint(Canvas canvas, Size size) {
    final center = light.alongSize(size);
    final r = 36.0 + strength.index * 22;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: .18 + .13 * strength.index),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, paint);
    if (strength != OhosLightStrength.strong) return;
    paint
      ..shader = null
      ..color = Colors.white.withValues(alpha: .8 * (1 - t));
    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(
        center + Offset.fromDirection(i * 2.4 + t, 10 + (i % 6 + 1) * 14 * t),
        1 + i % 3 * .65 * (1 - t),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LightTrail oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.t != t ||
      oldDelegate.strength != strength;
}
