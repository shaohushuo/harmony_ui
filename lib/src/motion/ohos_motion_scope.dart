import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import '../widgets/device_type_stub.dart'
    if (dart.library.io) '../widgets/device_type_io.dart';

/// 宿主报告的材质能力、应用启用状态和流畅优先档位。
typedef OhosMaterialCapabilities = ({
  bool supported,
  bool enabled,
  bool lowPower,
});

/// 查询 API 26 的材质能力与应用配置。系统未提供时返回 null。
Future<OhosMaterialCapabilities?> readOhosMaterialCapabilities() async {
  if (!isOhosHost) return null;
  try {
    final data = await const MethodChannel(
      'harmony_ui/fold',
    ).invokeListMethod<bool>('materialCapabilities');
    if (data != null && data.length == 3) {
      return (supported: data[0], enabled: data[1], lowPower: data[2]);
    }
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
  return null;
}

/// 应用选择的光感强度，与设备算力档位相互独立。
enum OhosLightStrength { weak, balanced, strong }

/// 放在 Navigator 上方。durationScale 为时长倍率，0 关闭装饰动效。
/// 宿主可用 ValueListenableBuilder 将用户偏好的变化传给 lightStrength。
class OhosMotionScope extends InheritedTheme {
  const OhosMotionScope({
    super.key,
    this.durationScale = 1,
    this.lightStrength = OhosLightStrength.balanced,
    this.scrollPhysics,
    required super.child,
  }) : assert(durationScale >= 0 && durationScale < double.infinity);

  final double durationScale;
  final OhosLightStrength lightStrength;

  /// 未设置时仅手机自动启用回弹，显式 true 可在其他设备预览。
  final bool? scrollPhysics;

  static OhosMotionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OhosMotionScope>();

  @override
  Widget wrap(BuildContext context, Widget child) => OhosMotionScope(
    durationScale: durationScale,
    lightStrength: lightStrength,
    scrollPhysics: scrollPhysics,
    child: child,
  );

  @override
  bool updateShouldNotify(OhosMotionScope oldWidget) =>
      oldWidget.durationScale != durationScale ||
      oldWidget.lightStrength != lightStrength ||
      oldWidget.scrollPhysics != scrollPhysics;
}
