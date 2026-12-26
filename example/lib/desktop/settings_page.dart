import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import '../theme_switch.dart';
import 'experience.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final prefs = Experience.of(context);
    final theme = OhosTheme.of(context);
    final caps = prefs.capability;
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(text, style: theme.typography.titleSmall),
    );
    return SceneFrame(
      title: '体验设置',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          title('外观'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in OhosThemeMode.values)
                OhosButton(
                  style: galleryTheme.mode == mode
                      ? OhosButtonStyle.filled
                      : OhosButtonStyle.tonal,
                  onPressed: () => galleryTheme.useMode(mode),
                  child: Text(mode.label),
                ),
              OhosButton(
                style: OhosButtonStyle.tonal,
                onPressed: showDarkInk,
                child: const Text('深色墨屏'),
              ),
            ],
          ),
          title('设备模拟 · ${prefs.deviceOf(context)}'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in const {
                'phone': '手机',
                'fold': '折叠屏',
                'tablet': '平板',
                'pc': '电脑',
                'tv': '智慧屏',
              }.entries)
                OhosButton(
                  style: OhosButtonStyle.tonal,
                  onPressed: () =>
                      prefs.change(() => prefs.profile = entry.key),
                  child: Text(entry.value),
                ),
              OhosButton(
                onPressed: () => prefs.change(() => prefs.profile = null),
                child: const Text('跟随宿主'),
              ),
            ],
          ),
          title('字号 · ${(prefs.font * 100).round()}%'),
          OhosSlider(
            value: prefs.font,
            min: .85,
            max: 1.45,
            divisions: 12,
            onChanged: (v) => prefs.change(() => prefs.font = v),
          ),
          title('动效速度 · ${prefs.speed.toStringAsFixed(2)}×'),
          OhosSlider(
            value: prefs.speed,
            min: .25,
            max: 1.5,
            divisions: 5,
            onChanged: (v) => prefs.change(() => prefs.speed = v),
          ),
          OhosListTile(
            title: const Text('减少动态效果'),
            trailing: OhosSwitch(
              value: prefs.reduce,
              onChanged: (v) => prefs.change(() => prefs.reduce = v),
            ),
          ),
          OhosListTile(
            title: const Text('边界回弹'),
            trailing: OhosSwitch(
              value: prefs.bounce,
              onChanged: (v) => prefs.change(() => prefs.bounce = v),
            ),
          ),
          const Text('仅作用于本次体验。系统减动和墨屏优先，全屏转场保留时长下限。'),
          title('沉浸光感'),
          OhosSegmentedButton<int>(
            selected: prefs.light.index,
            segments: const [
              OhosSegment(value: 0, label: '弱'),
              OhosSegment(value: 1, label: '均衡'),
              OhosSegment(value: 2, label: '强'),
            ],
            onSelected: (i) => prefs.change(
              () => prefs.strength = OhosLightStrength.values[i],
            ),
          ),
          Text(
            caps == null
                ? '当前平台未报告原生材质能力。'
                : '原生材质支持 ${caps.supported} · 模块允许 ${caps.enabled} · 流畅优先 ${caps.lowPower}',
          ),
          const SizedBox(height: 20),
          OhosButton(
            onPressed: () => prefs.change(() {
              prefs.font = 1;
              prefs.speed = 1;
              prefs.reduce = false;
              prefs.bounce = true;
              prefs.profile = null;
              prefs.strength = null;
            }),
            child: const Text('恢复体验参数'),
          ),
        ],
      ),
    );
  }
}
