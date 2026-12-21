import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class JournalScene extends StatefulWidget {
  const JournalScene({super.key});

  @override
  State<JournalScene> createState() => _JournalSceneState();
}

class _JournalSceneState extends State<JournalScene> {
  static const _note =
      '我们沿着旧码头的石阶往上走。潮水刚退，湿润的礁石反射出浅浅的天光。'
      '走到最后一段时，灯塔从松枝后露了出来。';
  final _noteController = TextEditingController(text: _note);
  bool _editing = false;
  Color _accent = const Color(0xFF24666B);

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return SceneFrame(
      title: '潮汐手记',
      maxWidth: 600,
      actions: [
        SceneAction(
          label: '选择标题颜色',
          icon: Icons.palette_outlined,
          onPressed: _palette,
        ),
        SceneAction(
          label: _editing ? '完成编辑' : '编辑文字',
          icon: _editing ? Icons.check : Icons.edit_outlined,
          onPressed: () => setState(() => _editing = !_editing),
        ),
      ],
      body: SceneList(
        children: [
          SceneSurface(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OhosText(
                  '走到灯塔之前',
                  level: OhosTextLevel.headlineLarge,
                  color:
                      theme.brightness == Brightness.dark || theme.usesOutlines
                      ? theme.textPrimaryColor
                      : _accent,
                ),
                const SizedBox(height: 8),
                const OhosText('海岸手记 · 冬日路线', level: OhosTextLevel.bodySmall),
                const SizedBox(height: 18),
                const AspectRatio(
                  aspectRatio: 1.65,
                  child: ScenePhoto(4, label: '通往灯塔的旧石阶'),
                ),
                const SizedBox(height: 16),
                if (_editing)
                  OhosTextField(
                    controller: _noteController,
                    maxLines: 5,
                    variant: OhosTextFieldVariant.filled,
                    hintText: '记录沿途见闻',
                    // OhosTextField opens the library selection toolbar on long press.
                  )
                else
                  OhosText(
                    _noteController.text,
                    level: OhosTextLevel.bodyLarge,
                  ),
                const SizedBox(height: 16),
                const OhosDivider(),
                const SizedBox(height: 12),
                const OhosText('本地时间', level: OhosTextLevel.labelMedium),
                const SizedBox(height: 4),
                const OhosTextClock(
                  format: 'yyyy/M/d EEEE HH:mm:ss',
                  locale: Locale('zh'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _palette() {
    showOhosBottomSheet(
      context: context,
      title: '标题颜色',
      height: 500,
      content: Padding(
        padding: const EdgeInsets.all(16),
        child: StatefulBuilder(
          builder: (context, updatePicker) => OhosColorPicker(
            colors: [
              for (int row = 0; row < 6; row++)
                for (int col = 0; col < 10; col++)
                  HSVColor.fromAHSV(
                    1,
                    col * 36,
                    0.18 + row * 0.15,
                    1 - row * 0.13,
                  ).toColor(),
            ],
            gridColumns: 10,
            showEditor: true,
            tabs: OhosColorPickerTab.values,
            selectedColor: _accent,
            onChanged: (color) {
              setState(() => _accent = color);
              updatePicker(() {});
            },
          ),
        ),
      ),
    );
  }
}
