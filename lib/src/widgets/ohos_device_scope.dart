import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'device_type_stub.dart' if (dart.library.io) 'device_type_io.dart';

/// Device profiles with explicit support. A narrow PC window is still a PC.
enum OhosDeviceType { phone, pc }

/// 在独立窗口的 Navigator 上方使用，让弹窗和面板跟随当前窗口。
/// 不改变设备类型。未指定时，传统布局仍使用根导航器。
class OhosOverlayScope extends InheritedWidget {
  const OhosOverlayScope({super.key, required super.child});

  static bool useRootOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OhosOverlayScope>() == null &&
      !OhosDeviceScope.isAdaptiveOf(context);

  @override
  bool updateShouldNotify(OhosOverlayScope oldWidget) => false;
}

/// Optional override for a window or subtree. HarmonyOS phones and PCs
/// resolve automatically. Unknown devices retain the original defaults.
/// Width, orientation, keyboard and pointer presence never select a device.
///
/// Place above the Navigator for live changes across routes. Like OhosTheme,
/// a local scope is captured when a menu, dialog or sheet opens.
class OhosDeviceScope extends InheritedTheme {
  const OhosDeviceScope({
    super.key,
    required this.device,
    this.enabled = true,
    this.supportsTouch = true,
    this.logicalPixelsPerMillimeter,
    required super.child,
  }) : assert(
         logicalPixelsPerMillimeter == null ||
             (logicalPixelsPerMillimeter > 0 &&
                 logicalPixelsPerMillimeter < double.infinity),
       );

  final OhosDeviceType device;

  /// Disable profile defaults for a legacy window or control subtree.
  final bool enabled;

  /// A touch-capable PC keeps touch targets even with a mouse attached.
  final bool supportsTouch;

  /// Host calibration for the current display. DPR alone is insufficient.
  final double? logicalPixelsPerMillimeter;

  /// The explicitly installed scope, if any. For effective defaults use [deviceOf].
  static OhosDeviceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OhosDeviceScope>();

  /// Window override → build override → native device → legacy defaults.
  /// HARMONY_UI_DEVICE=legacy disables automatic styling except on a car.
  static OhosDeviceType? deviceOf(BuildContext context) =>
      isCockpitOf(context) || isVisionOf(context)
      ? null
      : _effective(maybeOf(context));

  static OhosDeviceType? _effective(OhosDeviceScope? scope) => scope == null
      ? _platform
      : scope.enabled
      ? scope.device
      : null;

  /// Read without subscribing, e.g. when taking a theme snapshot.
  static OhosDeviceType? readDevice(BuildContext context) =>
      OhosCockpitScope.read(context) != null || readVision(context)
      ? null
      : _effective(context.getInheritedWidgetOfExactType<OhosDeviceScope>());

  // A device class is stable for the isolate. Window geometry, calibration
  // and input mode are deliberately not cached here.
  static const _override = String.fromEnvironment(
    'HARMONY_UI_DEVICE',
    defaultValue: 'auto',
  );
  // A build for another profile cannot disable the native car restrictions.
  static final _native = readDeviceType();
  static final _type = _native == 'car' || _override == 'auto'
      ? _native
      : _override;
  static final OhosDeviceType? _platform = switch (_type) {
    'phone' => OhosDeviceType.phone,
    '2in1' => OhosDeviceType.pc,
    _ => null,
  };

  /// Car mode is a separate capability. Preserve the phone/PC enum.
  static bool isCockpitOf(BuildContext context) =>
      OhosCockpitScope.maybeOf(context) != null;

  /// The TV capability is independent of the legacy phone/PC enum. A local
  /// phone, PC or disabled device scope takes precedence over TV defaults.
  static bool isVisionOf(BuildContext context) =>
      !isCockpitOf(context) &&
      maybeOf(context) == null &&
      (context.dependOnInheritedWidgetOfExactType<OhosVisionScope>()?.enabled ??
          _type == 'tv');

  static bool readVision(BuildContext context) =>
      OhosCockpitScope.read(context) == null &&
      context.getInheritedWidgetOfExactType<OhosDeviceScope>() == null &&
      (context.getInheritedWidgetOfExactType<OhosVisionScope>()?.enabled ??
          _type == 'tv');

  /// Profiles with large default touch or pointing targets.
  static bool usesLargeTargetsOf(BuildContext context) =>
      isCockpitOf(context) || isVisionOf(context);

  static bool isAdaptiveOf(BuildContext context) =>
      isCockpitOf(context) || deviceOf(context) != null || isVisionOf(context);

