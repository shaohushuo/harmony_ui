import 'dart:ui';

/// 页面和弹层共用同一组窗口及字号，避免漏测单独路由。
const List<Size> windowSizes = <Size>[
  Size(800, 360), // 手机横屏
  Size(768, 1024), // 平板竖屏
  Size(1280, 720), // 大屏
  Size(360, 800),
  Size(320, 800),
  Size(387, 820), // Mate 60 Pro 竖屏逻辑宽度
];

const List<double> textScales = <double>[
  1.0,
  1.15, // Mate 60 Pro 默认字号
  1.3, // 无障碍「大字体」
];
