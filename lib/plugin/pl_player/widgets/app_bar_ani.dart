import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:material_ui/material_ui.dart';

class AppBarAni extends StatelessWidget {
  const AppBarAni({
    super.key,
    required this.child,
    required this.controller,
    required this.isTop,
    required this.isFullScreen,
    required this.removeSafeArea,
  });

  final Widget child;
  final AnimationController controller;
  final bool isTop;
  final bool isFullScreen;
  final bool removeSafeArea;

  static final _topPos = Tween<Offset>(
    begin: const Offset(0.0, -0.85),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static const _topDecoration = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0.0, 0.52, 1.0],
    colors: <Color>[
      Colors.transparent,
      Color(0x4D000000),
      Color(0xCC000000),
    ],
  );

  static final _bottomPos = Tween<Offset>(
    begin: const Offset(0, 0.85),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static const _bottomDecoration = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.48, 1.0],
    colors: <Color>[
      Colors.transparent,
      Color(0x4D000000),
      Color(0xCC000000),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: controller.drive(isTop ? _topPos : _bottomPos),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: isTop ? _topDecoration : _bottomDecoration,
          ),
          child: removeSafeArea
              ? child
              : ViewSafeArea(
                  left: isFullScreen,
                  right: isFullScreen,
                  child: child,
                ),
        ),
      ),
    );
  }
}
