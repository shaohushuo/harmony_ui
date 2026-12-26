import 'package:flutter/widgets.dart';

import 'ohos_device_scope.dart';

/// Reserve real layout space inside the gesture detector. Constraints from
/// the parent always win, including compact legacy rows.
Widget choiceTarget(BuildContext context, Widget child, {double? phoneSize}) {
  final extent =
      phoneSize != null &&
          OhosDeviceScope.deviceOf(context) == OhosDeviceType.phone
      ? phoneSize
      : OhosDeviceScope.minimumTargetSizeOf(context);
  if (extent == null) return child;
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: extent, minHeight: extent),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}
