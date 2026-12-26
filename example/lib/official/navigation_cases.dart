import 'package:flutter/material.dart';
import 'package:harmony_icons/harmony_icons.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import 'case_frame.dart';

Widget tabsCase(BuildContext context) => SampleValue(
  0,
  (index, select) => Column(
    children: [
      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageViewExample(index),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OhosNavigationBar(
                  type: OhosNavigationBarType.float,
                  currentIndex: index,
                  onDestinationSelected: select,
                  destinations: [
                    for (int i = 0; i < 4; i++)
                      const OhosNavigationDestination(
                        icon: Icon(Icons.account_circle),
                        label: 'Tab',
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      OhosNavigationBar(
        currentIndex: index,
        onDestinationSelected: select,
        destinations: [
          for (int i = 0; i < 4; i++)
            const OhosNavigationDestination(
              icon: Icon(Icons.account_circle),
              label: 'Tab',
            ),
        ],
      ),
    ],
  ),
);

class PageViewExample extends StatelessWidget {
  const PageViewExample(this.index, {super.key});
  final int index;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : OhosTheme.of(
            context,
          ).policy.scaleMotion(const Duration(milliseconds: 180)),
    child: Image.asset(
      'assets/scenes/coast_$index.jpg',
      key: ValueKey(index),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    ),
  );
}

Widget titleCase(BuildContext context) => SampleValue(
  0,
  (count, add) => Column(
    children: [
      OhosAppBar(
        title: const Text('Title'),
        titleAlignment: OhosAppBarTitleAlignment.start,
        leading: BackButton(onPressed: () => Navigator.maybePop(context)),
        actions: [
          OhosIconButton(
            icon: const Icon(Icons.add),
            onPressed: () => add(count + 1),
          ),
          OhosIconButton(
            icon: const Icon(OhosIcons.grid),
            onPressed: () => showOhosToast(context, '$count items'),
          ),
        ],
      ),
      Expanded(
        child: ListView.builder(
          itemCount: count,
          itemBuilder: (_, i) => OhosListTile(title: Text('Item ${i + 1}')),
        ),
      ),
    ],
  ),
);

Widget indicatorCase(BuildContext context) => SampleValue(
  1,
  (index, set) => Exhibit(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onHorizontalDragEnd: (details) =>
              set((index + (details.primaryVelocity! < 0 ? 1 : -1)) % 5),
          child: examplePhoto(index),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OhosIconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => set((index + 4) % 5),
            ),
            Flexible(
              child: OhosPageIndicator(
                count: 5,
                currentIndex: index,
                onSelected: set,
                mask: true,
              ),
            ),
            OhosIconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => set((index + 1) % 5),
            ),
          ],
        ),
      ],
    ),
    surface: false,
  ),
);

Widget toolbarCase(BuildContext context) => SampleValue(
  2,
  (selected, set) => Column(
    children: [
      Expanded(
        child: Center(
          child: Icon(
            selected == 2 ? Icons.star : Icons.star_outline,
            size: 64,
            color: OhosTheme.of(context).highlightColor,
          ),
        ),
      ),
      OhosToolbar(
        activeIndex: selected,
        items: [
          for (int i = 0; i < 3; i++)
            OhosToolbarItem(
              label: 'Action',
              icon: selected == i ? Icons.star : Icons.star_outline,
              state: OhosToolbarItemState.activated,
              onPressed: () => set(i),
            ),
        ],
      ),
    ],
  ),
);

