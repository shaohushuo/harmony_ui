import 'dart:ffi';
import 'dart:io';

/// Same device signal as Flutter OHOS_WindowingSupported. The NDK returns
/// a const char* owned by the system (deviceinfo.h, BasicServicesKit, API 10).
/// No plugin registration, asynchronous first-frame change or model lookup.
String? readDeviceType() {
  if (Platform.operatingSystem != 'ohos') return null;
  try {
    final lib = DynamicLibrary.open('libdeviceinfo_ndk.z.so');
    final getType = lib
        .lookupFunction<Pointer<Uint8> Function(), Pointer<Uint8> Function()>(
          'OH_GetDeviceType',
        );
    final name = getType();
    if (name == nullptr) return null;
    // The supported ASCII identifiers have at most five bytes. Stop at NUL,
    // reject longer identifiers, never free the borrowed string.
    final bytes = <int>[];
    for (var i = 0; i <= 5; i++) {
      final byte = name[i];
      if (byte == 0) return String.fromCharCodes(bytes);
      bytes.add(byte);
    }
  } on ArgumentError {
    // An older embedding may not expose this library or symbol.
    return null;
  } on UnsupportedError {
    return null;
  }
  return null;
}

bool get isOhosHost => Platform.operatingSystem == 'ohos';
