import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

// Expected rectangles live in the fixture, independently from these host inputs.
OhosCockpitData cockpitSample(
  String kind,
  OhosTravelState state, {
  bool passenger = false,
  bool shared = false,
}) => OhosCockpitData(
  travel: state,
  seat: passenger
      ? OhosCockpitSeat.passenger
      : shared
      ? OhosCockpitSeat.shared
      : OhosCockpitSeat.driver,
  passengerIsolated: passenger,
  rightHandDrive: kind == 'right',
  hiCar: kind == 'hicar' || kind == 'edge',
  systemInsets: kind == 'edge' ? const EdgeInsets.only(bottom: 76) : null,
  usableArea: switch (kind) {
    'right' => const Rect.fromLTRB(16, 24, 856, 516),
    'left' => const Rect.fromLTRB(124, 28, 1416, 840),
    _ => null,
  },
);

const cockpitHidden = {
  'alphabetindexer',
  'qrcode',
  'image',
  'select',
  'textselection',
  'textinput',
  'search',
  'patternlock',
  'rating',
  'picker',
  'color',
};
const cockpitOverlays = {
  'dialog',
  'bindsheet',
  'menu',
  'toast',
  'component_snackbar',
  'popup',
};

Future<void> checkCockpit(
  WidgetTester tester, {
  required String id,
  required GlobalKey host,
  required Rect area,
  required bool limited,
  required String? overlay,
  required Widget sample,
}) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
  expect(tester.takeException(), isNull, reason: '$id restricted=$limited');
  expect(tester.getRect(find.byKey(host)), area, reason: id);
  final c = host.currentContext!;
  expect(OhosCockpitScope.maybeOf(c)!.restricted, limited, reason: id);
  if (limited) expect(MediaQuery.disableAnimationsOf(c), isTrue, reason: id);
  if (overlay != null) {
    expect(
      find.text(overlay),
      limited ? findsNothing : findsOneWidget,
      reason: id,
    );
    if (limited) expect(ModalRoute.of(c)!.isCurrent, isTrue, reason: id);
  } else {
    expect(find.byWidget(sample), findsOneWidget, reason: id);
    final box = tester.getRect(find.byWidget(sample));
    expect(
      area.inflate(.01).contains(box.topLeft) &&
          area.inflate(.01).contains(box.bottomRight),
      isTrue,
      reason: '$id $box vs $area',
    );
  }
  if (cockpitHidden.contains(id)) {
    expect(
      find.bySemanticsLabel('当前操作受限'),
      limited ? findsWidgets : findsNothing,
      reason: id,
    );
    if (limited) {
      expect(find.byType(EditableText), findsNothing);
      expect(find.byType(RawImage), findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
    }
  }
  if (id == 'slider') {
    expect(find.byType(Slider), limited ? findsNothing : findsOneWidget);
  }
}
