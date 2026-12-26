import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class SettingsScene extends StatefulWidget {
  const SettingsScene({super.key});

  @override
  State<SettingsScene> createState() => _SettingsSceneState();
}

class _SettingsSceneState extends State<SettingsScene> {
  final _scroll = ScrollController();
  bool _schedule = false;
  bool _suggestions = true;
  bool _reduceGlare = false;
  bool _lockConfigured = false;
  int _appearance = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SceneFrame(
      title: '阅读显示',
      scrollController: _scroll,
      actions: [
        SceneAction(
          label: '阅读显示说明',
          icon: Icons.info_outline,
          onPressed: () =>
              showOhosToast(context, '预览仅应用于当前场景', lightMaterial: true),
        ),
      ],
      maxWidth: 560,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: SizedBox(
          width: double.infinity,
          child: OhosButton(
            minSize: const Size(0, 44),
            pressShadow: OhosPressShadowType.blendWhite,
            onPressed: () => showOhosToast(
              context,
              '显示偏好已保存',
              icon: Icons.check_circle_outline,
              lightMaterial: true,
            ),
            child: const Center(child: Text('保存偏好')),
          ),
        ),
      ),
      body: OhosScrollbar(
        controller: _scroll,

        expandOnInteraction: true,
        child: SceneList(
          controller: _scroll,
          children: [
            const OhosSubheader(title: '外观'),
            SceneSurface(
              padding: const EdgeInsets.all(14),
              child: OhosRadioGroup(
                child: Row(
                  children: [
                    for (int i = 0; i < 2; i++)
                      Expanded(
                        child: _AppearanceOption(
                          dark: i == 1,
                          selected: _appearance == i,
                          onSelected: () => setState(() => _appearance = i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const OhosSubheader(title: '自动调整'),
            OhosList(
              children: [
                OhosListTile(
                  title: const Text('定时调整'),
                  subtitle: const Text('按本地时间切换阅读外观'),
                  trailing: OhosSwitch(
                    value: _schedule,
                    onChanged: (value) => setState(() => _schedule = value),
                  ),
                ),
                if (_schedule)
                  const OhosListTile(
                    title: Text('时段'),
                    trailing: Text('20:00–07:00'),
                  ),
                OhosListTile(
                  title: const Text('柔和色彩'),
                  selected: _reduceGlare,
                  pressRadius: 12,
                  onTap: () => setState(() => _reduceGlare = !_reduceGlare),
                  trailing: OhosCheckbox(
                    value: _reduceGlare,
                    onChanged: (value) => setState(() => _reduceGlare = value),
                  ),
                ),
                OhosListTile(
                  title: const Text('显示阅读建议'),
                  subtitle: _schedule ? const Text('随定时模式开启') : null,
                  trailing: OhosSwitch(
                    value: _schedule || _suggestions,
                    onChanged: _schedule
                        ? null
                        : (value) => setState(() => _suggestions = value),
                  ),
                ),
              ],
            ),
            const OhosSubheader(title: '隐私与缓存'),
            OhosList(
              children: [
                OhosListTile(
                  title: const Text('图案锁演示'),
                  subtitle: Text(_lockConfigured ? '已完成示范图案' : '绘制图案查看点亮反馈'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showPattern,
                ),
                OhosListTile(
                  title: const Text('清理预览缓存'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _clearCache(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPattern() {
    showOhosBottomSheet(
      context: context,
      title: '绘制示范图案',
      lightMaterial: false,
      height: 350,
      content: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const OhosText('连接两个或更多圆点'),
            const SizedBox(height: 10),
            SceneSurface(
              padding: const EdgeInsets.all(4),
              child: OhosPatternLock(
                size: 212,
                onCompleted: (_) {
                  setState(() => _lockConfigured = true);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _clearCache() {
    showOhosDialog(
      context: context,
      title: '清理预览缓存？',
      contentWidget: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: Icon(Icons.auto_delete_outlined, size: 44)),
          SizedBox(height: 12),
          OhosText('可以重新加载预览。已保存的阅读记录会保留。', textAlign: TextAlign.center),
        ],
      ),
      actions: [
        OhosDialogAction(
          label: '取消',
          onPressed: () => Navigator.of(context).pop(),
        ),
        OhosDialogAction(
          label: '清理',
          onPressed: () {
            Navigator.of(context).pop();
            showOhosToast(context, '预览缓存已清理');
          },
        ),
      ],
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.dark,
    required this.selected,
    required this.onSelected,
  });

  final bool dark;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final surface = dark ? const Color(0xFF182424) : const Color(0xFFEDF4EC);
    final text = dark ? const Color(0xFFE7F1E6) : const Color(0xFF27392C);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          OhosPressFeedback(
            semanticLabel: dark ? '深色预览' : '浅色预览',
            onTap: onSelected,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 102,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.policy.quantize(surface),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? theme.highlightColor : theme.dividerColor,
                ),
              ),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  '潮汐手记\n岛屿上的阅读时间',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.bodySmall?.copyWith(
                    color: theme.policy.quantize(text),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OhosRadio(value: selected, onChanged: (_) => onSelected()),
          const SizedBox(height: 4),
          OhosText(dark ? '深色' : '浅色', level: OhosTextLevel.bodySmall),
        ],
      ),
    );
  }
}
