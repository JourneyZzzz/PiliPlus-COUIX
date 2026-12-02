import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.capsule = false,
    this.borderRadius = 32,
    this.refract = false,
  });

  final Widget child;
  final bool capsule;
  final double borderRadius;
  final bool refract;

  @override
  Widget build(BuildContext context) {
    final dark = ColorScheme.of(context).brightness == Brightness.dark;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final disableBlur = reduced || isTablet;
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
                disableBlur: disableBlur,
              ),
            ),
          ),
          child,
        ],
      );
    }
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: disableBlur
                    ? _capsuleSurface(capsuleTint, dark, solid: true)
                    : BackdropFilter(
                        filter: _capsuleBlur,
                        child: _capsuleSurface(capsuleTint, dark, solid: false),
                      ),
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
      ),
    );
  }

  static Widget _capsuleSurface(Color tint, bool dark, {required bool solid}) {
    final boost = solid ? .24 : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: ((dark ? .68 : .74) + boost).clamp(0.0, 1.0)),
            tint.withValues(alpha: ((dark ? .50 : .56) + boost).clamp(0.0, 1.0)),
            tint.withValues(alpha: ((dark ? .62 : .68) + boost).clamp(0.0, 1.0)),
          ],
        ),
      ),
    );
  }

  static final _capsuleBlur = ImageFilter.blur(sigmaX: 8, sigmaY: 8);
}

class _HeaderFrost extends StatelessWidget {
  const _HeaderFrost({
    required this.tint,
    required this.dark,
    required this.disableBlur,
  });
  final Color tint;
  final bool dark;
  final bool disableBlur;

  static const bleed = 12.0;
  static final _headerBlur = ImageFilter.blur(sigmaX: 8, sigmaY: 8);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, bounds) {
      final height = bounds.maxHeight;
      if (height <= bleed) return const SizedBox.shrink();
      final body = height - bleed;
      final edge = body / height;
      return Stack(children: [
        // Single-pass backdrop blur on phones; disabled on tablets/Pads
        // (shortestSide >= 600dp) to avoid 3K framebuffer readback jank.
        if (!disableBlur)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: body,
            child: ClipRect(
              child: BackdropFilter(
                filter: _headerBlur,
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
                stops: [0, edge * .6, edge, 1],
                colors: [
                  tint.withValues(alpha: disableBlur ? .98 : (dark ? .86 : .88)),
                  tint.withValues(alpha: disableBlur ? .94 : (dark ? .72 : .74)),
                  tint.withValues(alpha: disableBlur ? .70 : (dark ? .40 : .40)),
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
