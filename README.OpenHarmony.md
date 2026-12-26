[![harmony_ui gallery](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/cover.jpg?ref=main)](https://harmonyui.shaohushuo.com/)

# harmony_ui for OpenHarmony

[Home](README.md) · [简体中文](README.OpenHarmony_CN.md) · [Live gallery](https://harmonyui.shaohushuo.com/demo/) · [pub.dev](https://pub.dev/packages/harmony_ui) · [API index](doc/ai/API-INDEX.md)

## Introduction

Build Flutter interfaces with the HarmonyOS design language. The library maps 42 controls across six categories to Flutter widgets. It uses Dart and Flutter for rendering, including simulated lighting, and the `qr` package for QR codes. See the [coverage matrix](doc/CONTROL-MATRIX.md) for individual variants.

Compare [phone, foldable phone, tablet, PC, foldable PC, TV and cockpit layouts](https://harmonyui.shaohushuo.com/lab.html?device=fold) with live Flutter previews and linked code. Try the [eight interactive examples](doc/visual/SCENES.md) to browse a coastal trail, select photos or book a ferry. The same reading settings page below adapts to light, dark, e-ink and dark e-ink displays.

![Reading settings in four themes](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/themes.jpg?ref=main)

- Repository (AtomGit): [oh-flutter/harmony_ui](https://atomgit.com/oh-flutter/harmony_ui)
- Repository (GitHub): [shaohushuo/harmony_ui](https://github.com/shaohushuo/harmony_ui)
- Companion icon package: [harmony_icons](https://pub.dev/packages/harmony_icons) (HarmonyOS Symbol font icons, published on pub.dev). Renamed from `ohos_icons`, which is now marked discontinued — the `OhosIcons` class name is unchanged.
- Changelog: [CHANGELOG.OpenHarmony.md](doc/CHANGELOG.OpenHarmony.md)

## Installation

Pick either of the two ways below.

**Option 1: Add the published pub package**

```yaml
dependencies:
  harmony_ui: ^0.6.3
  harmony_icons: ^0.1.0   # optional, companion HarmonyOS Symbol font icons
```

**Option 2: Add the git dependency of this repository**

```yaml
dependencies:
  flutter:
    sdk: flutter
  harmony_ui:
    git:
      url: https://atomgit.com/oh-flutter/harmony_ui.git
      ref: main
  harmony_icons: ^0.1.0   # optional, companion HarmonyOS Symbol font icons
```

Fetch dependencies:

```bash
flutter pub get
```

## Constraints

### Compatibility

The package requires Dart ^3.9.2. The gallery requires Dart ^3.10.7 for `hm_symbol`. Run FVM from `example/` to select [its SDK](example/.fvmrc) (`ohos/oh-3.47.5-release`). For HAP builds, use the OpenHarmony Flutter fork and DevEco Studio with the SDK specified in the [build profile](example/ohos/build-profile.json5) (API 26). See the [setup guide](example/README.md).

### Permissions

None. This is a pure UI widget library and requires no system permissions.

## Usage Example

```dart
import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

void main() {
  final theme = OhosThemeController();
  runApp(
    OhosThemeSwitcher(
      controller: theme,
      builder: (context, materialTheme) => MaterialApp(
        theme: materialTheme,
        home: OhosScaffold(
          body: Center(
            child: OhosButton(
              onPressed: theme.toggle,
              child: const Text('Toggle e-ink mode'),
            ),
          ),
        ),
      ),
    ),
  );
}
```

```bash
# Output: build the HAP and install it on the OpenHarmony emulator
cd example
fvm flutter pub get
env -u NODE_OPTIONS fvm flutter build hap --debug --no-codesign
hdc install -r build/ohos/hap/entry-default-unsigned.hap
hdc shell aa start -a EntryAbility -b com.example.ohos_ui_example
```

## Instructions

1. Wrap `MaterialApp` in `OhosThemeSwitcher` so new routes and overlays inherit the active theme.
2. Adopt widgets individually. Check parameters and defaults in the [API index](doc/ai/API-INDEX.md).
3. Explore the [lighting examples](doc/visual/OFFICIAL.md) to try a collapsing search field and a sticky category row.

## API Reference

### Widgets

Control list (mapping to the 42 controls in the official "Controls Overview"):

| Category | Control | Implementation |
| --- | --- | --- |
| Navigation | App bar | `OhosAppBar` (light material / dynamic blur / status bar band) |
| Navigation | Tab bar | `OhosTabBar` (underline / capsule, follow-scroll divider) |
| Navigation | Bottom navigation | `OhosNavigationBar` (tile / float, glow pool, badge) |
| Navigation | Page indicator / Swiper | `OhosPageIndicator` / `OhosSwiper` |
| Display | Text / Subheader | `OhosText` (13-level type scale) / `OhosSubheader` |
| Display | Image | `OhosImage` (selection stroke / placeholder) |
| Display | Divider / Progress | `OhosDivider` / `OhosProgressIndicator` |
| Display | Badge / Alphabet indexer | `OhosBadge` / `OhosAlphabetIndexer` (equal slots / controlled highlight / drag magnifier) |
| Display | Scrollbar / Toast | `OhosScrollbar` / `showOhosToast` |
| Display | Popup / Data panel | `showOhosPopup` / `OhosDataPanel` |
| Display | QR code / Blank / Text clock | `OhosQrCode` / `OhosBlank` / `OhosTextClock` |
| Action | Button | `OhosButton` (5 styles × 3 shapes + loading) |
| Action | Select / Toggle button | `OhosSelect` / `OhosToggleButton` |
| Action | Chip / Toolbar | `OhosChip` / `OhosToolbar` |
| Action | Action bar / Menu | `OhosActionBar` / `showOhosMenu` |
| Input | Text field / Search bar | `OhosTextField` / `OhosSearchBar` |
| Input | Counter / Pattern lock | `OhosCounter` / `OhosPatternLock` |
| Selection | Checkbox / Radio / Switch | `OhosCheckbox` / `OhosRadio` / `OhosSwitch` |
| Selection | Rating bar / Slider | `OhosRatingBar` / `OhosSlider` |
| Selection | Picker / Color picker | `showOhosPicker` / `OhosColorPicker` |
| Selection | Segmented button | `OhosSegmentedButton` |
| Container | List / List tile | `OhosList` / `OhosListTile` |
| Container | Card | `OhosCard` |
| Container | Dialog | `OhosAlertDialog` / `showOhosDialog` |
| Container | Popup / Bottom sheet | `showOhosPopup` / `showOhosBottomSheet` |

### Properties (Theme)

```dart
final OhosThemeData theme = OhosTheme.of(context);
theme.highlightColor;        // brand color #0A59F7
theme.backgroundColor;       // page background
theme.cardColor;             // card background
theme.multiColors;           // 11-color palette
theme.typography.bodyLarge;  // text style
```

### API (UI Design Kit enhancements)

| Capability | Widget / API |
| --- | --- |
| Point light | `OhosLightSource` + `OhosIlluminated` |
| Press shadow | `OhosPressShadow` |
| Side bar / Side menu | `OhosSideBar` + `OhosSideMenu` |
| Swipe list item | `OhosListItem` |
| Resident snackbar | `showOhosSnackBar(resident: true)` |
| Tab divider | `OhosTabBar(divider:)` |
| Dynamic blur app bar | `OhosAppBar(scrollEffect:)` |
| Expandable action bar | `OhosActionBar(isExpand: true)` |
| Layered icon / Multi-window entry | `OhosLayeredIcon` / `OhosMultiWindowEntry` |
| Immersive light material | `OhosLightMaterial` (5 levels + `OhosLightEffectTuning`) |
| Responsive layout | `OhosResponsiveBuilder` / `OhosGrid` / `OhosGridItem` |
| Transition motion | `OhosGeometry` (spring/easeOut/sharedElement) |
| Magnifier | `OhosMagnifier` + `OhosMagnifierController` (placement via `OhosMagnifierPosition.resolve`) |

## Upgrading from 0.5.x

Review the [12 breaking changes](doc/MIGRATION-0.6.md). Three defaults change without a compiler error. Chip groups select the first chip, checkboxes are round, and selects hide the check mark. See the [changelog](CHANGELOG.md).

## FAQ

- **`npm not found` during build?** Add the DevEco Studio built-in tools (node/ohpm/hvigor) to your PATH; the repo ships an `env.sh` that can be `source`d directly.
- **`flutter build hap` fails with a signing error?** Build with `--no-codesign`, then `hdc install`; the emulator runs unsigned HAPs.
- **Does it run on a standard (non-OHOS) Flutter?** Yes — it is pure Dart with no platform-channel calls. Only the font and native light effect differ; for production use on OpenHarmony, use the community fork with the ohos platform.

## Directory Structure

```
harmony_ui/
├── lib/
│   ├── harmony_ui.dart          # unified exports
│   └── src/
│       ├── theme/               # design tokens: OhosColors / OhosThemeData / OhosGeometry
│       └── widgets/             # 50+ widgets: button/list/navigation/selection/sheet/light/Kit
├── example/                     # gallery app
│   └── ohos/                    # platform project from flutter create --platforms ohos
├── test/                        # widget tests
├── doc/screenshots/             # gallery screenshots
├── env.sh                       # DevEco toolchain environment
├── README.OpenHarmony.md        # English documentation (this file)
├── README.OpenHarmony_CN.md     # Chinese documentation
└── doc/CHANGELOG.OpenHarmony.md # OpenHarmony changelog
```

## Contributing

Issues and pull requests are welcome:

- AtomGit repository issues: [oh-flutter/harmony_ui/issues](https://atomgit.com/oh-flutter/harmony_ui/issues)
- AtomGit repository pull requests: [oh-flutter/harmony_ui/pulls](https://atomgit.com/oh-flutter/harmony_ui/pulls)
- GitHub repository: [shaohushuo/harmony_ui](https://github.com/shaohushuo/harmony_ui)

To join the OpenHarmony ecosystem, visit the OpenHarmony Cross-Platform Community: <https://openharmonycrossplatform.csdn.net>

## License

[MIT](./LICENSE)
