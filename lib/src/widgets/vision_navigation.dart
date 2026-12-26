import 'dart:math' as math;

import '../material_compat.dart';
import 'package:flutter/services.dart';

import '../theme/ohos_stroke.dart';
import '../theme/ohos_theme.dart';
import 'cockpit_layout.dart';
import 'ohos_device_scope.dart';
import 'ohos_focus_ring.dart';

// KEYCODE_DPAD_CENTER (2016) is unmapped in some Flutter OHOS embedders.
// Accept both the OHOS plane and ArkTS's truncated 32-bit bitwise result.
bool visionConfirm(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.select ||
    key == LogicalKeyboardKey.enter ||
    key == LogicalKeyboardKey.numpadEnter ||
    key.keyId == 0x019000007e0 ||
    key.keyId == 2016;

bool visionBack(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.goBack ||
    key == LogicalKeyboardKey.browserBack ||
    key == LogicalKeyboardKey.escape;

TraversalDirection? visionDirection(LogicalKeyboardKey key) => switch (key) {
  LogicalKeyboardKey.arrowUp => TraversalDirection.up,
  LogicalKeyboardKey.arrowDown => TraversalDirection.down,
  LogicalKeyboardKey.arrowLeft => TraversalDirection.left,
  LogicalKeyboardKey.arrowRight => TraversalDirection.right,
  _ => null,
};

/// One keyboard dispatcher per TV tree, including the Navigator's popup
/// routes. Never intercept another window's keys or force global highlight
/// mode. Widgets with value-editing keys get first use of the arrows.
class VisionHost extends StatelessWidget {
  const VisionHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!OhosDeviceScope.isVisionOf(context) ||
        context.dependOnInheritedWidgetOfExactType<_Owner>() != null) {
      return child;
    }
    final media = MediaQuery.maybeOf(context);
    if (media == null) return _Remote(child: child);
    final padding = _safeInsets(media);
    // Flutter's own popup menu and route layouts also read these insets.
    return _Remote(
      child: MediaQuery(
        data: media.copyWith(
          padding: padding,
          viewPadding: EdgeInsets.fromLTRB(
            math.max(padding.left, media.viewPadding.left),
            math.max(padding.top, media.viewPadding.top),
            math.max(padding.right, media.viewPadding.right),
            math.max(padding.bottom, media.viewPadding.bottom),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _Owner extends InheritedWidget {
  const _Owner({required this.owner, required super.child});
  final _RemoteState owner;
  @override
  bool updateShouldNotify(_Owner oldWidget) => owner != oldWidget.owner;
}

class _Remote extends StatefulWidget {
  const _Remote({required this.child});
  final Widget child;
  @override
  State<_Remote> createState() => _RemoteState();
}

class _RemoteState extends State<_Remote> {
  final _manager = FocusManager.instance;
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    _manager.addListener(_schedule);
    _manager.addEarlyKeyEventHandler(_key);
    _schedule();
  }

  @override
  void dispose() {
    _manager.removeListener(_schedule);
    _manager.removeEarlyKeyEventHandler(_key);
    super.dispose();
  }

  bool _owns(FocusNode n) {
    final c = n.context;
    return c != null &&
        c.mounted &&
        c.getInheritedWidgetOfExactType<_Owner>()?.owner == this &&
        OhosDeviceScope.readVision(c);
  }

  void _schedule() {
    if (_pending) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (!mounted) return;
      final node = _manager.primaryFocus;
      if (node is FocusScopeNode) {
        _first(node);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  bool _first(FocusScopeNode scope) {
    // Restrict the search to the foreground route. A label or a disabled
    // control must not become a spurious stop in the remote's path.
    final nodes = scope.traversalDescendants.where((n) {
      if (n is FocusScopeNode || !_owns(n)) return false;
      final c = n.context!;
      final box = c.findRenderObject();
      return box is RenderBox &&
          box.hasSize &&
          !box.size.isEmpty &&
          box.attached &&
          (ModalRoute.of(c)?.isCurrent ?? true);
    }).toList();
    if (nodes.isEmpty) return false;
    final ordered = ReadingOrderTraversalPolicy().sortDescendants(
      nodes,
      nodes.first,
    );
    final first = ordered.first;
    final reader = first.context!
        .findAncestorStateOfType<_VisionDialogScrollState>();
    if (reader != null && reader.firstActionBelowViewport(first)) {
      reader.focus.requestFocus();
      return true;
    }
    first.requestFocus();
    Scrollable.ensureVisible(
      first.context!,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    return true;
  }

  KeyEventResult _key(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final confirm = visionConfirm(key);
    final back = visionBack(key);
    final dir = visionDirection(key);
    if (!confirm && !back && dir == null) return KeyEventResult.ignored;
    final node = _manager.primaryFocus;
    if (node == null) return KeyEventResult.ignored;
    if (node is FocusScopeNode && !back && _first(node)) {
      return KeyEventResult.handled;
    }
    if (!_owns(node)) return KeyEventResult.ignored;
    final c = node.context!;
    if (event is KeyRepeatEvent && (confirm || back)) {
      return KeyEventResult.handled;
    }
    if (back) {
      // Give local edit modes and pop interception priority. The system
      // retains Back on the root page, along with Home, power and volume.
      if (c.getInheritedWidgetOfExactType<VisionEditing>()?.active ?? false) {
        return KeyEventResult.ignored;
      }
      if (c.findAncestorWidgetOfExactType<EditableText>() != null) {
        node.unfocus();
        return KeyEventResult.handled;
      }
      final navigator = Navigator.maybeOf(c);
      if (navigator != null && navigator.canPop()) {
        navigator.maybePop();
        return KeyEventResult.handled;
      }
    }
    if (confirm &&
        c.findAncestorStateOfType<_VisionDialogScrollState>()?.focus == node) {
      return KeyEventResult.ignored;
    }
    if (confirm && c.getInheritedWidgetOfExactType<VisionEditing>() == null) {
      final action = Actions.maybeFind<ActivateIntent>(c);
      const intent = ActivateIntent();
      if (action != null && action.isEnabled(intent)) {
        Actions.of(c).invokeAction(action, intent, c);
        return KeyEventResult.handled;
      }
    }
    // Flutter's directional traversal dispatches after the focused control.
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    _schedule();
    return _Owner(owner: this, child: widget.child);
  }
}

/// A value editor that needs the remote's Back key before its route.
class VisionEditing extends InheritedWidget {
  const VisionEditing({super.key, required this.active, required super.child});
  final bool active;
  @override
  bool updateShouldNotify(VisionEditing oldWidget) =>
      oldWidget.active != active;
}

EdgeInsets _safeInsets(MediaQueryData data) {
  final p = data.padding;
  final x = math.min(56.0, data.size.width / 6);
  final y = math.min(27.0, data.size.height / 6);
  return EdgeInsets.fromLTRB(
    math.max(x, p.left),
    math.max(y, p.top),
    math.max(x, p.right),
    math.max(y, p.bottom),
  );
}

// Only actual pointer motion transfers focus. Relayout under a stationary
// pointer (e.g. scrolling with a D-pad) must not steal it back.
class VisionPointer extends StatelessWidget {
  const VisionPointer({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!OhosDeviceScope.isVisionOf(context)) return child;
    if (FocusManager.instance.primaryFocus is FocusScopeNode) {
      context.getInheritedWidgetOfExactType<_Owner>()?.owner._schedule();
    }
    final node = Focus.maybeOf(context, createDependency: false);
    if (node == null || !node.canRequestFocus) return child;
    void point(PointerEvent event) {
      if (!node.hasFocus && node.canRequestFocus) node.requestFocus();
    }

    return MouseRegion(
      onHover: point,
      child: Listener(onPointerDown: point, child: child),
    );
  }
}

class _InsetsConsumed extends InheritedWidget {
  const _InsetsConsumed({required super.child});
  @override
  bool updateShouldNotify(_InsetsConsumed oldWidget) => false;
}

/// The intersection of UX 6.1 and the page content margins is 56 × 27.
/// Preserve any larger system insets, and consume the result only once.
class VisionPage extends StatelessWidget {
  const VisionPage({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (OhosDeviceScope.isCockpitOf(context)) {
      return CockpitViewport(child: child);
    }
    if (!OhosDeviceScope.isVisionOf(context) ||
        context.dependOnInheritedWidgetOfExactType<_InsetsConsumed>() != null) {
      return child;
    }
    final data = MediaQuery.of(context);
    final safe = _safeInsets(data);
    final local = safe.deflateRect(Offset.zero & data.size);
    if (local.isEmpty) return child;
    return VisionHost(
      child: _InsetsConsumed(
        child: Padding(
          padding: safe,
          child: MediaQuery(
            data: data.removeDisplayFeatures(local).copyWith(size: local.size),
            child: FocusTraversalGroup(child: child),
          ),
        ),
      ),
    );
  }
}

/// A very tall TV dialog can put even the first action below the fold.
/// Keep the beginning readable until the viewer explicitly navigates to it.
class VisionDialogScroll extends StatefulWidget {
  const VisionDialogScroll({
    super.key,
    required this.child,
    required this.radius,
  });
  final BorderRadius radius;
  final Widget child;

  @override
  State<VisionDialogScroll> createState() => _VisionDialogScrollState();
}

class _VisionDialogScrollState extends State<VisionDialogScroll> {
  final focus = FocusNode(debugLabel: 'TV dialog viewport');
  final _scroll = ScrollController();

  @override
  void dispose() {
    focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool firstActionBelowViewport(FocusNode first) =>
      _scroll.hasClients &&
      _scroll.position.hasContentDimensions &&
      _scroll.position.extentBefore == 0 &&
      first.rect.top >= focus.rect.bottom;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_scroll.hasClients) {
      return KeyEventResult.ignored;
    }
    final first = focus.traversalDescendants.firstOrNull;
    final pos = _scroll.position;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp &&
        pos.extentBefore > 0 &&
        (node.hasPrimaryFocus || (first?.hasPrimaryFocus ?? false))) {
      focus.requestFocus();
      pos.jumpTo(
        math.max(pos.minScrollExtent, pos.pixels - pos.viewportDimension * .8),
      );
      return KeyEventResult.handled;
    }
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.arrowDown && pos.extentAfter > 0) {
      pos.jumpTo(
        math.min(pos.maxScrollExtent, pos.pixels + pos.viewportDimension * .8),
      );
      if (pos.extentAfter > 0) return KeyEventResult.handled;
    } else if (!visionConfirm(key) && key != LogicalKeyboardKey.arrowDown) {
      return KeyEventResult.ignored;
    }
    if (first != null) {
      first.requestFocus();
      Scrollable.ensureVisible(
        first.context!,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: focus,
    skipTraversal: true,
    onKeyEvent: _key,
    child: Builder(
      builder: (c) {
        final reading = Focus.of(c).hasPrimaryFocus;
        final theme = OhosTheme.of(c);
        return CustomPaint(
          foregroundPainter: reading
              ? OhosFocusRingPainter(
                  borderRadius: widget.radius,
                  strokeWidth: ohosStrokeWidth(c, 3),
                  color: ohosFocusColor(theme, null, true),
                  gapColor: theme.popupColor,
                )
              : null,
          child: SingleChildScrollView(
            controller: _scroll,
            child: widget.child,
          ),
        );
      },
    ),
  );
}
