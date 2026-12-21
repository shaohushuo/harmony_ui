import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget host(Widget child, {OhosThemeData? theme}) => OhosTheme(
  data: theme ?? OhosThemeData.light(),
  child: MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);
void main() {
  testWidgets('勾选聚焦不改尺寸，取消按压和半选激活', (t) async {
    final calls = <bool>[];
    await t.pumpWidget(
      host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OhosCheckbox(
              value: false,
              shape: OhosCheckboxShape.roundedSquare,
              onChanged: calls.add,
            ),
            OhosCheckboxGroup(selectedCount: 1, total: 2, onChanged: calls.add),
          ],
        ),
      ),
    );
    final box = find.byType(OhosCheckbox);
    final before = t.getRect(box);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(t.getRect(box), before);
    final ring = find.descendant(of: box, matching: find.byType(CustomPaint));
    expect(t.getSize(ring).width, before.width + 6);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(calls, [true, true]);
    final g = await t.startGesture(before.center);
    await t.pump();
    final feedback = find.descendant(
      of: box,
      matching: find.byType(AnimatedOpacity),
    );
    expect(t.widget<AnimatedOpacity>(feedback).opacity, 1);
    await g.cancel();
    await t.pump();
    expect(t.widget<AnimatedOpacity>(feedback).opacity, 0);
    expect(calls, hasLength(2));
  });
}
