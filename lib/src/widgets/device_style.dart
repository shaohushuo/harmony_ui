import 'package:flutter/widgets.dart';

import 'ohos_device_scope.dart';

bool isOhosPc(BuildContext context) =>
    OhosDeviceScope.deviceOf(context) == OhosDeviceType.pc;

/// Shared kit Controls/*/PC. Keep explicit shapes and sizes at the call site.
double controlRadius(BuildContext context, double fallback) =>
    isOhosPc(context) ? 8 : fallback;
