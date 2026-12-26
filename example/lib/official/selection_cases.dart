import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:lunar/lunar.dart' show Lunar;

import '../scenes/scene_frame.dart';
import 'case_frame.dart';

Widget checkStates(BuildContext context) => _states(
  context,
  (_, value, change) => OhosCheckbox(value: value, onChanged: change),
);
// 图 02 初始并列五个已选样式，首次操作后切换为实际互斥选择。
Widget radioStates(BuildContext context) => SampleValue<int?>(
  null,
  (choice, select) => _states(context, (i, _, change) {
    final radio = OhosRadio(
      value: choice == null || choice == i,
      onChanged: change == null ? null : (_) => select(i),
    );
    if (choice != null || change == null) return radio;
    return GestureDetector(onTap: () => select(i), child: radio);
  }),
);
Widget switchStates(BuildContext context) => _states(
  context,
  (_, value, change) => OhosSwitch(value: value, onChanged: change),
);

Widget _states(
  BuildContext context,
  Widget Function(int, bool, ValueChanged<bool>?) build,
) {
  final theme = OhosTheme.of(context);
  return Exhibit(
    FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: SampleValue(
                true,
                (on, set) => Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: build(i, on, i == 1 ? null : set),
                    ),
                    if (i >= 2)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Container(
                            margin: EdgeInsets.all(i == 2 ? 0 : 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(36),
                              border: i == 2
                                  ? Border.fromBorderSide(
                                      ohosBorderSide(
                                        context,
                                        theme.highlightColor,
                                        width: 2,
                                      ),
                                    )
                                  : null,
                              color: i > 2
                                  ? theme.policy.tint(
                                      theme.textPrimaryColor,
                                      i == 3 ? .06 : .15,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

Widget countCase(BuildContext context) => Exhibit(
  SampleValue(
    999,
    (value, set) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OhosCounter(value: value, max: 9999, editable: true, onChanged: set),
        const SizedBox(height: 10),
        const Text('Quantity'),
      ],
    ),
  ),
);

Widget ratingCase(BuildContext context) => Exhibit(
  SampleValue(
    3.0,
    (value, set) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OhosRatingBar(value: value, starSize: 24, stepSize: .5, onChanged: set),
        const SizedBox(height: 8),
        Text(['', 'Poor', 'Fair', 'Good', 'Great', 'Excellent'][value.round()]),
      ],
    ),
  ),
);

Widget segmentsCase(BuildContext context) {
  final segments = [
    for (int i = 0; i < 4; i++) OhosSegment(value: i, label: '00${i + 1}'),
  ];
  return Exhibit(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final tab in [true, false]) ...[
          SampleValue(
            1,
            (index, set) => OhosSegmentedButton<int>(
              type: tab ? OhosSegmentType.tab : OhosSegmentType.capsule,
              segments: tab
                  ? [
                      for (int i = 0; i < 4; i++)
                        OhosSegment(value: i, label: 'Title'),
                    ]
                  : segments,
              selected: index,
              onSelected: set,
            ),
          ),
          const SizedBox(height: 8),
          Text(tab ? 'Tabs style' : 'Single choice'),
          const SizedBox(height: 24),
        ],
        SampleValue(
          <int>{0, 1},
          (indexes, set) => OhosSegmentedButton<int>(
            multiply: true,
            segments: segments,
            selectedValues: indexes,
            onSelectionChanged: set,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Multiple choice'),
      ],
    ),
  );
}

Widget dateCase(BuildContext context) =>
    SampleValue(DateTime(2026, 5, 1), (date, change) {
      final label = '${date.year}年${date.month}月${date.day}日';
      return SampleValue(false, (showLunar, toggle) {
        final subtitle = showLunar ? '农历 ${Lunar.fromDate(date)}' : '';
        return Exhibit(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: OhosTheme.of(context).typography.titleMedium),
              if (showLunar) Text(subtitle),
              OhosDatePicker(
                year: date.year,
                month: date.month,
                day: date.day,
                height: 168,
                onChanged: (y, m, d) => change(DateTime(y, m, d)),
              ),
              Row(
                children: [
                  OhosCheckbox(value: showLunar, onChanged: toggle),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => toggle(!showLunar),
                      child: const Text('显示农历'),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.maybePop(context),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () =>
                        showOhosToast(context, showLunar ? subtitle : label),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ],
          ),
        );
      });
    });

Widget colorCase(BuildContext context) => SampleValue(
  const Color(0xff20acf3),
  (color, set) => Exhibit(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OhosSubheader(
          title: '色彩',
          trailing: '关闭',
          onTrailingTap: () => Navigator.maybePop(context),
        ),
        OhosColorPicker(
          tabs: OhosColorPickerTab.values,
          gridColumns: 12,
          showEditor: true,
          colors: [
            for (var y = 0; y < 10; y++)
              for (var x = 0; x < 12; x++)
                HSVColor.fromAHSV(
                  1,
                  (190 + x * 30) % 360,
                  (.12 + y * .13).clamp(0.0, 1.0),
                  1 - .11 * (y - 4).clamp(0, 5),
                ).toColor(),
          ],
          selectedColor: color,
          onChanged: set,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final sample in [
              0xff20acf3,
              0xfffdb822,
              0xff47cd71,
              0xffff6c75,
            ])
              Expanded(
                child: GestureDetector(
                  onTap: () => set(Color(sample)),
                  child: Container(
                    height: 28,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Color(sample),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  ),
);

Widget buttonCase(BuildContext context) => SampleValue(
  0,
  (mode, select) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SceneSurface(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  for (var i = 0; i < 2; i++)
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 110,
                            width: 96,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: i == 0
                                  ? const Color(0xffeeeeee)
                                  : const Color(0xff252525),
                            ),
                            child: Icon(
                              i == 0
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              color: i == 0 ? Colors.black : Colors.white,
                            ),
                          ),
                          Text(i == 0 ? 'Light' : 'Dark'),
                          OhosRadio(
                            value: mode == i,
                            onChanged: (_) => select(i),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SceneSurface(
              child: Column(
                children: [
                  for (final timed in [true, false])
                    SampleValue(
                      !timed,
                      (on, set) => OhosListTile(
                        title: Text(timed ? 'Timed on' : 'Open all day'),
                        divider: timed,
                        subtitle: timed
                            ? const Text(
                                'Switch appearance automatically after sunset.',
                              )
                            : null,
                        trailing: OhosSwitch(value: on, onChanged: set),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: OhosButton(
            pressShadow: OhosPressShadowType.blendWhite,
            onPressed: () => showOhosToast(
              context,
              mode == 0 ? 'Light · Saved' : 'Dark · Saved',
            ),
            child: const Text('SAVE'),
          ),
        ),
      ),
    ],
  ),
);

Widget toggleCase(BuildContext context) => SampleValue(
  0,
  (index, set) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const OhosSubheader(title: 'Title'),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < 3; i++)
            OhosToggleButton(
              value: index == i,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              onChanged: (_) => set(i),
              child: Text(i == 0 ? 'Toggle Button' : 'Toggle'),
            ),
        ],
      ),
      const SizedBox(height: 14),
      for (final name in [
        'Sarah Wilson',
        'David Davis',
        'Emily Miller',
        'Alex Johnson',
      ].skip(index))
        SampleValue(
          name.startsWith('S') || name.startsWith('E'),
          (on, check) => OhosListTile(
            leading: CircleAvatar(child: Text(name[0])),
            title: Text(name),
            divider: true,
            trailing: OhosCheckbox(value: on, onChanged: check),
            onTap: () => check(!on),
          ),
          key: ValueKey(name),
        ),
    ],
  ),
);
