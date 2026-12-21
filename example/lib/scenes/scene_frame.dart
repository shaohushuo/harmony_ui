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
    this.background,
    this.scrollController,
    this.floatFooter = false,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? footer;
  final double maxWidth;
  final Color? background;
  final ScrollController? scrollController;

  /// Extends the scene scroll surface beneath a floating footer.
  final bool floatFooter;

  @override
  Widget build(BuildContext context) {
    Widget centered(Widget child) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );

    final theme = OhosTheme.of(context);
    final overlayFooter = footer != null && floatFooter;
    return OhosScaffold(
      backgroundColor: background,
      appBar: OhosAppBar(
        backgroundColor: background,
        scrollController: scrollController,
        leading: OhosIconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          color: theme.textPrimaryColor,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
        ),
        titleAlignment: OhosAppBarTitleAlignment.start,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [...actions, const ThemeSwitchButton()],
      ),
      body: centered(
        overlayFooter
            ? Stack(
                fit: StackFit.expand,
                children: [
                  body,
                  Align(alignment: Alignment.bottomCenter, child: footer!),
                ],
              )
            : body,
      ),
      bottomNavigationBar: footer == null || overlayFooter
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
  const SceneList({
    super.key,
    required this.children,
    this.controller,
    this.bottomPadding = 24,
  });

  final List<Widget> children;
  final ScrollController? controller;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => ListView(
    controller: controller,
    padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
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
      child: SizedBox.square(
        dimension: 40,
        child: Icon(
          icon,
          size: 22,
          color: OhosTheme.of(context).textPrimaryColor,
        ),
      ),
    ),
  );
}

class ScenePhoto extends StatelessWidget {
  const ScenePhoto(
    this.index, {
    super.key,
    required this.label,
    this.selected = false,
  });

  final int index;
  final bool selected;
  final String label;

  @override
  Widget build(BuildContext context) => OhosImage(
    image: AssetImage('assets/scenes/coast_$index.jpg'),
    fit: OhosImageFit.cover,
    selected: selected,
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
