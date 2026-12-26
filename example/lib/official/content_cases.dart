import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import 'case_frame.dart';

Widget indexCase(BuildContext context) => const _Directory();
Widget scrollbarCase(BuildContext context) => const _Directory(settings: true);

class _Directory extends StatefulWidget {
  const _Directory({this.settings = false});
  final bool settings;
  @override
  State<_Directory> createState() => _DirectoryState();
}

class _DirectoryState extends State<_Directory> {
  final scroll = ScrollController();
  final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
  int selected = 0;
  int tab = 0;
  String filter = '';
  static const settings = [
    'Yorick',
    'Family sharing',
    'WLAN',
    'Bluetooth',
    'Mobile network',
    'Connections',
    'Home screen',
    'Display',
    'Sounds',
    'Notifications',
    'Biometrics',
    'Privacy',
    'Accessibility',
    'System',
    'Updates',
  ];
  static const people = [
    'Alan',
    'Bella',
    'Carl',
    'David',
    'Emily',
    'Felix',
    'Gina',
    'Harry',
    'Ivy',
    'Jack',
    'Kate',
    'Lewis',
    'Mia',
    'Noah',
    'Oliver',
    'Paul',
    'Quinn',
    'Rachel',
    'Sara',
    'Tom',
    'Uma',
    'Vivian',
    'Will',
    'Xavier',
    'Yuri',
    'Zoe',
  ];
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.settings;
    final rows = list
        ? settings
              .where((s) => s.toLowerCase().contains(filter.toLowerCase()))
              .toList()
        : tab == 0
        ? people
        : people.reversed.toList();
    final height = MediaQuery.textScalerOf(context).scale(20) + 48;
    final body = ListView.builder(
      controller: scroll,
      itemExtent: height,
      itemCount: rows.length,
      padding: EdgeInsets.only(
        right: list ? 0 : 24,
        bottom: list ? 8 : MediaQuery.sizeOf(context).height * .6,
      ),
      itemBuilder: (context, i) {
        final name = rows[i];
        return OhosListTile(
          title: Text(name, overflow: TextOverflow.ellipsis, maxLines: 1),
          divider: true,
          leading: list
              ? Icon(
                  [
                    Icons.person,
                    Icons.family_restroom,
                    Icons.wifi,
                    Icons.bluetooth,
                    Icons.settings,
                  ][math.min(i, 4)],
                  color: OhosTheme.of(context).highlightColor,
                )
              : CircleAvatar(radius: 16, child: Text(name[0])),
          trailing: list ? const Icon(Icons.chevron_right) : null,
          onTap: () => showOhosToast(context, name),
        );
      },
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            list ? 'Settings' : 'Contacts',
            style: OhosTheme.of(context).typography.titleLarge,
          ),
          const SizedBox(height: 12),
          if (list)
            OhosSearchBar(
              hintText: 'Search...',
              onChanged: (value) => setState(() => filter = value),
            )
          else
            OhosSegmentedButton<int>(
              type: OhosSegmentType.tab,
              selected: tab,
              onSelected: (i) {
                scroll.jumpTo(0);
                setState(() {
                  tab = i;
                  selected = 0;
                });
              },
              segments: const [
                OhosSegment(value: 0, label: 'All'),
                OhosSegment(value: 1, label: 'Hotline'),
              ],
            ),
          const SizedBox(height: 8),
          Expanded(
            child: SceneSurface(
              child: list
                  ? OhosScrollbar(
                      controller: scroll,
                      thumbVisibility: true,
                      expandOnInteraction: true,
                      child: body,
                    )
                  : LayoutBuilder(
                      builder: (context, box) => Stack(
                        children: [
                          NotificationListener<ScrollUpdateNotification>(
                            onNotification: (n) {
                              final index = (n.metrics.pixels / height)
                                  .round()
                                  .clamp(0, rows.length - 1);
                              if (selected != index) {
                                setState(() => selected = index);
                              }
                              return false;
                            },
                            child: body,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OhosAlphabetIndexer(
                              indexer: tab == 0
                                  ? letters
                                  : letters.reversed.toList(),
                              size: Size(24, box.maxHeight),
                              autoCollapse: true,
                              showPopupBubble: true,
                              selectedIndex: selected,
                              onSelected: (letter) {
                                final index = rows.indexWhere(
                                  (name) => name.startsWith(letter),
                                );
                                if (index < 0) return;
                                scroll.jumpTo(
                                  math.min(
                                    index * height,
                                    scroll.position.maxScrollExtent,
                                  ),
                                );
                                setState(() => selected = index);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget badgeCase(BuildContext context) => SampleValue(<int>{}, (seen, change) {
  final theme = OhosTheme.of(context);
  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.policy.quantize(const Color(0xfff0dfba)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Color(0xff392611), fontSize: 15),
          child: const Column(
            children: [
              Row(
                children: [
                  CircleAvatar(child: Icon(Icons.person)),
                  SizedBox(width: 14),
                  Text('Jiaqi'),
                ],
              ),
              SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: Text('12\nCoupons', textAlign: TextAlign.center),
                  ),
                  Expanded(
                    child: Text(
                      '88.00\nHUAWEI Points',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < 4; i++)
            Expanded(
              child: OhosPressFeedback(
                onTap: () {
                  change({...seen, i});
                  showOhosToast(context, '✓');
                },
                child: Column(
                  children: [
                    OhosBadge(
                      count: seen.contains(i) ? 0 : [0, 123, 3, 0][i],
                      child: CircleAvatar(
                        backgroundColor: theme.cardColor,
                        child: Icon(
                          [
                            Icons.receipt_outlined,
                            Icons.card_giftcard,
                            Icons.message_outlined,
                            Icons.chat_bubble_outline,
                          ][i],
                          color: theme.textPrimaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ['Prize', 'Gift package', 'Comment', 'Message'][i],
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ],
  );
});

Widget listCase(BuildContext context) => Exhibit(
  SampleValue(
    1,
    (index, set) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 3; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: i == index
                  ? OhosTheme.of(
                      context,
                    ).policy.tint(OhosTheme.of(context).textPrimaryColor, .06)
                  : null,
              border: i == index && OhosTheme.of(context).usesOutlines
                  ? Border.fromBorderSide(
                      ohosBorderSide(
                        context,
                        OhosTheme.of(context).dividerColor,
                      ),
                    )
                  : null,
            ),
            child: OhosListTile(
              title: Text(
                'Single list',
                style: TextStyle(color: OhosTheme.of(context).textPrimaryColor),
              ),
              selected: i == index,
              divider: false,
              pressRadius: 14,
              onTap: () => set(i),
            ),
          ),
      ],
    ),
  ),
);

Widget dividerCase(BuildContext context) => ListView(
  padding: const EdgeInsets.all(16),
  children: [
    const OhosSubheader(title: 'Title'),
    for (final n in [2, 8]) ...[
      SceneSurface(
        child: Column(
          children: [
            for (int i = 0; i < n; i++) ...[
              OhosListTile(
                title: const Text('Single list'),
                divider: false,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showOhosToast(context, '${i + 1}'),
              ),
              if (i < n - 1) const OhosDivider(indent: 16, endIndent: 16),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
    ],
  ],
);

Widget blankCase(BuildContext context) => Exhibit(
  SampleValue(
    false,
    (more, set) => OhosPressFeedback(
      onTap: () => set(!more),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  flex: 4,
                  child: Text(
                    more ? 'List' : 'Single list',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Expanded(child: OhosBlank()),
              ],
            ),
          ),
          Text(more ? 'less' : 'more'),
          Icon(more ? Icons.expand_less : Icons.chevron_right),
        ],
      ),
    ),
  ),
);

Widget inputCase(BuildContext context) => ListView(
  padding: const EdgeInsets.all(16),
  children: [
    OhosSubheader(
      title: 'New contact',
      trailing: 'Save',
      onTrailingTap: () {
        FocusScope.of(context).unfocus();
        showOhosToast(context, 'Saved');
      },
    ),
    const Center(
      child: CircleAvatar(radius: 35, child: Icon(Icons.camera_alt_outlined)),
    ),
    const SizedBox(height: 12),
    const Center(child: Text('Save to Phone')),
    const SizedBox(height: 20),
    for (final row in const [
      ('Name', Icons.person_outline),
      ('Company', Icons.business_outlined),
      ('Phone number', Icons.phone_outlined),
    ]) ...[
      OhosTextField(
        hintText: row.$1,
        variant: OhosTextFieldVariant.filled,
        keyboardType: row.$1 == 'Phone number'
            ? TextInputType.phone
            : TextInputType.name,
        prefixIcon: Icon(row.$2),
      ),
      const SizedBox(height: 10),
    ],
  ],
);

Widget lockCase(BuildContext context) => const _PatternDemo();

class _PatternDemo extends StatefulWidget {
  const _PatternDemo();

  @override
  State<_PatternDemo> createState() => _PatternDemoState();
}

class _PatternDemoState extends State<_PatternDemo> {
  List<int>? pending;
  bool error = false;
  bool accepted = false;

  void draw(List<int> sequence) => setState(() {
    accepted = false;
    if (pending == null) {
      error = sequence.length < 4;
      if (!error) pending = sequence;
    } else {
      error = !listEquals(pending, sequence);
      if (!error) {
        pending = null;
        accepted = true;
      }
    }
  });

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final confirm = pending != null;
    final darkPanel = confirm && !theme.usesOutlines;
    final color = darkPanel ? Colors.white : theme.textPrimaryColor;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.cardColor,
        gradient: !darkPanel
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff505c71),
                  Color(0xff35486a),
                  Color(0xff142746),
                ],
              ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final short = box.maxHeight < 450;
          final size = math.min(box.maxWidth, short ? 210.0 : 360.0);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: box.maxHeight,
                minWidth: box.maxWidth,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (!confirm)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Setting the screen lock',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    child: Text(
                      confirm
                          ? 'Please draw your pattern'
                          : accepted
                          ? 'Pattern accepted'
                          : 'Please connect at least 4 dots',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: color),
                    ),
                  ),
                  OhosPatternLock(
                    key: ValueKey(confirm),
                    size: size,
                    circleColor: darkPanel ? Colors.white : null,
                    activeCircleColor: darkPanel ? Colors.white54 : null,
                    pathColor: darkPanel ? Colors.white38 : null,
                    onCompleted: draw,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      error
                          ? confirm
                                ? 'Patterns do not match'
                                : 'Please try again'
                          : confirm
                          ? 'Demo only'
                          : 'Use a sample pattern, never your real password.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: darkPanel
                            ? error
                                  ? const Color(0xffffb5ac)
                                  : Colors.white70
                            : theme.dangerColor,
                      ),
                    ),
                  ),
                  if (confirm)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: TextButton(
                          onPressed: () => setState(() {
                            pending = null;
                            error = false;
                          }),
                          child: Text('Back', style: TextStyle(color: color)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Widget textCase(BuildContext context) => SampleValue(
  false,
  (large, toggle) => ColoredBox(
    color: OhosTheme.of(context).isDark
        ? OhosTheme.of(context).cardColor
        : OhosTheme.of(context).policy.quantize(const Color(0xfff6efdf)),
    child: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const OhosText(
          'The construction of bridges',
          level: OhosTextLevel.titleLarge,
        ),
        const SizedBox(height: 20),
        for (final passage in [
          'A bridge begins with a question about the land. How far apart are the banks, how deep is the valley and where can the foundations rest?',
          'Engineers fit each span to its surroundings. The rhythm of the piers follows the shape of the river below. A long cable can carry the road across a channel without blocking the passage of ships.',
        ].indexed) ...[
          GestureDetector(
            onTap: () => toggle(!large),
            child: OhosText(
              passage.$2,
              level: large ? OhosTextLevel.bodyLarge : OhosTextLevel.bodyMedium,
            ),
          ),
          if (passage.$1 == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: examplePhoto(4),
            ),
        ],
      ],
    ),
  ),
);

Widget clockCase(BuildContext context) => SampleValue(
  false,
  (live, set) => Exhibit(
    OhosPressFeedback(
      onTap: () => set(!live),
      child: OhosTextClock(
        key: ValueKey(live),
        format: 'yyyy年M月d日 EEEE HH:mm:ss',
        locale: const Locale('zh'),
        clockSource: live ? null : () => DateTime(2023, 2, 4, 17, 0, 4),
        textStyle: OhosTheme.of(context).typography.titleSmall,
      ),
    ),
    surface: false,
  ),
);

Widget imageCase(BuildContext context) => SampleValue(
  false,
  (selected, set) => Exhibit(
    GestureDetector(
      onTap: () => set(!selected),
      child: AspectRatio(
        aspectRatio: 1.5,
        child: OhosImage(
          image: const AssetImage('assets/official/citrus.png'),
          selected: selected,
        ),
      ),
    ),
    surface: false,
  ),
);
