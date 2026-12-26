import 'package:flutter/widgets.dart';

import 'fold_source.dart';

/// Constrains a full-window page to one uninterrupted area. Already applied
/// by OhosScaffold and OhosNavigationScaffold. Use around a custom page when
/// the host owns the scaffold. A flat display keeps its full responsive grid.
class OhosFoldLayout extends StatelessWidget {
  const OhosFoldLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => FoldSource(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final data = foldViewport(context, constraints.biggest);
        final full = Offset.zero & data.size;
        final region = constraints.biggest == data.size
            ? foldRegion(context, data)
            : full;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            region.left,
            region.top,
            full.right - region.right,
            full.bottom - region.bottom,
          ),
          child: MediaQuery(
            data: region == full
                ? data
                : data
                      .removeDisplayFeatures(region)
                      .copyWith(size: region.size),
            child: child,
          ),
        );
      },
    ),
  );
}
