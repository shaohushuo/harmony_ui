import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

// Run the same unwrapped widget tree with each compile-time host fixture.
// No platform-specific controls, builders or conditionals in the application.
void main() {
  const input = String.fromEnvironment('HARMONY_UI_DEVICE');
  testWidgets(
    'unwrapped controls use the host ($input), explicit overrides remain local',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const control = OhosCheckbox(value: true);
      final key = GlobalKey();
      for (final width in [360.0, 1200.0, 480.0]) {
        tester.view.physicalSize = Size(width, 640);
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(key: key, child: control),
                  const OhosDeviceScope(
                    device: OhosDeviceType.phone,
                    child: control,
                  ),
                  const OhosDeviceScope(
                    device: OhosDeviceType.pc,
                    child: control,
                  ),
                ],
              ),
            ),
          ),
        );
        final c = key.currentContext!;
        final expected = switch (input) {
          'phone' => OhosDeviceType.phone,
          '2in1' => OhosDeviceType.pc,
          _ => null,
        };
        expect(OhosDeviceScope.deviceOf(c), expected);
        expect(OhosDeviceScope.isVisionOf(c), input == 'tv');
        expect(OhosDeviceScope.isCockpitOf(c), input == 'car');
        final controls = find.byType(OhosCheckbox);
        expect(tester.getSize(controls.first).width, switch (input) {
          'phone' => 48,
          '2in1' => 40,
          'tv' || 'car' => 56,
          _ => 24,
        });
        expect(tester.getSize(controls.at(1)).width, input == "car" ? 56 : 48);
        expect(tester.getSize(controls.last).width, input == "car" ? 56 : 40);
        showOhosMenu<int>(
          context: c,
          anchor: key,
          items: const [
            OhosMenuItem(
              label: 'A long label that needs more space than a phone menu',
              value: 0,
            ),
          ],
        );
        await tester.pumpAndSettle();
        if (input == 'car') {
          expect(OhosCockpitScope.read(c)!.restricted, isTrue);
          expect(find.byType(PopupMenuItem<int>), findsNothing);
          continue;
        }
        final size = tester.getSize(find.byType(PopupMenuItem<int>));
        expect(size.width, input == '2in1' ? greaterThan(224) : equals(224));
        Navigator.pop(c);
        await tester.pumpAndSettle();
      }
    },
  );
}
