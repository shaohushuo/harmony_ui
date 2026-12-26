import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../pages/classic_pages.dart';
import '../scenes/scene_frame.dart';
import '../theme_switch.dart';

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return SceneFrame(
      title: '主题中心',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('全局外观', style: theme.typography.titleMedium),
          const SizedBox(height: 12),
          for (final (name, data, select)
              in <(String, OhosThemeData, VoidCallback)>[
                (
                  '浅色',
                  OhosThemeData.light(),
                  () => galleryTheme.useMode(OhosThemeMode.light),
                ),
                (
                  '深色',
                  OhosThemeData.dark(),
                  () => galleryTheme.useMode(OhosThemeMode.dark),
                ),
                (
                  '墨水屏',
                  OhosThemeData.ink(),
                  () => galleryTheme.useMode(OhosThemeMode.ink),
                ),
                (
                  '深色墨屏',
                  OhosThemeData.ink(brightness: Brightness.dark),
                  showDarkInk,
                ),
              ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OhosCard(
                onTap: select,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final color in [
                      data.backgroundColor,
                      data.cardColor,
                      data.textPrimaryColor,
                      data.highlightColor,
                    ])
                      Container(
                        margin: const EdgeInsetsDirectional.only(start: 6),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.policy.quantize(color),
                          border: Border.all(color: theme.dividerColor),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          OhosButton(
            onPressed: () => galleryTheme.useMode(OhosThemeMode.system),
            child: const Text('跟随系统'),
          ),
          const SizedBox(height: 16),
          OhosListTile(
            title: const Text('颜色令牌与图标码点'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              OhosPageRoute<void>(
                context: context,
                settings: const RouteSettings(name: '关于与色板'),
                builder: (_) => const ClassicAboutPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
