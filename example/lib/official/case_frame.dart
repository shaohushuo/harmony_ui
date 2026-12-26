import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';

/// A case owns its state. Resetting switches the subtree without replacing the route.
class OfficialCase {
  const OfficialCase(this.slug, this.label, this.figure, this.hint, this.build);
  final String slug;
  final String label;
  final int figure;
  final String hint;
  final WidgetBuilder build;
  String get number => '图 ${figure.toString().padLeft(2, '0')}';
}

class OfficialDetail extends StatefulWidget {
  const OfficialDetail(this.item, {super.key});
  final OfficialCase item;
  @override
  State<OfficialDetail> createState() => _OfficialDetailState();
}

class _OfficialDetailState extends State<OfficialDetail> {
  int revision = 0;
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    if (item.slug == 'titlebar') {
      return OhosScaffold(body: Builder(builder: item.build));
    }
    return SceneFrame(
      title: item.label,
      maxWidth: 540,
      actions: [
        OhosIconButton(
          tooltip: '操作说明',
          icon: const Icon(Icons.info_outline),
          onPressed: () => showOhosDialog<void>(
            context: context,
            title: '${item.label} · ${item.number}',
            content: item.hint,
            actions: [
              OhosDialogAction(
                label: '知道了',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        OhosIconButton(
          tooltip: '复位',
          icon: const Icon(Icons.refresh),
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            setState(() => revision++);
          },
        ),
      ],
      body: Builder(key: ValueKey((item.slug, revision)), builder: item.build),
    );
  }
}

/// Scroll a short illustration only when the available height is insufficient.
class Exhibit extends StatelessWidget {
  const Exhibit(this.child, {super.key, this.surface = true});
  final Widget child;
  final bool surface;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: surface
                ? SceneSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 28,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Center(child: child),
                    ),
                  )
                : child,
          ),
        ),
      ),
    ),
  );
}

/// Local controlled value for the one-control examples.
class SampleValue<T> extends StatefulWidget {
  const SampleValue(this.initial, this.builder, {super.key});
  final T initial;
  final Widget Function(T, ValueChanged<T>) builder;
  @override
  State<SampleValue<T>> createState() => _SampleValueState<T>();
}

class _SampleValueState<T> extends State<SampleValue<T>> {
  late T value = widget.initial;
  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

Widget examplePhoto(int index, {double height = 180}) => ClipRRect(
  borderRadius: BorderRadius.circular(14),
  child: Image.asset(
    'assets/scenes/coast_${index % 6}.jpg',
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
  ),
);
