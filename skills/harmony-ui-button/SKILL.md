---
name: harmony-ui-button
description: 在 Flutter 页面使用 harmony_ui 的 OhosButton，处理加载、禁用、圆形按钮、窄屏与墨水屏显示约束。
---

# 生成一个可用的鸿蒙按钮

以 `harmony_ui` 0.6.3 为基线。只从公开入口导入。若能访问对应版本源码，可在包根目录运行 `python3 tool/ai_lookup.py OhosButton --json` 查看构造参数和语义限制。消费者不能假设工具文件已随包分发。

```dart
import 'package:flutter/widgets.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget submitButton(bool busy, VoidCallback? submit) => OhosButton(
  onPressed: submit,
  loading: busy,
  child: const Text('提交', maxLines: 1, overflow: TextOverflow.ellipsis),
);
```

沿用宿主的 OhosTheme。提交中保持 loading，禁用时传入空回调值 null。圆形按钮只能给 icon 或 child 中的一项。最大宽度受父容器可用宽度限制。

验证普通、加载和禁用三种状态的点击次数。再在窄屏、放大字体和墨水屏主题下检查文字和轮廓。组件内按 OhosVisualPolicy 选表现，避免用阴影作为唯一边界。