  /// General target extent in logical pixels. Null preserves legacy layout.
  static double? minimumTargetSizeOf(BuildContext context) {
    final car = OhosCockpitScope.maybeOf(context);
    if (car != null) return car.targetExtent;
    final explicit = maybeOf(context);
    if (explicit != null) {
      return explicit.enabled ? explicit.minimumTargetSize : null;
    }
    if (isVisionOf(context)) {
      final scale = context
          .dependOnInheritedWidgetOfExactType<OhosVisionScope>()
          ?.logicalPixelsPerMillimeter;
      return scale == null || !scale.isFinite || scale <= 0 ? 56 : 40 * scale;
    }
    if (_platform == null) return null;
    return _platform == OhosDeviceType.phone ? 48 : 40;
  }

  /// General touch recommendation on phones. On PC use UX 2.1.3.3's physical
  /// minimum when calibrated, otherwise a provisional 40 logical pixels.
  double get minimumTargetSize {
    if (device == OhosDeviceType.phone) return 48;
    final scale = logicalPixelsPerMillimeter;
    if (scale == null || !scale.isFinite || scale <= 0) return 40;
    return scale * (supportsTouch ? 7 : 5);
  }

  @override
  Widget wrap(BuildContext context, Widget child) => OhosDeviceScope(
    device: device,
    enabled: enabled,
    supportsTouch: supportsTouch,
    logicalPixelsPerMillimeter: logicalPixelsPerMillimeter,
    child: child,
  );

  @override
  bool updateShouldNotify(OhosDeviceScope oldWidget) =>
      device != oldWidget.device ||
      enabled != oldWidget.enabled ||
      supportsTouch != oldWidget.supportsTouch ||
      logicalPixelsPerMillimeter != oldWidget.logicalPixelsPerMillimeter;
}

/// Optional TV preview or physical display calibration. Real HarmonyOS
/// devices reporting `tv` use this profile without a wrapper. Install above
/// the Navigator to include overlay routes. Existing device enums stay intact.
class OhosVisionScope extends InheritedTheme {
  const OhosVisionScope({
    super.key,
    this.enabled = true,
    this.logicalPixelsPerMillimeter,
    required super.child,
  }) : assert(
         logicalPixelsPerMillimeter == null ||
             (logicalPixelsPerMillimeter > 0 &&
                 logicalPixelsPerMillimeter < double.infinity),
       );

  final bool enabled;
  final double? logicalPixelsPerMillimeter;

  @override
  Widget wrap(BuildContext context, Widget child) => OhosVisionScope(
    enabled: enabled,
    logicalPixelsPerMillimeter: logicalPixelsPerMillimeter,
    child: child,
  );

  @override
  bool updateShouldNotify(OhosVisionScope oldWidget) =>
      enabled != oldWidget.enabled ||
      logicalPixelsPerMillimeter != oldWidget.logicalPixelsPerMillimeter;
}

/// Trusted host travel status. A stationary vehicle is not necessarily parked.
enum OhosTravelState { unknown, parked, moving, disconnected }

/// The audience of this window, independent of the steering wheel side.
enum OhosCockpitSeat { unknown, driver, shared, passenger }

/// Immutable per-window host snapshot. Do not derive permissions from window
/// geometry. Publish a disconnected snapshot when the signal expires.
@immutable
class OhosCockpitData {
  OhosCockpitData({
    this.travel = OhosTravelState.unknown,
    this.seat = OhosCockpitSeat.unknown,
    this.passengerIsolated = false,
    this.rightHandDrive = false,
    this.hiCar = false,
    this.systemInsets,
    this.usableArea,
    this.logicalPixelsPerMillimeter,
    this.voiceAvailable = false,
    Set<String> approvedActions = const {},
  }) : approvedActions = Set.unmodifiable(approvedActions);

  final OhosTravelState travel;
  final OhosCockpitSeat seat;

  /// True only for a host-certified independent passenger surface.
  final bool passengerIsolated;
  final bool rightHandDrive;
  final bool hiCar;

  /// Actual host bars in logical pixels. Use zero for already inset windows.
  final EdgeInsets? systemInsets;

  /// Unobstructed, reachable rectangle supplied in local window coordinates.
  final Rect? usableArea;
  final double? logicalPixelsPerMillimeter;
  final bool voiceAvailable;

  /// Host-approved short actions, valid only for this window and snapshot.
  final Set<String> approvedActions;