Widget selectCase(BuildContext context) => SampleValue(
  0,
  (index, set) => Exhibit(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              flex: 2,
              child: OhosSelect<int>(
                value: index,
                onChanged: set,
                options: [
                  for (final item in ['Select', 'Name', 'Company'].indexed)
                    OhosSelectOption(label: item.$2, value: item.$1),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: OhosTheme(
                data: OhosTheme.of(
                  context,
                ).copyWith(cardColor: OhosTheme.of(context).backgroundColor),
                child: OhosSearchBar(
                  hintText: 'Search...',
                  onSubmitted: (query) {
                    final scope = ['All', 'Name', 'Company'][index];
                    showOhosToast(context, '$scope · $query');
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

Widget searchCase(BuildContext context) => SampleValue(
  false,
  (open, toggle) => SampleValue(
    '',
    (query, filter) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (open)
          OhosSearchBar(
            autofocus: true,
            hintText: 'Search...',
            onChanged: filter,
            onCancel: () {
              filter('');
              toggle(false);
            },
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OhosIconButton(
                icon: const Icon(Icons.search),
                onPressed: () => toggle(true),
              ),
              OhosIconButton(
                icon: const Icon(Icons.add),
                onPressed: () => showOhosToast(context, 'Add'),
              ),
              OhosIconButton(
                icon: const Icon(OhosIcons.grid),
                onPressed: () => showOhosToast(context, 'Grid'),
              ),
            ],
          ),
        const OhosSubheader(title: 'Title', secondaryTitle: 'Subtitle'),
        for (int i = 0; i < 8; i++)
          if ('Item ${i + 1}'.toLowerCase().contains(query.toLowerCase()))
            Container(
              height: 88,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: OhosTheme.of(
                  context,
                ).policy.tint(OhosTheme.of(context).textPrimaryColor, .05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: query.isNotEmpty
                  ? Center(child: Text('Item ${i + 1}'))
                  : null,
            ),
      ],
    ),
  ),
);

Widget chipsCase(BuildContext context) => SampleValue(
  0,
  (selected, choose) => SampleValue(
    '',
    (query, filter) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const OhosSubheader(title: 'Title'),
        OhosSearchBar(hintText: 'Search...', onChanged: filter),
        const SizedBox(height: 14),
        Stack(
          children: [
            examplePhoto(
              selected,
              height: MediaQuery.sizeOf(context).height < 480 ? 88 : 204,
            ),
            const Positioned(
              bottom: 18,
              left: 16,
              child: Text(
                'Description',
                style: TextStyle(
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 5)],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < 6; i++)
                if ('chips ${i + 1}'.contains(query.toLowerCase()))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: OhosChip(
                      label: const Text('Chips'),
                      icon: const Icon(Icons.folder_outlined),
                      selectedIcon: const Icon(Icons.star),
                      selected: selected == i,
                      activatedBackgroundColor: OhosTheme.of(
                        context,
                      ).policy.quantize(const Color(0xffff681b)),
                      onPressed: () => choose(i),
                    ),
                  ),
            ],
          ),
        ),
      ],
    ),
  ),
);

Widget subTabsCase(BuildContext context) => SampleValue(
  <int>{0, 1},
  (active, change) => ListView(
    children: [
      Stack(
        children: [
          examplePhoto(active.length, height: 220),
          const Positioned(
            left: 20,
            bottom: 32,
            child: Text(
              'Ireland',
              style: TextStyle(
                fontSize: 25,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 6)],
              ),
            ),
          ),
          const Positioned(
            left: 20,
            bottom: 14,
            child: Text(
              'Themes show you the world',
              style: TextStyle(
                color: Colors.white,
                shadows: [Shadow(blurRadius: 6)],
              ),
            ),
          ),
        ],
      ),
      OhosChipGroup(
        multiple: true,
        scrollable: true,
        selectedIndexes: active,
        onSelectionChanged: change,
        items: [
          for (final title in ['Recommended', 'Cape Diary', 'Travel', 'Hiking'])
            OhosChipItem(label: Text(title)),
        ],
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final i in [0, 1])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      examplePhoto(
                        active.fold(i, (sum, k) => sum + k + 1),
                        height: 230,
                      ),
                      const Text(
                        '08:08',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          shadows: [Shadow(blurRadius: 5)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  ),
);

Widget subheadCase(BuildContext context) => SampleValue(
  false,
  (more, expand) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      OhosSubheader(
        title: 'Content subheading',
        trailing: more ? 'Less' : 'More',
        onTrailingTap: () => expand(!more),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < (more ? 12 : 6); i++)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    const SizedBox.square(
                      dimension: 64,
                      child: SceneSurface(child: Icon(Icons.apps)),
                    ),
                    Text(more ? 'App ${i + 1}' : 'App Name'),
                    const Text('Category', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
          ],
        ),
      ),
      OhosSubheader(
        title: 'Content subheading',
        trailing: 'More',
        onTrailingTap: () => expand(!more),
      ),
      if (more)
        examplePhoto(4)
      else
        const SizedBox(
          height: 190,
          child: SceneSurface(child: SizedBox.expand()),
        ),
    ],
  ),
);
