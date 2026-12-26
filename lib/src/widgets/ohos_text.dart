import '../material_compat.dart';

import 'cockpit_layout.dart';
import '../theme/ohos_motion.dart';
import '../theme/ohos_theme.dart';

import 'device_selection.dart';
import 'device_style.dart';
import 'ohos_press_feedback.dart';
import 'ohos_selection_toolbar.dart';

/// Text level of [OhosText], mirroring the HarmonyOS typography scale.
enum OhosTextLevel {
  /// 36sp bold, first-screen hero text.
  displayLarge,

  /// 32sp bold.
  displayMedium,

  /// 28sp headline.
  headlineLarge,

  /// 24sp headline.
  headlineMedium,

  /// 20sp title.
  titleLarge,

  /// 17sp title.
  titleMedium,

  /// 16sp title.
  titleSmall,

  /// 16sp body.
  bodyLarge,

  /// 15sp body.
  bodyMedium,

  /// 14sp body.
  bodySmall,

  /// 16sp medium label.
  labelLarge,

  /// 14sp label.
  labelMedium,

  /// 12sp caption.
  labelSmall,
}

/// A text widget bound to the HarmonyOS typography tokens, the `ohos_ui`
/// counterpart of Material's [Text]. Picks the matching [OhosTextLevel]
/// style from the surrounding [OhosTheme].
class OhosText extends StatelessWidget {
  const OhosText(
    this.data, {
    super.key,
    this.level = OhosTextLevel.bodyLarge,
    this.color,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.marquee = false,
  });

  /// The text to display.
  final String data;

  /// Typography level.
  final OhosTextLevel level;

  /// Overrides the text color.
  final Color? color;

  /// Maximum number of lines.
  final int? maxLines;

  /// Overflow behavior.
  final TextOverflow? overflow;

  /// Text alignment.
  final TextAlign? textAlign;

  /// 单行超长文本往返滚动。关闭动画时改为可手动横滑。
  final bool marquee;

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    final TextStyle? base = switch (level) {
      OhosTextLevel.displayLarge => theme.typography.displayLarge,
      OhosTextLevel.displayMedium => theme.typography.displayMedium,
      OhosTextLevel.headlineLarge => theme.typography.headlineLarge,
      OhosTextLevel.headlineMedium => theme.typography.headlineMedium,
      OhosTextLevel.titleLarge => theme.typography.titleLarge,
      OhosTextLevel.titleMedium => theme.typography.titleMedium,
      OhosTextLevel.titleSmall => theme.typography.titleSmall,
      OhosTextLevel.bodyLarge => theme.typography.bodyLarge,
      OhosTextLevel.bodyMedium => theme.typography.bodyMedium,
      OhosTextLevel.bodySmall => theme.typography.bodySmall,
      OhosTextLevel.labelLarge => theme.typography.labelLarge,
      OhosTextLevel.labelMedium => theme.typography.labelMedium,
      OhosTextLevel.labelSmall => theme.typography.labelSmall,
    };
    if (marquee && !restrictedCockpit(context)) {
      final style = DefaultTextStyle.of(
        context,
      ).style.merge(base).copyWith(color: color);
      return LayoutBuilder(
        builder: (context, c) {
          final direction = Directionality.of(context);
          final line = Text(
            data,
            style: style,
            maxLines: 1,
            softWrap: false,
            textAlign: textAlign,
          );
          if (!c.hasBoundedWidth || c.maxWidth <= 0) return line;
          final measure = TextPainter(
            text: TextSpan(text: data, style: style),
            textDirection: direction,
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final distance = measure.width - c.maxWidth;
          measure.dispose();
          if (distance <= 0) return line;
          final duration = ohosMotion(
            context,
            Duration(milliseconds: (distance * 32).round().clamp(1500, 90000)),
          );
          if (duration == Duration.zero ||
              MediaQuery.disableAnimationsOf(context)) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: line,
            );
          }
          return _Marquee(
            key: ValueKey((data, distance, duration)),
            distance: distance,
            duration: duration,
            rtl: direction == TextDirection.rtl,
            child: line,
          );
        },
      );
    }
    final text = Text(
      data,
      maxLines: marquee ? 1 : maxLines,
      overflow: marquee ? TextOverflow.ellipsis : overflow,
      textAlign: textAlign,
      style: color != null
          ? base?.copyWith(color: color)
          : base ?? TextStyle(fontSize: 16, color: theme.textPrimaryColor),
    );
    // Do not split an existing document selection or insert a keyboard stop
    // inside a button. An explicit SelectionContainer.disabled also wins.
    if (!isOhosPc(context) ||
        maxLines == 1 ||
        (level != OhosTextLevel.bodyLarge &&
            level != OhosTextLevel.bodyMedium &&
            level != OhosTextLevel.bodySmall) ||
        SelectionContainer.maybeOf(context) != null ||
        context.findAncestorWidgetOfExactType<SelectionContainer>() != null ||
        context.findAncestorWidgetOfExactType<OhosPressFeedback>() != null ||
        context.findAncestorWidgetOfExactType<GestureDetector>() != null ||
        Localizations.of<MaterialLocalizations>(
              context,
              MaterialLocalizations,
            ) ==
            null) {
      return text;
    }
    return deviceSelection(
      context,
      theme,
      SelectionArea(
        contextMenuBuilder: OhosSelectionToolbar.forRegion,
        child: text,
      ),
    );
  }
}

class _Marquee extends StatefulWidget {
  const _Marquee({
    super.key,
    required this.child,
    required this.distance,
    required this.duration,
    required this.rtl,
  });
  final Widget child;
  final double distance;
  final Duration duration;
  final bool rtl;
  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee>
    with SingleTickerProviderStateMixin {
  late final _movement = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);
  @override
  void dispose() {
    _movement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _movement,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      clipBehavior: Clip.none,
      child: widget.child,
    ),
    builder: (context, child) {
      final x = widget.distance * ((_movement.value - .1) / .8).clamp(0.0, 1.0);
      final left = widget.rtl ? widget.distance - x : x;
      return ClipRect(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) {
            // 设计规范「超长文本」的 16vp 渐隐带。到达首尾时让该端完整可见。
            final fraction = (16 / r.width).clamp(0.0, .5);
            return LinearGradient(
              colors: [
                left > 0 ? Colors.transparent : Colors.white,
                Colors.white,
                Colors.white,
                left < widget.distance ? Colors.transparent : Colors.white,
              ],
              stops: [0, fraction, 1 - fraction, 1],
            ).createShader(r);
          },
          child: Transform.translate(
            offset: Offset(widget.rtl ? x : -x, 0),
            child: child,
          ),
        ),
      );
    },
  );
}