  bool get restricted =>
      seat == OhosCockpitSeat.unknown ||
      !(travel == OhosTravelState.parked ||
          (travel == OhosTravelState.moving &&
              seat == OhosCockpitSeat.passenger &&
              passengerIsolated));

  /// A voice command needs both a live voice channel and explicit permission.
  /// Complex operations always require an unrestricted window.
  bool allows(String action, {bool voice = false, bool complex = false}) {
    if (action.isEmpty ||
        seat == OhosCockpitSeat.unknown ||
        travel == OhosTravelState.unknown ||
        travel == OhosTravelState.disconnected) {
      return false;
    }
    if (!approvedActions.contains(action) || (voice && !voiceAvailable)) {
      return false;
    }
    return !complex || !restricted;
  }

  /// Use 15.4 mm on calibrated panels. 56 is a project fallback, not a
  /// conversion from DPR. Hard parent constraints still take precedence.
  double get targetExtent {
    final scale = logicalPixelsPerMillimeter;
    if (scale == null ||
        !scale.isFinite ||
        scale <= 0 ||
        !(scale * 15.4).isFinite) {
      return 56;
    }
    return scale * 15.4;
  }

  /// Project fallback for HiCar previews only. Real system bars and physical
  /// obstructions must come from the window host. Never mirror them for RTL.
  Rect viewport(Size size, EdgeInsets platform) {
    final full = Offset.zero & size;
    if (!size.isFinite || size.isEmpty) return Rect.zero;
    final bars =
        systemInsets ??
        (hiCar
            ? EdgeInsets.only(
                left: size.height * 2 >= size.width ? 64 : 0,
                bottom: size.height * 2 <= size.width ? 64 : 0,
              )
            : EdgeInsets.zero);
    if (!bars.isNonNegative || !(usableArea?.isFinite ?? true)) {
      return Rect.zero;
    }
    final area = platform
        .deflateRect(full)
        .intersect(bars.deflateRect(full))
        .intersect(usableArea ?? full);
    return area.isEmpty || !area.isFinite ? Rect.zero : area;
  }

  @override
  bool operator ==(Object other) =>
      other is OhosCockpitData &&
      other.travel == travel &&
      other.seat == seat &&
      other.passengerIsolated == passengerIsolated &&
      other.rightHandDrive == rightHandDrive &&
      other.hiCar == hiCar &&
      other.systemInsets == systemInsets &&
      other.usableArea == usableArea &&
      other.logicalPixelsPerMillimeter == logicalPixelsPerMillimeter &&
      other.voiceAvailable == voiceAvailable &&
      setEquals(other.approvedActions, approvedActions);

  @override
  int get hashCode => Object.hash(
    travel,
    seat,
    passengerIsolated,
    rightHandDrive,
    hiCar,
    systemInsets,
    usableArea,
    logicalPixelsPerMillimeter,
    voiceAvailable,
    Object.hashAllUnordered(approvedActions),
  );
}

/// Install once above OhosTheme and the Navigator for live host updates.
/// On HarmonyOS car the absence of this scope implies a restricted snapshot.
/// HiCar projection on a phone always requires explicit host identification.
class OhosCockpitScope extends InheritedWidget {
  const OhosCockpitScope({super.key, required this.data, required super.child});
  final OhosCockpitData data;

  static final OhosCockpitData? _host = OhosDeviceScope._type == 'car'
      ? OhosCockpitData()
      : null;
  static OhosCockpitData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OhosCockpitScope>()?.data ??
      _host;
  static OhosCockpitData? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<OhosCockpitScope>()?.data ?? _host;

  /// Recheck the live permission at the point of dispatch, including after
  /// asynchronous work. Use the same action ID for keys, touch and voice.
  static bool invoke(
    BuildContext context,
    String action,
    VoidCallback callback, {
    bool voice = false,
    bool complex = false,
  }) {
    if (!context.mounted) return false;
    final car = read(context);
    if (car == null
        ? voice
        : !car.allows(action, voice: voice, complex: complex)) {
      return false;
    }
    callback();
    return true;
  }

  @override
  bool updateShouldNotify(OhosCockpitScope oldWidget) => data != oldWidget.data;
}

/// Remove an unavailable business operation, including focus and semantics.
/// Pair with OhosCockpitScope.invoke for external commands and deep links.
class OhosCockpitGate extends StatelessWidget {
  const OhosCockpitGate({
    super.key,
    required this.action,
    required this.child,
    this.complex = false,
  });
  final String action;
  final bool complex;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      (OhosCockpitScope.maybeOf(context)?.allows(action, complex: complex) ??
          true)
      ? child
      : const SizedBox.shrink();
}
