import '../material_compat.dart';

import '../theme/ohos_theme.dart';
import 'ohos_device_scope.dart';
import 'ohos_interaction_region.dart';
import 'vision_navigation.dart';

/// Flutter resolves the selected range and the drag handles from different
/// inherited styles. Keep both in the same palette, including on e-ink.
Widget deviceSelection(
  BuildContext context,
  OhosThemeData theme,
  Widget child,
) {
  if (!OhosDeviceScope.isAdaptiveOf(context)) return child;
  final selection = TextSelectionTheme.of(context);
  final highlight = theme.highlightColor;
  return TextSelectionTheme(
    data: selection.copyWith(
      selectionHandleColor: selection.selectionHandleColor ?? highlight,
    ),
    child: DefaultSelectionStyle(
      cursorColor: selection.cursorColor ?? highlight,
      selectionColor:
          selection.selectionColor ?? theme.policy.tint(highlight, .3),
      child: child,
    ),
  );
}

// D-pad traversal should not start the IME. The inner field is still
// reachable by pointer, explicit requestFocus, autofocus or remote OK.
Widget visionField(
  BuildContext context,
  FocusNode editor,
  bool enabled,
  Widget field,
) {
  if (!enabled || !OhosDeviceScope.isVisionOf(context)) return field;
  return OhosInteractionRegion(
    onActivate: editor.requestFocus,
    borderRadius: BorderRadius.circular(8),
    child: Builder(
      builder: (c) {
        final target = Focus.of(c);
        return VisionEditing(
          active: editor.hasFocus,
          child: Focus(
            canRequestFocus: false,
            onKeyEvent: (_, e) {
              if (editor.hasFocus && visionBack(e.logicalKey)) {
                target.requestFocus();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: ExcludeFocusTraversal(child: field),
          ),
        );
      },
    ),
  );
}
