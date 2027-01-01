import 'package:harmony_ui/harmony_ui.dart';
import 'package:qr/qr.dart';

import 'src/material_compat.dart';

/// 非就绪态不绘制业务数据，避免过期或刷新时仍能读取旧码。
enum ExampleQrCodeState { ready, loading, expired, unavailable }

/// Gallery-only QR example. The app owns the payload and refresh lifecycle.
class ExampleQrCode extends StatelessWidget {
  const ExampleQrCode({
    super.key,
    required this.data,
    this.size = 180,
    this.color,
    this.backgroundColor,
    this.state = ExampleQrCodeState.ready,
    this.onRefresh,
    this.statusLabel,
  });

  /// The payload string.
  final String data;

  /// Side length of the rendered QR code including quiet zone.
  final double size;

  /// Module color; defaults to the theme primary text color.
  final Color? color;

  /// Quiet-zone color; defaults to the theme card color.
  final Color? backgroundColor;

  final ExampleQrCodeState state;

  /// 只在过期时响应。由调用方切到 loading 并在刷新后更新 data。
  final VoidCallback? onRefresh;

  /// 非就绪态的无障碍提示。
  final String? statusLabel;

  Widget _status(OhosThemeData theme) {
    final loading = state == ExampleQrCodeState.loading;
    final expired = state == ExampleQrCodeState.expired;
    final refresh = expired && onRefresh != null;
    final label =
        statusLabel ??
        (loading
            ? '二维码加载中'
            : refresh
            ? '二维码已过期，点击刷新'
            : expired
            ? '二维码已过期'
            : '二维码不可用');
    final radius = BorderRadius.circular(16);
    final panel = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.cardColor,
        borderRadius: radius,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 图 05 的浅色占位纹理。只使用图标，不编码 data 或虚构的载荷。
          Icon(
            Icons.qr_code_2,
            size: size * .90,
            color: theme.policy.tint(theme.textPrimaryColor, .10),
          ),
          if (loading)
            OhosLoadingIndicator(size: size * .19)
          else
            Icon(
              refresh
                  ? Icons.refresh
                  : expired
                  ? Icons.access_time
                  : Icons.block,
              size: size * .24,
              color: theme.textPrimaryColor,
            ),
        ],
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: FittedBox(
        child: refresh
            ? OhosPressFeedback(
                semanticLabel: label,
                onTap: onRefresh,
                borderRadius: radius,
                child: panel,
              )
            : Semantics(liveRegion: true, label: label, child: panel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    if (OhosCockpitScope.maybeOf(context)?.restricted ?? false) {
      return Semantics(
        enabled: false,
        label: '当前操作受限',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Icon(
            Icons.lock_outline_rounded,
            size: 24,
            color: theme.textPrimaryColor,
          ),
        ),
      );
    }
    if (state != ExampleQrCodeState.ready) return _status(theme);
    final QrCode code = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.L,
    );
    final QrImage image = QrImage(code);
    final int sizeInModules = image.moduleCount;
    final double moduleSize = size / (sizeInModules + 8);
    final Color moduleColor = color ?? theme.textPrimaryColor;
    return SizedBox.square(
      dimension: size,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(moduleSize * 4),
          decoration: BoxDecoration(
            color: backgroundColor ?? theme.cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: CustomPaint(
            size: Size.square(size - moduleSize * 8),
            painter: _QrPainter(image: image, moduleColor: moduleColor),
          ),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter({required this.image, required this.moduleColor});

  final QrImage image;
  final Color moduleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..isAntiAlias = false
      ..color = moduleColor;
    final int count = image.moduleCount;
    final double w = size.width / count;
    for (int y = 0; y < count; y++) {
      for (int x = 0; x < count; x++) {
        if (image.isDark(y, x)) {
          canvas.drawRect(Rect.fromLTWH(x * w, y * w, w, w), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.moduleColor != moduleColor;
}
