import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/pages/action_page.dart';
import 'package:ohos_ui_example/pages/app_bar_title_page.dart';
import 'package:ohos_ui_example/pages/classic_pages.dart';
import 'package:ohos_ui_example/pages/container_page.dart';
import 'package:ohos_ui_example/pages/display_page.dart';
import 'package:ohos_ui_example/pages/icons_page.dart';
import 'package:ohos_ui_example/pages/input_page.dart';
import 'package:ohos_ui_example/pages/kit_page.dart';
import 'package:ohos_ui_example/pages/layout_page.dart';
import 'package:ohos_ui_example/pages/motion_page.dart';
import 'package:ohos_ui_example/pages/navigation_page.dart';
import 'package:ohos_ui_example/pages/selection_page.dart';

import 'layout_matrix.dart';

Widget _host(Widget page, double textScale) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: OhosTheme(data: OhosThemeData.light(), child: page),
  );
}

/// 逐屏下滑，由测试框架报告所有异常。
///
/// 用 `pump` 而不是 `pumpAndSettle`：示例里的加载动画 / 光感动效可能一直在跑，
/// `pumpAndSettle` 会直接超时。
Future<void> _scan(WidgetTester tester, Widget page, double textScale) async {
  await tester.pumpWidget(_host(page, textScale));
  await tester.pump(const Duration(milliseconds: 300));

  for (int i = 0; i < 24; i++) {
    final Finder scroll = find.byType(Scrollable).first;
    final double step = tester.getSize(scroll).height * 0.8;
    await tester.drag(scroll, Offset(0, -step));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  final Map<String, Widget> pages = <String, Widget>{
    'action': const ActionPage(),
    'app-bar-title': const AppBarTitlePage(),
    'classic-widgets': const ClassicWidgetsPage(),
    'classic-form': const ClassicFormPage(),
    'classic-feedback': const ClassicFeedbackPage(),
    'classic-about': const ClassicAboutPage(),
    'container': const ContainerPage(),
    'display': const DisplayPage(),
    'icons': const IconsPage(),
    'input': const InputPage(),
    'kit': const KitPage(),
    'layout': const LayoutPage(),
    'gallery': const GalleryMenu(embedded: true),
    'motion': const MotionPage(),
    'navigation': const NavigationPage(),
    'selection': const SelectionPage(),
  };

  for (final Size size in windowSizes) {
    for (final double textScale in textScales) {
      for (final MapEntry<String, Widget> entry in pages.entries) {
        testWidgets(
          '${entry.key} 页 @ ${size.width.toInt()}vp ×${textScale}x 字号不溢出',
          (WidgetTester tester) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = size;
            addTearDown(tester.view.reset);

            await _scan(tester, entry.value, textScale);
          },
        );
      }
    }
  }
}
