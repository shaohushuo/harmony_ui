import 'package:flutter/widgets.dart';

import '../motion/ohos_motion_scope.dart';
import 'ohos_theme.dart';

/// 装饰过渡同时听从系统的减少动态效果设置和当前屏幕的视觉策略。
/// 状态指示（如加载游标）另走 statusMotion，计时器与手势阈值也不缩短。
Duration ohosMotion(BuildContext context, Duration base) =>
    MediaQuery.maybeDisableAnimationsOf(context) == true
    ? Duration.zero
    : OhosTheme.of(context).policy.scaleMotion(base) *
          (OhosMotionScope.maybeOf(context)?.durationScale ?? 1);
