import 'package:flutter/painting.dart';

import 'ohos_theme.dart';

/// 单选、复选和开关共用 ohos_id_alpha_disabled（浅色和深色均为 0.4）。
/// 在保留原有透明度的前提下降低强度。描边主题使用策略的实色灰阶。
Color choiceColor(OhosThemeData theme, Color base, bool enabled) {
  if (enabled || base.a == 0) return base;
  final policy = theme.policy;
  return theme.usesOutlines
      ? policy.disabledFill(base)
      : policy.tint(base, base.a * 0.4);
}
