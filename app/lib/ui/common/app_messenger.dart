import 'dart:math' as math;

import 'package:flutter/gestures.dart' show HitTestResult;
import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The app's [ScaffoldMessenger]: every notice, whoever shows it, is a small pane of glass as
/// wide as its words. It goes by itself, also with an action on it, and at once when tapped.
/// It never stands on an input ([NoticeClearance]): the field and the mic stay free.
class AppMessenger extends ScaffoldMessenger {
  const AppMessenger({super.key, required super.child});

  @override
  ScaffoldMessengerState createState() => _AppMessengerState();
}

class _AppMessengerState extends ScaffoldMessengerState {
  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) => super.showSnackBar(
    // Draws a surface of its own.
    snackBar.backgroundColor == Colors.transparent ? snackBar : _glass(snackBar),
    snackBarAnimationStyle: snackBarAnimationStyle,
  );

  SnackBar _glass(SnackBar snackBar) => SnackBar(
    key: snackBar.key,
    content: _Notice(snackBar),
    padding: EdgeInsets.zero,
    backgroundColor: Colors.transparent,
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    margin: snackBar.margin ?? (snackBar.width == null ? NoticeClearance.marginOf(context) : null),
    width: snackBar.width,
    duration: snackBar.duration,
    // A screen reader needs the time to reach the action.
    persist: snackBar.persist && MediaQuery.accessibleNavigationOf(context),
    onVisible: snackBar.onVisible,
    dismissDirection: snackBar.dismissDirection,
    clipBehavior: Clip.none,
  );
}

/// The inputs notices stay clear of. One adds its context in `initState` and removes it in
/// `dispose`; only the one that can be touched right now counts.
abstract final class NoticeClearance {
  static final _inputs = <BuildContext>[];
  static const _gap = 8.0, _safeMinimum = 8.0;

  static void add(BuildContext input) => _inputs.add(input);
  static void remove(BuildContext input) => _inputs.remove(input);

  /// Just above the input in front; null without one, or when it fills most of the page.
  static EdgeInsets? marginOf(BuildContext context) {
    final view = View.of(context), media = MediaQuery.of(context);
    for (final input in _inputs.reversed) {
      final box = input.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      // Under a drawer, a sheet or another page it is not in the way.
      final hit = HitTestResult();
      WidgetsBinding.instance.hitTestInView(hit, rect.center, view.viewId);
      if (!hit.path.any((entry) => entry.target == box)) continue;
      final slot = media.size.height - media.viewInsets.bottom - rect.top;
      if (slot > media.size.height / 2) return null;
      final lift = math.max(0.0, slot - math.max(media.padding.bottom, _safeMinimum));
      return EdgeInsets.fromLTRB(16, 0, 16, lift + _safeMinimum + _gap);
    }
    return null;
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.bar);

  final SnackBar bar;

  static const _radius = 22.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), action = bar.action;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ScaffoldMessenger.of(context).removeCurrentSnackBar(reason: SnackBarClosedReason.dismiss),
          child: GlassSurface(
            tier: GlassTier.chrome,
            borderRadius: BorderRadius.circular(_radius),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Padding(
                      padding: bar.padding ?? EdgeInsets.fromLTRB(18, 12, action == null ? 18 : 4, 12),
                      child: bar.content,
                    ),
                  ),
                  if (action != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: TextButtonTheme(
                        data: TextButtonThemeData(
                          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                        ),
                        child: action,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
