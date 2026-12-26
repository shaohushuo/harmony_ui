import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';

/// 只改变所在窗口的体验参数，不更改系统设置。
class Experience extends StatefulWidget {
  const Experience({super.key, required this.child, this.device, this.onPage});
  final Widget child;
  final String? device;
  final ValueChanged<String>? onPage;

  static ExperienceState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Settings>()?.state;
  static ExperienceState of(BuildContext context) => maybeOf(context)!;

  @override
  State<Experience> createState() => ExperienceState();
}

class ExperienceState extends State<Experience> with WidgetsBindingObserver {
  double speed = 1;
  double font = 1;
  bool reduce = false;
  bool bounce = true;
  OhosLightStrength? strength;
  String? profile;
  OhosMaterialCapabilities? capability;
  int revision = 0;
  void change(VoidCallback callback) => setState(() {
    callback();
    revision++;
  });
  void page(String name) => widget.onPage?.call(name);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _read();
  }

  int _request = 0;
  Future<void> _read() async {
    final n = ++_request;
    final value = await readOhosMaterialCapabilities();
    if (mounted && n == _request && value != capability) {
      change(() => capability = value);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _read();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String deviceOf(BuildContext context) => widget.device == 'car'
      ? 'car'
      : profile ??
            widget.device ??
            (OhosDeviceScope.isVisionOf(context)
                ? 'tv'
                : OhosDeviceScope.deviceOf(context) == OhosDeviceType.pc
                ? 'pc'
                : 'phone');
  OhosLightStrength get light =>
      strength ??
      (capability?.lowPower == true ||
              capability?.supported == false ||
              capability?.enabled == false
          ? OhosLightStrength.weak
          : OhosLightStrength.balanced);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final id = widget.device == 'car' ? 'car' : profile ?? widget.device;
    final child = _Settings(
      state: this,
      revision: revision,
      device: widget.device,
      child: MediaQuery(
        data: media.copyWith(
          disableAnimations: reduce || media.disableAnimations,
          textScaler: font == 1
              ? media.textScaler
              : TextScaler.linear(media.textScaler.scale(16) / 16 * font),
        ),
        child: OhosMotionScope(
          durationScale: reduce ? 0 : 1 / speed,
          lightStrength: light,
          scrollPhysics: bounce ? (id == null ? null : id != 'pc') : false,
          child: widget.child,
        ),
      ),
    );
    if (id == null) return child;
    return OhosDeviceScope(
      device: id == 'pc' ? OhosDeviceType.pc : OhosDeviceType.phone,
      enabled: id == 'phone' || id == 'fold' || id == 'pc',
      child: child,
    );
  }
}

class _Settings extends InheritedWidget {
  const _Settings({
    required this.state,
    required this.revision,
    required this.device,
    required super.child,
  });
  final ExperienceState state;
  final int revision;
  final String? device;
  @override
  bool updateShouldNotify(_Settings oldWidget) =>
      revision != oldWidget.revision || device != oldWidget.device;
}

/// Nested and root navigation both report the nearest named page.
class ExampleObserver extends NavigatorObserver {
  ExampleObserver(this.report, {this.fallback});
  final String? fallback;
  final ValueChanged<String> report;
  final _pages = <Route<dynamic>>[];
  final _sections = <Route<dynamic>, String>{};

  static void selectSection(BuildContext context, String name) {
    final route = ModalRoute.of(context);
    final observer = Navigator.of(
      context,
    ).widget.observers.whereType<ExampleObserver>().firstOrNull;
    if (route == null || observer == null) {
      Experience.maybeOf(context)?.page(name);
      return;
    }
    observer._sections[route] = name;
    observer._sync();
  }

  void _sync() {
    final name = _pages.reversed
        .map((r) => _sections[r] ?? r.settings.name)
        .whereType<String>()
        .where((s) => s != '/')
        .firstOrNull;
    if (name != null) {
      report(name);
    } else if (_pages.isNotEmpty && fallback != null) {
      report(fallback!);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.add(route);
    // A root dialog can cover a nested desktop task without changing its page.
    if (route.settings.name != null && route.settings.name != '/') _sync();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _forget(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _forget(route);
  }

  void _forget(Route<dynamic> route) {
    _pages.remove(route);
    if (_sections.remove(route) != null || route.settings.name != null) _sync();
  }
}
