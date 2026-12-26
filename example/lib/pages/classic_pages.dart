import 'package:flutter/widgets.dart';
import 'package:harmony_icons/harmony_icons.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'demo_scaffold.dart';
import 'navigation_page.dart' show GalleryTabBarDemo;

/// 原四页画廊的组合示例，沿用当前画廊的主题与页面容器。
class ClassicWidgetsPage extends StatefulWidget {
  const ClassicWidgetsPage({super.key});

  @override
  State<ClassicWidgetsPage> createState() => _ClassicWidgetsPageState();
}

class _ClassicWidgetsPageState extends State<ClassicWidgetsPage> {
  String category = '全部';
  bool bluetooth = true;
  bool favorite = false;

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: '经典组件',
      children: [
        DemoSection(
          title: '按钮',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final entry in const {
                OhosButtonStyle.filled: '填充',
                OhosButtonStyle.tonal: '浅色',
                OhosButtonStyle.outlined: '描边',
                OhosButtonStyle.text: '文字',
                OhosButtonStyle.plain: '普通',
              }.entries)
                OhosButton(
                  style: entry.key,
                  onPressed: () => showOhosToast(context, entry.value),
                  child: Text(entry.value),
                ),
              const OhosButton(onPressed: null, child: Text('禁用')),
              const OhosButton(
                onPressed: null,
                loading: true,
                child: Text('加载中'),
              ),
              OhosButton(
                shape: OhosButtonShape.rounded,
                onPressed: () => showOhosToast(context, '圆角'),
                child: const Text('圆角'),
              ),
              OhosButton(
                icon: const Icon(OhosIcons.plus),
                onPressed: () => showOhosToast(context, '添加'),
                child: const Text('带图标'),
              ),
              for (final icon in [
                OhosIcons.phone_fill,
                OhosIcons.ellipsis_circle,
              ])
                OhosButton(
                  shape: OhosButtonShape.circle,
                  icon: Icon(icon),
                  onPressed: () => showOhosToast(context, '圆形按钮'),
                  child: null,
                ),
            ],
          ),
        ),
        DemoSection(
          title: '图标按钮',
          child: Wrap(
            spacing: 8,
            children: [
              OhosIconButton(
                icon: Icon(favorite ? OhosIcons.heart_fill : OhosIcons.heart),
                tooltip: '收藏',
                onPressed: () => setState(() => favorite = !favorite),
              ),
              OhosIconButton(
                icon: const Icon(OhosIcons.magnifyingglass),
                tooltip: '搜索',
                onPressed: () => showOhosToast(context, '搜索'),
              ),
              const OhosIconButton(icon: Icon(OhosIcons.trash)),
              OhosIconButton(
                icon: const Icon(OhosIcons.ellipsis_message),
                tooltip: '消息',
                onPressed: () => showOhosToast(context, '消息'),
              ),
            ],
          ),
        ),
        const DemoSection(
          title: '选项卡',
          child: GalleryTabBarDemo(type: OhosTabBarType.underline),
        ),
        DemoSection(
          title: '列表',
          child: OhosCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const OhosListTile(
                  leading: Icon(OhosIcons.wifi),
                  title: Text('无线网络'),
                  subtitle: Text('已连接到 HarmonyOS 5G'),
                ),
                OhosListTile(
                  leading: const Icon(OhosIcons.bluetooth),
                  title: const Text('蓝牙'),
                  trailing: OhosSwitch(
                    value: bluetooth,
                    onChanged: (v) => setState(() => bluetooth = v),
                  ),
                ),
                const OhosListTile(
                  leading: Icon(OhosIcons.moon_fill),
                  title: Text('深色模式'),
                  subtitle: Text('跟随系统'),
                  selected: true,
                ),
                const OhosListTile(
                  leading: Icon(OhosIcons.bell_fill),
                  title: Text('通知'),
                  trailing: OhosBadge(count: 12),
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: '卡片',
          child: Row(
            children: [
              for (final (icon, title, subtitle) in const [
                (OhosIcons.wifi_6, '流畅互联', '低延时 高吞吐'),
                (OhosIcons.music_fill, '沉浸影音', '空间音频'),
              ])
                Expanded(
                  child: OhosCard(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Icon(icon, size: 32),
                        Text(title),
                        Text(subtitle),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          title: '标签',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in ['全部', '办公', '娱乐', '教育', '出行', '健康'])
                OhosChip(
                  label: Text(label),
                  selected: category == label,
                  onPressed: () => setState(() => category = label),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ClassicFormPage extends StatefulWidget {
  const ClassicFormPage({super.key});
  @override
  State<ClassicFormPage> createState() => _ClassicFormPageState();
}

class _ClassicFormPageState extends State<ClassicFormPage> {
  String query = '', submitted = '', email = '';
  bool wifi = true, bluetooth = false, agreed = false;
  int choice = 0;

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: '经典表单',
      children: [
        DemoSection(
          title: '搜索',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OhosSearchBar(
                hintText: '搜索应用、设置、文件',
                onChanged: (v) => setState(() => query = v),
                onSubmitted: (v) => setState(() => submitted = v),
              ),
              if (query.isNotEmpty) Text('实时查询　$query'),
              if (submitted.isNotEmpty) Text('已搜索　$submitted'),
            ],
          ),
        ),
        DemoSection(
          title: '输入框',
          description: '示例仅在本页演示输入与校验，请使用虚构信息。',
          child: DemoCard(
            child: Column(
              children: [
                const OhosTextField(
                  labelText: '用户名',
                  hintText: '请输入用户名',
                  prefixIcon: Icon(OhosIcons.person),
                ),
                const SizedBox(height: 16),
                const OhosTextField(
                  labelText: '密码',
                  hintText: '输入示例密码',
                  obscureText: true,
                  prefixIcon: Icon(OhosIcons.lock_fill),
                ),
                const SizedBox(height: 16),
                OhosTextField(
                  labelText: '邮箱',
                  hintText: 'name@example.com',
                  prefixIcon: const Icon(OhosIcons.message_fill),
                  onChanged: (v) => setState(() => email = v),
                  errorText: email.isNotEmpty && !email.contains('@')
                      ? '邮箱格式不正确'
                      : null,
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: '开关',
          child: OhosCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                OhosListTile(
                  leading: const Icon(OhosIcons.wifi),
                  title: const Text('Wi-Fi'),
                  trailing: OhosSwitch(
                    value: wifi,
                    onChanged: (v) => setState(() => wifi = v),
                  ),
                ),
                OhosListTile(
                  leading: const Icon(OhosIcons.bluetooth),
                  title: const Text('蓝牙'),
                  trailing: OhosSwitch(
                    value: bluetooth,
                    onChanged: (v) => setState(() => bluetooth = v),
                  ),
                ),
                const OhosListTile(
                  title: Text('禁用开关'),
                  trailing: OhosSwitch(value: true, onChanged: null),
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: '复选与单选',
          child: Column(
            children: [
              OhosListTile(
                leading: OhosCheckbox(
                  value: agreed,
                  onChanged: (v) => setState(() => agreed = v),
                ),
                title: const Text('同意用户协议与隐私政策'),
                onTap: () => setState(() => agreed = !agreed),
              ),
              for (int i = 0; i < 2; i++)
                OhosListTile(
                  leading: OhosRadio(
                    value: choice == i,
                    onChanged: (_) => setState(() => choice = i),
                  ),
                  title: Text(i == 0 ? '仅无线网络下载' : '允许移动网络下载'),
                  onTap: () => setState(() => choice = i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ClassicFeedbackPage extends StatefulWidget {
  const ClassicFeedbackPage({super.key});
  @override
  State<ClassicFeedbackPage> createState() => _ClassicFeedbackPageState();
}

class _ClassicFeedbackPageState extends State<ClassicFeedbackPage> {
  double progress = 0.6;
  Future<void> _confirm() async {
    final ok = await showOhosDialog<bool>(
      context: context,
      title: '删除文件？',
      content: '仅演示确认操作，不会删除文件。',
      actions: [
        OhosDialogAction(
          label: '取消',
          onPressed: () => Navigator.pop(context, false),
        ),
        OhosDialogAction(
          label: '删除',
          danger: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok == true && mounted) showOhosToast(context, '已确认删除');
  }

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: '经典反馈',
      children: [
        DemoSection(
          title: '进度',
          child: DemoCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const OhosProgressIndicator.circular(),
                    OhosProgressIndicator.circular(
                      value: progress,
                      size: 56,
                      strokeWidth: 6,
                    ),
                    const OhosProgressIndicator.circular(value: 1, size: 40),
                  ],
                ),
                const SizedBox(height: 16),
                Text('下载进度 ${(progress * 100).round()}%'),
                OhosProgressIndicator.linear(value: progress),
                OhosSlider(
                  value: progress * 100,
                  onChanged: (v) => setState(() => progress = v / 100),
                ),
                const OhosProgressIndicator.linear(),
              ],
            ),
          ),
        ),
        const DemoSection(
          title: '角标',
          child: Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              OhosBadge(
                isDot: true,
                child: Icon(OhosIcons.message_fill, size: 28),
              ),
              OhosBadge(count: 5, child: Icon(OhosIcons.bell_fill, size: 28)),
              OhosBadge(
                count: 108,
                child: Icon(OhosIcons.heart_fill, size: 28),
              ),
              OhosBadge(value: '新', child: Icon(OhosIcons.person, size: 28)),
              OhosBadge(count: 3),
            ],
          ),
        ),
        const DemoSection(
          title: '分割线',
          child: OhosCard(
            child: Column(
              children: [
                OhosListTile(title: Text('默认分割线'), divider: true),
                OhosListTile(title: Text('自定义缩进')),
                OhosDivider(indent: 8, endIndent: 8, height: 16),
                OhosDivider(indent: 0, endIndent: 0),
              ],
            ),
          ),
        ),
        DemoSection(
          title: '对话框',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OhosButton(
                onPressed: _confirm,
                icon: const Icon(OhosIcons.trash),
                child: const Text('打开对话框'),
              ),
              OhosButton(
                onPressed: () => showOhosDialog<void>(
                  context: context,
                  title: '操作失败',
                  content: '网络连接超时，请稍后重试。',
                  actions: [
                    OhosDialogAction(
                      label: '知道了',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                style: OhosButtonStyle.outlined,
                child: const Text('单按钮弹窗'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ClassicAboutPage extends StatelessWidget {
  const ClassicAboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    const names = [
      '绿色',
      '黄绿',
      '黄色',
      '橙色',
      '深橙',
      '红色',
      '洋红',
      '紫色',
      '靛蓝',
      '蓝色',
      '青色',
    ];
    return DemoScaffold(
      title: '关于与色板',
      children: [
        const DemoSection(
          title: 'harmony_ui',
          child: Text('切换右上角的主题，比较浅色、深色与墨水屏的色板。'),
        ),
        DemoSection(
          title: '主题色板 · OhosColors',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (index, color) in theme.multiColors.indexed)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.dividerColor),
                      ),
                    ),
                    Text(
                      index < names.length ? names[index] : '色值 ${index + 1}',
                    ),
                    Text(
                      '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
                      style: theme.typography.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'HarmonyOS Symbol 图标',
          child: OhosCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (name, icon) in const [
                  ('house_fill', OhosIcons.house_fill),
                  ('message_fill', OhosIcons.message_fill),
                  ('wifi_6', OhosIcons.wifi_6),
                  ('music_fill', OhosIcons.music_fill),
                  ('heart_fill', OhosIcons.heart_fill),
                  ('star_fill', OhosIcons.star_fill),
                  ('cloud_and_arrow_down', OhosIcons.cloud_and_arrow_down),
                  ('gearshape_fill', OhosIcons.gearshape_fill),
                ])
                  OhosListTile(
                    leading: Icon(icon),
                    title: Text(name),
                    subtitle: Text(
                      'U+${icon.codePoint.toRadixString(16).toUpperCase()}',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
