import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'package:ohos_ui_example/pages/action_page.dart';
import 'package:ohos_ui_example/pages/app_bar_title_page.dart';
import 'package:ohos_ui_example/pages/container_page.dart';
import 'package:ohos_ui_example/pages/display_page.dart';
import 'package:ohos_ui_example/pages/icons_page.dart';
import 'package:ohos_ui_example/pages/input_page.dart';
import 'package:ohos_ui_example/pages/kit_page.dart';
import 'package:ohos_ui_example/pages/layout_page.dart';
import 'package:ohos_ui_example/pages/navigation_page.dart';
import 'package:ohos_ui_example/pages/selection_page.dart';

/// PC / 2in1 窗口尺寸下的示例页回归。
///
/// 与 `gallery_overflow_test.dart` 的手机矩阵分开：这里必须同时改
/// `tester.view.physicalSize` 与 `setSurfaceSize`，前者才真正改到
/// `MediaQuery.sizeOf`（分栏、断点、半模态默认形态都读它），只改后者会让
/// 页面仍按 800×600 的默认窗口布局。
const List<Size> _sizes = <Size>[
  Size(1024, 768),
  Size(1280, 800),
  Size(1920, 1080),
];

Widget _host(Widget page) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: OhosTheme(data: OhosThemeData.light(), child: page),
  );
}

Future<void> _scan(
  WidgetTester tester,
  Widget page,
  List<String> errors,
) async {
  final void Function(FlutterErrorDetails)? previous = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final String text = details.toString();
    if (text.contains('overflowed')) {
      errors.add(
        text
            .split('\n')
            .where(
              (String line) =>
                  line.contains('overflowed') ||
                  line.contains('error-causing widget') ||
                  line.trimLeft().startsWith('Row:') ||
                  line.trimLeft().startsWith('Column:') ||
                  line.trimLeft().startsWith('Stack:'),
            )
            .join('\n'),
      );
    } else if (details.exception is AssertionError) {
      errors.add('断言失败：${details.exception}');
    }
    previous?.call(details);
  };

  Future<void> settle() async {
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
  }

  await tester.pumpWidget(_host(page));
  await settle();
  for (int i = 0; i < 24; i++) {
    final Finder scroll = find.byType(Scrollable).first;
    await tester.drag(scroll, const Offset(0, -420));
    await settle();
  }
  FlutterError.onError = previous;
}

void main() {
  final Map<String, Widget> pages = <String, Widget>{
    'action': const ActionPage(),
    'app-bar-title': const AppBarTitlePage(),
    'container': const ContainerPage(),
    'display': const DisplayPage(),
    'icons': const IconsPage(),
    'input': const InputPage(),
    'kit': const KitPage(),
    'layout': const LayoutPage(),
    'navigation': const NavigationPage(),
    'selection': const SelectionPage(),
  };

  for (final Size size in _sizes) {
    for (final MapEntry<String, Widget> entry in pages.entries) {
      testWidgets(
        'PC ${size.width.toInt()}x${size.height.toInt()} ${entry.key}',
        (WidgetTester tester) async {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = size;
          await tester.binding.setSurfaceSize(size);
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
            return tester.binding.setSurfaceSize(null);
          });
          final List<String> errors = <String>[];
          await _scan(tester, entry.value, errors);
          if (errors.isNotEmpty) fail(errors.join('\n- - - - -\n'));
        },
      );
    }
  }
}
