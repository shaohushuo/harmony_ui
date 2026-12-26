import '../src/material_compat.dart';
import 'package:harmony_icons/harmony_icons.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'demo_scaffold.dart';
import 'motion_page.dart';

/// 布局与动效：栅格 / 响应式断点 / 沉浸光感 / 转场动效
class LayoutPage extends StatelessWidget {
  const LayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: '布局与动效',
      children: const <Widget>[
        DemoSection(
          title: '转场动效与手势',
          description: '搜索、编辑、新建、共享容器和图片预览。试试双指缩放、旋转与下拉返回。',
          child: MotionEntry(),
        ),
        DemoSection(
          title: '栅格系统 OhosGrid',
          description: '4/8/12 列随断点切换，margin 16/24/32vp，gutter 8/12/16vp。',
          child: _GridDemo(),
        ),
        DemoSection(
          title: '响应式断点 OhosResponsiveBuilder',
          description:
              'compact(<600) 单列 / medium(600-840) 双列 / large(>=840) 四分栏。',
          child: _ResponsiveDemo(),
        ),
        DemoSection(
          title: '沉浸光感 OhosLightMaterial',
          description:
              '背景模糊 + 光池 + 边缘高光；顶部 ULTRA_THIN 渐变模糊、'
              '底部 THIN、弹层 THICK（含光感漫射）。',
          child: _LightDemo(),
        ),
        DemoSection(
          title: '动效曲线对比',
          description: '点击切换方向，比较曲线和时长。弹簧运动中可再次点击。',
          child: _MotionCurveDemo(),
        ),
      ],
    );
  }
}

class _GridDemo extends StatelessWidget {
  const _GridDemo();

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    // 彩色屏的两级填充（浅灰 #F1F3F5 / 10% 品牌蓝）压到 16 级灰阶上都会落成
    // 白色，单元整块看不见。墨屏保留同样的形式（实心圆角块 + 两级交替），只把
    // 颜色换成灰阶里读得出来的两档；取值都是 17 的倍数，正好落在灰阶格子上。
    //
    // 填充是固定的浅 / 中灰，文字也就固定深色（`textPrimaryLight`），不跟
    // `theme.textPrimaryColor` 走 —— 深色主题下那个值接近纯白，压在这种浅底上
    // 对比度不到 1.2:1，格子里的数字会整片消失。
    final List<Color> fills = theme.monochrome
        ? const <Color>[Color(0xFFDDDDDD), Color(0xFFBBBBBB)]
        : const <Color>[
            OhosColors.compBackgroundGray,
            OhosColors.emphasizeTertiary,
          ];
    return OhosGrid(
      children: <Widget>[
        for (int i = 0; i < 8; i++)
          OhosGridItem(
            columnSpan: 2,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: fills[i % fills.length],
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                '${i + 1}',
                style: const TextStyle(color: OhosColors.textPrimaryLight),
              ),
            ),
          ),
      ],
    );
  }
}

