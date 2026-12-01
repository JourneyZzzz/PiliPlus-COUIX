import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart' show RawMagnifier;
import 'package:material_ui/material_ui.dart';

class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.capsule = false,
    this.borderRadius = 32,
    this.refract = true,
  });

  final Widget child;
  final bool capsule;
  final double borderRadius;
  final bool refract;

  @override
  Widget build(BuildContext context) {
    final dark = ColorScheme.of(context).brightness == Brightness.dark;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final headerTint = dark ? const Color(0xff0C0C0E) : const Color(0xffF6F7F9);
    final capsuleTint = dark ? const Color(0xff1A1A20) : Colors.white;
    if (!capsule) {
      return Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: -_HeaderFrost.bleed,
            child: IgnorePointer(
              child: _HeaderFrost(
                tint: headerTint,
                dark: dark,
                reduced: reduced,
              ),
            ),
          ),
          child,
        ],
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(builder: (context, bounds) {
                final useLens = refract && !reduced && bounds.maxWidth > 0 && bounds.maxHeight > 0;
                final width = math.min(bounds.maxHeight / 2, bounds.maxWidth / 2);
                final size = Size(width, bounds.maxHeight);
                // Subtle edge lens refraction at the rounded caps while keeping
                // the central reading area distortion-free.
                const zoom = 1.10;
                final anchor = width / 2 * (1 - 1 / zoom);
                return Stack(children: [
                  if (useLens)
                    for (final left in [true, false])
                      Positioned(
                        top: 0,
                        left: left ? 0 : null,
                        right: left ? null : 0,
                        child: RawMagnifier(
                          size: size,
                          magnificationScale: zoom,
                          focalPointOffset: Offset(left ? anchor : -anchor, 0),
                        ),
                      ),
                  Positioned.fill(
                    child: reduced
                        ? _capsuleSurface(capsuleTint, dark, reduced: true)
                        : BackdropFilter(
                            filter: _capsuleBlur,
                            child: _capsuleSurface(capsuleTint, dark, reduced: false),
                          ),
                  ),
                ]);
              }),
            ),
          ),
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CapsuleHighlight(dark, borderRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _capsuleSurface(Color tint, bool dark, {required bool reduced}) {
    final boost = reduced ? .22 : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: ((dark ? .62 : .68) + boost).clamp(0.0, 1.0)),
            tint.withValues(alpha: ((dark ? .44 : .48) + boost).clamp(0.0, 1.0)),
            tint.withValues(alpha: ((dark ? .56 : .60) + boost).clamp(0.0, 1.0)),
          ],
        ),
      ),
    );
  }

  static final _capsuleBlur = ImageFilter.blur(sigmaX: 10, sigmaY: 10);
}

class _HeaderFrost extends StatelessWidget {
  const _HeaderFrost({
    required this.tint,
    required this.dark,
    required this.reduced,
  });
  final Color tint;
  final bool dark;
  final bool reduced;

  static const bleed = 12.0;
  // 4 stepped blur bands replace 13 stacked BackdropFilters to cut GPU backdrop
  // passes by ~70% while preserving a smooth progressive frost transition.
  static const _stops = [0.0, 0.34, 0.66, 0.88, 1.0];
  static final _filters = [
    12.0, 7.2, 3.6, 1.2,
  ].map((s) => ImageFilter.blur(sigmaX: s, sigmaY: s)).toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final density = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, bounds) {
      final height = bounds.maxHeight;
      if (height <= bleed) return const SizedBox.shrink();
      final body = height - bleed;
      final edge = body / height;
      double boundary(int i) {
        if (i == _stops.length - 1) return height;
        final y = height * _stops[i];
        return (y * density).round() / density;
      }
      return Stack(children: [
        if (!reduced)
          for (var i = 0; i < _filters.length; i++)
            Positioned(
              left: 0,
              right: 0,
              top: boundary(i),
              height: boundary(i + 1) - boundary(i),
              child: ClipRect(
                child: BackdropFilter(
                  filter: _filters[i],
                  child: const SizedBox.expand(),
                ),
              ),
            ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, edge * .55, edge, 1],
                colors: [
                  tint.withValues(alpha: reduced ? .96 : (dark ? .84 : .86)),
                  tint.withValues(alpha: reduced ? .88 : (dark ? .68 : .70)),
                  tint.withValues(alpha: reduced ? .52 : (dark ? .36 : .36)),
                  tint.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ]);
    });
  }
}

class _CapsuleHighlight extends CustomPainter {
  const _CapsuleHighlight(this.dark, this.radius);
  final bool dark;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = (Offset.zero & size).deflate(.5);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0, .45, 1],
        colors: [
          Colors.white.withValues(alpha: dark ? .46 : .92),
          Colors.white.withValues(alpha: dark ? .08 : .18),
          Colors.white.withValues(alpha: dark ? .26 : .68),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, rimPaint);

    // Subtle dark outer hairline in light mode keeps the glass capsule crisp
    // over bright white surfaces.
    if (!dark) {
      final outerPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .5
        ..color = Colors.black.withValues(alpha: .06);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
        outerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_CapsuleHighlight old) =>
      old.dark != dark || old.radius != radius;
}
