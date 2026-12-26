// Pages entry point. Native builds and the standalone gallery keep lib/main.dart.
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart' as gallery;
import 'package:ohos_ui_example/official/case_frame.dart';
import 'package:ohos_ui_example/official/catalog.dart';
import 'package:ohos_ui_example/scenes/scene_gallery.dart';
import 'package:ohos_ui_example/theme_switch.dart';

@JS('connectPreview')
external void _connect(JSFunction listener);

@JS('notifyPreview')
external void _send(JSString type, JSString value);

void notify(String type, String value) => _send(type.toJS, value.toJS);

void main() {
  if (Uri.base.queryParameters['embed'] != '1') {
    gallery.main();
    return;
  }
  WidgetsFlutterBinding.ensureInitialized();
  galleryTheme.addListener(() {
    final mode = galleryTheme.mode;
    final darkInk = mode == OhosThemeMode.ink && galleryTheme.themeData.isDark;
    notify('theme', darkInk ? 'ink_dark' : mode?.name ?? 'light');
  });
  _connect(_configure.toJS);
}

void _configure(
  JSString item,
  JSString device,
  JSString theme,
  JSNumber revision,
) {
  final mode = theme.toDart;
  if (mode == 'ink_dark') {
    showDarkInk();
  } else {
    galleryTheme.useMode(
      OhosThemeMode.values.firstWhere(
        (value) => value.name == mode,
        orElse: () => OhosThemeMode.light,
      ),
    );
  }
  final id = item.toDart;
  final scene = SceneGallery.scenes.where((s) => s.title == id).firstOrNull;
  final sample = officialCases.where((c) => c.slug == id).firstOrNull;
  if (sample == null && scene == null) return;
  runApp(
    _Preview(
      key: ValueKey((id, revision.toDartInt)),
      pc: device.toDart == 'pc',
      scene: scene,
      child: scene?.body ?? OfficialDetail(sample!),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => notify('rendered', id));
}

class _Preview extends StatelessWidget {
  const _Preview({
    super.key,
    required this.pc,
    required this.scene,
    required this.child,
  });
  final bool pc;
  final GalleryScene? scene;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return OhosThemeSwitcher(
      controller: galleryTheme,
      builder: (context, theme) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          platform: pc ? TargetPlatform.windows : TargetPlatform.android,
        ),
        home: PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) notify('browse', '');
          },
          child: child,
        ),
        builder: (context, navigator) => Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: scene == null
              ? null
              : (event) {
                  final slug = _componentAt(
                    context,
                    event.position,
                    scene!.controls,
                  );
                  if (slug != null) notify('focus', slug);
                },
          child: navigator,
        ),
      ),
    );
  }
}

// Inspect the bounds of public widgets without claiming their gestures.
// Use type checks instead of runtimeType strings, which are minified on web.
String? _componentAt(BuildContext root, Offset point, List<String> controls) {
  String? found;
  void visit(Element element) {
    if (element.widget case Offstage(offstage: true)) return;
    if (element is RenderObjectElement && element.renderObject is RenderBox) {
      final box = element.renderObject as RenderBox;
      if (!box.attached ||
          !box.hasSize ||
          !box.size.contains(box.globalToLocal(point))) {
        return;
      }
    }
    final id = switch (element.widget) {
      OhosNavigationBar() => 'bottomtab',
      OhosChipGroup() || OhosTabBar() => 'chipsgroup',
      OhosChip() => 'chips',
      OhosPageIndicator() || OhosSwiper() => 'swiper',
      OhosSubheader() => 'subheader',
      OhosImage() => 'image',
      OhosToggleButton() => 'togglebutton',
      OhosToolbar() => 'toolbar',
      OhosQrCode() => 'qrcode',
      OhosAppBar() => 'titlebar',
      OhosButton() => 'button',
      OhosRadioGroup() || OhosRadio() => 'radio',
      OhosCheckbox() => 'checkbox',
      OhosSwitch() => 'toggleswitch',
      OhosListTile() => 'list',
      OhosPatternLock() => 'patternlock',
      OhosAlphabetIndexer() => 'alphabetindexer',
      OhosSegmentedButton() => 'segmentbutton',
      OhosSearchBar() => 'search',
      OhosTextField() => 'textinput',
      OhosActionBar() => 'component_actionbar',
      OhosSlider() => 'slider',
      OhosText() => 'text',
      OhosTextClock() => 'textclock',
      OhosColorPicker() => 'color',
      OhosSelect() => 'select',
      OhosCounter() => 'counter',
      OhosRatingBar() => 'rating',
      OhosDatePicker() => 'picker',
      OhosDataPanel() => 'datapanel',
      OhosProgressIndicator() => 'progress',
      _ => null,
    };
    if (id != null && controls.contains(id)) found = id;
    element.visitChildren(visit);
  }

  root.visitChildElements(visit);
  return found;
}
