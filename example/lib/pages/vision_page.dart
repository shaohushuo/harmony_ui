import '../src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:harmony_ui/harmony_ui.dart';

/// Local photographs and an in-memory player model, with no media service.
/// A TV already has the profile. The gallery simulates it on other hosts.
class VisionPage extends StatelessWidget {
  const VisionPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (OhosDeviceScope.isVisionOf(context)) return const _Library();
    return OhosVisionScope(
      child: OhosTheme(
        data: OhosTheme.of(context),
        child: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const _Library()),
        ),
      ),
    );
  }
}

class _Library extends StatefulWidget {
  const _Library();
  @override
  State<_Library> createState() => _LibraryState();
}

class _LibraryState extends State<_Library> {
  static const titles = ['潮汐之间', '海岸来信', '沿海公路'];
  final more = GlobalKey();
  int section = 0;
  int film = 0;
  bool playing = false;
  bool captions = true;
  bool continuous = false;
  double position = 30;

  void choose(int i) => setState(() {
    film = i;
    section = 0;
    playing = false;
    position = 0;
  });

  Future<void> options() async {
    final choice = await showOhosMenu<int>(
      context: context,
      anchor: more,
      items: [
        OhosMenuItem(value: 0, label: captions ? '关闭字幕' : '开启字幕'),
        const OhosMenuItem(value: 1, label: '从头播放'),
      ],
    );
    if (!mounted || choice == null) return;
    setState(() {
      if (choice == 0) {
        captions = !captions;
      } else {
        position = 0;
        playing = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final type = theme.typography;
    return OhosScaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(
            LogicalKeyboardKey.contextMenu,
            includeRepeats: false,
          ): options,
        },
        child: LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxWidth < 560;
            final short = box.maxHeight < 370;
            final gap = short ? 6.0 : 18.0;
            final pages = OhosSegmentedButton<int>(
              segments: const [
                OhosSegment(label: '精选', value: 0),
                OhosSegment(label: '片库', value: 1),
                OhosSegment(label: '设置', value: 2),
              ],
              selected: section,
              onSelected: (i) => setState(() => section = i),
            );
            final header = Row(
              children: [
                if (!compact)
                  Expanded(
                    child: Text(
                      '海岸放映室',
                      style: type.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Expanded(flex: 2, child: pages),
                if (!compact) const Spacer(),
                OhosIconButton(
                  key: more,
                  icon: const Icon(Icons.more_horiz),
                  tooltip: '播放选项',
                  onPressed: options,
                ),
              ],
            );
            final banner = ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/scenes/coast_$film.jpg',
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xe0000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 16,
                    bottom: short ? 10 : 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!short)
                          Text(
                            '自然纪实    /    0${film + 1}     ·     模拟播放',
                            style: type.bodySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        Text(
                          titles[film],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (short ? type.titleMedium : type.displayMedium)
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
            final controls = Row(
              children: [
                OhosButton(
                  onPressed: () => setState(() => playing = !playing),
                  child: Text(playing ? '暂停' : '播放'),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: OhosSlider(
                    value: position,
                    divisions: 20,
                    onChanged: (v) => setState(() => position = v),
                  ),
                ),
                if (!compact)
                  Text('${position.round()}%', style: type.bodyMedium),
                OhosIconButton(
                  icon: const Icon(Icons.skip_next_rounded),
                  tooltip: '下一部',
                  onPressed: () => choose((film + 1) % titles.length),
                ),
              ],
            );
            final body = switch (section) {
              0 => Column(
                children: [
                  Expanded(child: banner),
                  SizedBox(height: gap),
                  controls,
                ],
              ),
              1 => GridView.count(
                crossAxisCount: compact ? 1 : 3,
                crossAxisSpacing: 14,
                mainAxisSpacing: 12,
                childAspectRatio: compact ? 3 : 1.5,
                children: [
                  for (var i = 0; i < titles.length; i++)
                    OhosCard(
                      padding: EdgeInsets.zero,
                      onTap: () => choose(i),
                      child: Column(
                        children: [
                          Expanded(
                            child: Image.asset(
                              'assets/scenes/coast_$i.jpg',
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              titles[i],
                              style: type.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              _ => Row(
                children: [
                  if (!compact) ...[
                    Expanded(child: banner),
                    SizedBox(width: gap),
                  ],
                  Expanded(
                    child: ListView(
                      children: [
                        OhosListTile(
                          title: const Text('显示字幕'),
                          trailing: OhosSwitch(
                            value: captions,
                            onChanged: (v) => setState(() => captions = v),
                          ),
                        ),
                        OhosListTile(
                          title: const Text('自动连播'),
                          trailing: OhosSwitch(
                            value: continuous,
                            onChanged: (v) => setState(() => continuous = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            };
            return Column(
              children: [
                header,
                SizedBox(height: gap),
                Expanded(child: body),
                if (!short && !compact) ...[
                  SizedBox(height: gap),
                  Text(
                    '方向键移动或调节进度　·　确认键选择　·　菜单键打开播放选项',
                    style: type.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
