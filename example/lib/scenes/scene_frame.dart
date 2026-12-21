import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../theme_switch.dart';

/// Phone scenes expand to their content width and stay centered on a tablet.
class SceneFrame extends StatelessWidget {
  const SceneFrame({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.footer,
    this.maxWidth = 720,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? footer;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    Widget centered(Widget child) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );

    return OhosScaffold(
      appBar: OhosAppBar(
        leading: const BackButton(),
        titleAlignment: OhosAppBarTitleAlignment.start,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [...actions, const ThemeSwitchButton()],
      ),
      body: centered(body),
      bottomNavigationBar: footer == null
          ? null
          : SafeArea(top: false, child: centered(footer!)),
    );
  }
}

class SceneSurface extends StatelessWidget {
  const SceneSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: theme.usesOutlines
            ? Border.fromBorderSide(ohosBorderSide(context, theme.dividerColor))
            : null,
      ),
      child: child,
    );
  }
}

class SceneList extends StatelessWidget {
  const SceneList({super.key, required this.children, this.controller});

  final List<Widget> children;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => ListView(
    controller: controller,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    children: children,
  );
}

class SceneAction extends StatelessWidget {
  const SceneAction({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: OhosPressFeedback(
      semanticLabel: label,
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox.square(dimension: 40, child: Icon(icon, size: 22)),
    ),
  );
}

class ScenePhoto extends StatelessWidget {
  const ScenePhoto(this.index, {super.key, required this.label});

  final int index;
  final String label;

  @override
  Widget build(BuildContext context) => OhosImage(
    image: AssetImage('assets/scenes/coast_$index.jpg'),
    fit: OhosImageFit.cover,
    semanticLabel: label,
    borderRadius: 16,
    filterQuality: FilterQuality.medium,
    errorPlaceholder: SceneSurface(
      child: Center(
        child: Icon(Icons.landscape_outlined, semanticLabel: label),
      ),
    ),
  );
}

const coastNames = ['礁岛灯塔', '日落海崖', '渔村午后', '蓝色渔船', '石阶与苔藓', '茶山薄雾'];
