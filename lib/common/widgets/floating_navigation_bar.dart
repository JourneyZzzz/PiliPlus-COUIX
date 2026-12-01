import 'dart:math' as math;

import 'package:PiliPlus/common/widgets/liquid_glass.dart';
import 'package:PiliPlus/utils/feed_back.dart' show enableFeedback;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

class FloatingNavigationDestination {
  const FloatingNavigationDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final Widget icon;
  final Widget selectedIcon;
}

class FloatingNavigationBar extends StatefulWidget {
  const FloatingNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(destinations.length >= 2),
       assert(selectedIndex >= 0 && selectedIndex < destinations.length);

  final List<FloatingNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  State<FloatingNavigationBar> createState() => _FloatingNavigationBarState();
}

class _FloatingNavigationBarState extends State<FloatingNavigationBar> {
  double? _drag;
  int? _pressed;
  int? _lastHapticIndex;

  void _triggerSelectionHaptic() {
    if (enableFeedback) {
      HapticFeedback.selectionClick();
    }
  }

  void _clearTouch() {
    if (_drag == null && _pressed == null && _lastHapticIndex == null) return;
    setState(() {
      _drag = null;
      _pressed = null;
      _lastHapticIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    final dark = scheme.brightness == Brightness.dark;
    final safe = MediaQuery.viewPaddingOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final count = widget.destinations.length;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const radius = BorderRadius.all(Radius.circular(32));
    final maxWidth = math.max(160.0, screenWidth - safe.left - safe.right - 24);
    final barWidth = math.min(68.0 * count + 16, maxWidth);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        safe.left + 12,
        0,
        safe.right + 12,
        safe.bottom + 8,
      ),
      child: Align(
        heightFactor: 1,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: barWidth,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? .36 : .10),
                blurRadius: 18,
                spreadRadius: -4,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: LiquidGlass(
            capsule: true,
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: LayoutBuilder(builder: (context, bounds) {
                  if (bounds.maxWidth <= 0) return const SizedBox.shrink();
                  final cell = bounds.maxWidth / count;
                  double position(double x) {
                    final local = rtl ? bounds.maxWidth - x : x;
                    return (local / cell - .5).clamp(0.0, count - 1.0).toDouble();
                  }
                  final index = (_drag ?? widget.selectedIndex.toDouble())
                      .clamp(0.0, count - 1.0)
                      .toDouble();
                  final active = index.round();
                  return GestureDetector(
                    excludeFromSemantics: true,
                    onHorizontalDragStart: (d) {
                      final pos = position(d.localPosition.dx);
                      final rounded = pos.round();
                      _lastHapticIndex = rounded;
                      setState(() {
                        _drag = pos;
                        _pressed = null;
                      });
                    },
                    onHorizontalDragUpdate: (d) {
                      final pos = position(d.localPosition.dx);
                      final rounded = pos.round();
                      if (rounded != _lastHapticIndex) {
                        _lastHapticIndex = rounded;
                        _triggerSelectionHaptic();
                      }
                      setState(() {
                        _drag = pos;
                      });
                    },
                    onHorizontalDragCancel: _clearTouch,
                    onHorizontalDragEnd: (_) {
                      final target = _drag?.round();
                      _clearTouch();
                      if (target != null && target != widget.selectedIndex) {
                        widget.onDestinationSelected(target);
                      }
                    },
                    child: Stack(fit: StackFit.expand, children: [
                      _FluidIndicator(
                        index: index,
                        cell: cell,
                        count: count,
                        dragging: _drag != null,
                        pressed: _pressed == active,
                        reduced: reduced,
                      ),
                      Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (int i = 0; i < count; i++)
                          Expanded(
                            child: _destination(context, i, i == active, reduced),
                          ),
                      ]),
                    ]),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(BuildContext context, int i, bool active, bool reduced) {
    final item = widget.destinations[i];
    final theme = Theme.of(context);
    final color = active
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final isPressed = _pressed == i;
    return Semantics(
      button: true,
      selected: widget.selectedIndex == i,
      label: item.label,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onHighlightChanged: (pressed) {
          if (pressed || _pressed == i) {
            setState(() => _pressed = pressed ? i : null);
          }
        },
        onTap: () {
          _triggerSelectionHaptic();
          widget.onDestinationSelected(i);
        },
        child: AnimatedScale(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          scale: isPressed && !reduced ? 0.93 : 1.0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                scale: active && !reduced ? 1.08 : 1.0,
                child: IconTheme(
                  data: IconThemeData(size: 24, color: color),
                  child: active ? item.selectedIcon : item.icon,
                ),
              ),
              const SizedBox(height: 2),
              ExcludeSemantics(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.25,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      height: 1.15,
                      color: color,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FluidIndicator extends StatelessWidget {
  const _FluidIndicator({
    required this.index,
    required this.cell,
    required this.count,
    required this.dragging,
    required this.pressed,
    required this.reduced,
  });
  final double index;
  final double cell;
  final int count;
  final bool dragging;
  final bool pressed;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.of(context);
    final dark = colors.brightness == Brightness.dark;
    // The leading edge follows touch. The trailing edge catches up independently.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: index),
      duration: dragging || reduced
          ? Duration.zero
          : const Duration(milliseconds: 290),
      curve: Curves.easeOutBack,
      builder: (context, lead, _) => TweenAnimationBuilder<double>(
        tween: Tween<double>(end: index),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        builder: (context, tail, _) {
          final lag = reduced ? 0.0 : (tail - lead).clamp(-.42, .42);
          final stretch = lag.abs();
          final width = cell * (1 + stretch);
          final start = ((lead + (lag < 0 ? lag : 0)) * cell)
              .clamp(-4.0, count * cell - width + 4);
          final inset = 2.0 + stretch * 8;
          return Stack(children: [
            Positioned.directional(
              textDirection: Directionality.of(context),
              start: start.toDouble(),
              width: width,
              top: inset,
              bottom: inset,
              child: AnimatedScale(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 110),
                scale: pressed && !reduced ? .95 : 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: dark
                          ? [
                              Colors.white.withValues(alpha: .28),
                              Colors.white.withValues(alpha: .10),
                              Colors.white.withValues(alpha: .20),
                            ]
                          : [
                              Colors.white.withValues(alpha: .92),
                              Colors.white.withValues(alpha: .66),
                              Colors.white.withValues(alpha: .82),
                            ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: dark ? .30 : .85),
                      width: .8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: dark ? .24 : .06),
                        blurRadius: 8,
                        spreadRadius: -2,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    borderRadius: const BorderRadius.all(Radius.circular(32)),
                  ),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