class _ResponsiveDemo extends StatelessWidget {
  const _ResponsiveDemo();

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    // 墨屏：底板与单元都换成灰阶填充，形式仍是「浅色底板 + 三级实心单元」，
    // 只是彩屏那套浅灰 / 半透明蓝在 16 级灰阶上等于白色。
    final Color panel = theme.monochrome
        ? const Color(0xFFEEEEEE)
        : OhosColors.compBackgroundGray;
    const List<Color> inkCells = <Color>[
      Color(0xFFCCCCCC),
      Color(0xFFBBBBBB),
      Color(0xFFAAAAAA),
    ];
    return OhosResponsiveBuilder(
      builder: (BuildContext context, OhosWindowSize size) {
        final int columns = size.columns;
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // 用 Wrap 而不是 Row：窄屏 + 大字号时两段文字会超过一行宽度。
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    '${size.type.name} · ${size.width.round()}vp',
                    style: const TextStyle(
                      color: OhosColors.textPrimaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$columns 列',
                    // 底板是固定浅灰（见上方 fills 的说明），次级文字也就固定
                    // 深色，不跟主题走。
                    style: const TextStyle(
                      color: OhosColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final int perRow = size.isLarge
                      ? 4
                      : size.isMedium
                      ? 2
                      : 1;
                  final double cell =
                      (constraints.maxWidth - 8 * (perRow - 1)) / perRow;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (int i = 0; i < 8; i++)
                        Container(
                          width: cell,
                          height: 36,
                          decoration: BoxDecoration(
                            color: theme.monochrome
                                ? inkCells[i % inkCells.length]
                                : const Color(
                                    0xFF0A59F7,
                                  ).withValues(alpha: 0.08 + (i % 3) * 0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '内容',
                            style: const TextStyle(
                              color: OhosColors.textPrimaryLight,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LightDemo extends StatelessWidget {
  const _LightDemo();

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Column(
      children: <Widget>[
        Stack(
          children: <Widget>[
            Container(
              height: 150,
              decoration: BoxDecoration(
                // 墨屏没有中间调：粉紫蓝渐变压下来是一段没有意义的灰带，
                // 直接用一档深灰当「背景」，THIN 退化成纯白后仍然立得住。
                color: theme.monochrome ? const Color(0xFF333333) : null,
                gradient: theme.monochrome
                    ? null
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          Color(0xFFE55392),
                          Color(0xFFA12DF7),
                          Color(0xFF4B48F7),
                        ],
                      ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: OhosLightMaterial(
                level: OhosLightMaterialLevel.thin,
                gradientFade: OhosLightFade.bottom,
                child: SizedBox(
                  height: 56,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const <Widget>[
                      Icon(OhosIcons.music_fill, size: 22),
                      SizedBox(width: 8),
                      // 320vp + 1.3x 字号下这行标题会超出，允许收缩
                      Flexible(
                        child: Text(
                          '底部悬浮 · THIN 材质',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 墨屏下 THICK 退化成一块纯白，与页面底色相同 —— 库的约定是「边界交给
        // 调用方自己的 1px 线」，这里补上，否则演示只剩一行没有载体的文字。
        //
        // 必须用 `foregroundDecoration`：那块白底不透明，画在 `decoration` 里的
        // 线会被同一个矩形的子节点整块盖住，真机上仍然看不到边界。
        Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: theme.monochrome
                ? Border.all(color: theme.dividerColor)
                : null,
          ),
          child: OhosLightMaterial(
            level: OhosLightMaterialLevel.thick,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            effectTuning: const OhosLightEffectTuning(scatterScale: 0.6),
            child: SizedBox(
              height: 72,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(OhosIcons.plus, color: theme.highlightColor),
                  const SizedBox(width: 8),
                  // 320vp 下这行标题会超出，允许它收缩换行
                  const Flexible(
                    child: Text(
                      '任意位置弹层 · THICK + 漫射',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MotionCurveDemo extends StatefulWidget {
  const _MotionCurveDemo();

  @override
  State<_MotionCurveDemo> createState() => _MotionCurveDemoState();
}

class _MotionCurveDemoState extends State<_MotionCurveDemo> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Column(
      children: <Widget>[
        OhosPressFeedback(
          semanticLabel: '切换弹簧方向',
          onTap: () => setState(() => _pressed = !_pressed),
          child: SizedBox(
            height: 60,
            width: double.infinity,
            child: OhosSpringBuilder(
              value: _pressed ? .7 : -.7,
              spring: const OhosSpring(),
              builder: (context, x, child) =>
                  Align(alignment: Alignment(x, 0), child: child),
              child: Icon(Icons.circle, size: 36, color: theme.highlightColor),
            ),
          ),
        ),
        const SizedBox(height: 12),
        MotionCurveBars(expanded: _pressed),
      ],
    );
  }
}
