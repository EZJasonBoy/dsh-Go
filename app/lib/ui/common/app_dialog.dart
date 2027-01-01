import 'package:flutter/material.dart';

import '../theme/motion.dart';
import 'liquid_pop.dart';

/// 全 App 弹对话框的唯一入口,用法和 [showDialog] 一样。
///
/// 从小到大弹出来,收起时缩小淡出([LiquidPop]);灵动档带一点液态的回弹。
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  void Function(ModalRoute<Object?> route, Route<dynamic>? nextRoute)? onRouteChanged,
}) {
  // This opaque identity belongs only to the opted-in caller of this exact
  // dialog. The previous owned route can identify it before its builder runs.
  final settings = onRouteChanged == null ? null : RouteSettings(arguments: onRouteChanged);
  Widget content(BuildContext context) => onRouteChanged == null
      ? builder(context)
      : _DialogRouteObservation(
          onRouteChanged: onRouteChanged,
          child: Builder(builder: builder),
        );
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    routeSettings: settings,
    animationStyle: AppMotion.reduced(context)
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: LiquidPop.duration,
            reverseDuration: LiquidPop.exit,
            // The route's own fade stays out of it: [LiquidPop] fades the dialog.
            curve: const Threshold(0),
            reverseCurve: const Threshold(0),
          ),
    builder: (context) => LiquidPop(
      animation: ModalRoute.of(context)!.animation!,
      child: Builder(builder: content),
    ),
  );
}

/// Observe the actual dialog route without replacing showDialog's platform
/// behaviour. Its owner checks after this frame, when the builder has run.
class _DialogRouteObservation extends StatefulWidget {
  const _DialogRouteObservation({required this.onRouteChanged, required this.child});
  final void Function(ModalRoute<Object?> route, Route<dynamic>? nextRoute) onRouteChanged;
  final Widget child;

  @override
  State<_DialogRouteObservation> createState() => _DialogRouteObservationState();
}

class _DialogRouteObservationState extends State<_DialogRouteObservation> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of<Object?>(context);
    if (route != null) {
      widget.onRouteChanged(route, null);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
