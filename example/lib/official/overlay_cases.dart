import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';

class OverlayExample extends StatefulWidget {
  const OverlayExample(this.kind, {super.key});
  final String kind;
  @override
  State<OverlayExample> createState() => _OverlayExampleState();
}

class _OverlayExampleState extends State<OverlayExample> {
  final anchor = GlobalKey();
  // The signal only owns the transient text bubble for this case.
  final dismissPopup = ValueNotifier<int>(0);
  String result = '';

  @override
  void dispose() {
    dismissPopup.value++;
    dismissPopup.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) open();
    });
  }

  Future<void> open() async {
    final theme = OhosTheme.of(context);
    switch (widget.kind) {
      case 'bindsheet':
        await showOhosBottomSheet(
          context: context,
          title: 'Title',
          lightMaterial: false,
          type: OhosSheetType.bottom,
          detents: const [
            OhosSheetDetent.size(OhosSheetSize.medium),
            OhosSheetDetent.size(OhosSheetSize.large),
          ],
          initialDetent: 1,
          content: Container(
            height: MediaQuery.sizeOf(context).height * .81,
            width: double.infinity,
            color: theme.policy.quantize(const Color(0xffa6e6f0)),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Subtitle', style: TextStyle(color: Colors.black87)),
            ),
          ),
        );
      case 'dialog':
        final accepted = await showOhosDialog<bool>(
          context: context,
          title: 'Ultra battery saver',
          contentWidget: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Only some apps are available in Ultra battery saver. Enable?',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                width: 108,
                height: 126,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.policy.quantize(const Color(0xff606060)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Icon(Icons.battery_saver_outlined, color: Colors.white),
                    Text(
                      '08:08',
                      style: TextStyle(color: Colors.white, fontSize: 21),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            for (final value in [false, true])
              OhosDialogAction(
                label: value ? 'OK' : 'Cancel',
                onPressed: () => Navigator.pop(context, value),
              ),
          ],
        );
        if (mounted && accepted != null) {
          setState(() => result = accepted ? 'On' : 'Off');
        }
      case 'menu':
        final size = MediaQuery.sizeOf(context);
        final value = await showOhosMenu<int>(
          context: context,
          position: RelativeRect.fromLTRB(
            (size.width - 224) / 2,
            (size.height - 208).clamp(0.0, size.height) / 2,
            (size.width - 224) / 2,
            0,
          ),
          items: [
            for (int i = 0; i < 4; i++)
              OhosMenuItem(
                label: 'Menu Item',
                icon: Icons.stars_rounded,
                value: i,
              ),
          ],
        );
        if (mounted && value != null) {
          setState(() => result = 'Menu Item ${value + 1}');
        }
      case 'popup':
        dismissPopup.value++;
        showOhosPopup(
          dismissSignal: dismissPopup,
          context: context,
          targetKey: anchor,
          content: 'AAAAAAAAAAAAA',
        );
      case 'component_snackbar':
        showOhosSnackBar(
          context,
          message: 'Title',
          icon: const Icon(Icons.stars_rounded),
          actionLabel: 'Text button',
          showCloseButton: true,
          onAction: () {
            if (mounted) setState(() => result = '✓');
          },
        );
      case 'toast':
        showOhosToast(
          context,
          'Already the latest version',
          lightMaterial: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kind == 'toast') {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OhosSubheader(title: 'Setting'),
          SceneSurface(
            child: Column(
              children: [
                for (final label in [
                  'Customer service',
                  'Problem feedback',
                  'Update',
                  'Single list',
                ])
                  OhosListTile(
                    title: Text(label),
                    trailing: const Icon(Icons.chevron_right),
                    divider: label != 'Single list',
                    onTap: label == 'Update'
                        ? open
                        : () => showOhosToast(context, label),
                  ),
              ],
            ),
          ),
        ],
      );
    }
    if (widget.kind == 'popup') {
      return Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => dismissPopup.value++,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/official/penida.jpg',
              fit: BoxFit.cover,
              opacity: const AlwaysStoppedAnimation(.25),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Title',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    for (var i = 0; i < 3; i++)
                      OhosIconButton(
                        key: i == 2 ? anchor : null,
                        icon: Icon(
                          [Icons.search, Icons.add, Icons.more_horiz][i],
                        ),
                        onPressed: i == 2
                            ? open
                            : () => showOhosToast(
                                context,
                                i == 0 ? 'Search' : 'Add',
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Center(
      child: OhosButton(
        onPressed: open,
        child: Text(result.isEmpty ? '再次展示' : result),
      ),
    );
  }
}

Widget selectionMenu(BuildContext context) {
  final theme = OhosTheme.of(context);
  return ListView(
    padding: const EdgeInsets.fromLTRB(16, 36, 16, 16),
    children: [
      const OhosSubheader(title: 'Title'),
      const SizedBox(height: 56),
      TextSelectionTheme(
        data: TextSelectionThemeData(
          cursorColor: theme.highlightColor,
          selectionColor: theme.policy.tint(theme.highlightColor, .25),
          selectionHandleColor: theme.highlightColor,
        ),
        child: OhosTextField(
          initialValue:
              'The experiments used examples from several fields and explored imaginary problems through language.',
          maxLines: 5,
          contextMenuBuilder: (overlay, editable) =>
              OhosSelectionToolbar.editable(
                context: overlay,
                editableTextState: editable,
                showLabels: true,
                items: [
                  OhosSelectionMenuItem(
                    id: 'translate',
                    label: 'Translate',
                    icon: Icons.translate,
                    onSelected: () =>
                        showOhosToast(context, '示例译文 · 实验通过语言探索想象中的问题。'),
                  ),
                ],
              ),
        ),
      ),
    ],
  );
}
