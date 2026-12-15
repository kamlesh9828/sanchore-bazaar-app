import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Aurora-inspired animated Sanchore Bazaar login header.
/// Visual-only: authentication and navigation remain in LoginScreen.
class CinematicLoginScene extends StatefulWidget {
  final bool passwordActive;
  final bool success;
  const CinematicLoginScene({
    super.key,
    this.passwordActive = false,
    this.success = false,
  });

  @override
  State<CinematicLoginScene> createState() => _CinematicLoginSceneState();
}

class _CinematicLoginSceneState extends State<CinematicLoginScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 13),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: SizedBox(
        height: wide ? 238 : 190,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => CustomPaint(
            painter: _AuroraBazaarPainter(
              progress: _motion.value,
              passwordActive: widget.passwordActive,
              success: widget.success,
            ),
          ),
        ),
      ),
    );
  }
}

class _AuroraBazaarPainter extends CustomPainter {
  final double progress;
  final bool passwordActive;
  final bool success;

  const _AuroraBazaarPainter({
    required this.progress,
    required this.passwordActive,
    required this.success,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bounds = Offset.zero & size;

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF07182D),
            Color(0xFF103B4A),
            Color(0xFF14594F),
          ],
        ).createShader(bounds),
    );

    // Fine star field.
    final stars = <Offset>[
      Offset(w * .09, h * .19),
      Offset(w * .18, h * .38),
      Offset(w * .31, h * .14),
      Offset(w * .43, h * .29),
      Offset(w * .59, h * .12),
      Offset(w * .73, h * .31),
      Offset(w * .86, h * .16),
      Offset(w * .94, h * .42),
    ];
    for (var i = 0; i < stars.length; i++) {
      final pulse = .45 + .45 * math.sin(progress * math.pi * 2 + i);
      canvas.drawCircle(
        stars[i],
        i.isEven ? 1.5 : 1,
        Paint()..color = Colors.white.withValues(alpha: pulse.clamp(.15, .9)),
      );
    }

    // Moving aurora ribbons with soft blurred edges.
    _drawAurora(canvas, w, h, progress, -0.18, const [
      Color(0x0019C5A0),
      Color(0xCC28D6AE),
      Color(0xAA79E8C8),
      Color(0x995C83EF),
      Color(0x001B7CA6),
    ], 0);
    _drawAurora(canvas, w, h, progress, 0.13, const [
      Color(0x003B8DE2),
      Color(0xAA478EE8),
      Color(0xAA9CE9C5),
      Color(0xAA17B99D),
      Color(0x0016A88F),
    ], 1);
    _drawAurora(canvas, w, h, progress, -0.34, const [
      Color(0x00D2B5FF),
      Color(0x88C8B5FF),
      Color(0x8856DCC5),
      Color(0x0056DCC5),
    ], 2);

    // Warm glowing horizon/orb.
    final orb = Offset(w * .82, h * .34);
    canvas.drawCircle(
      orb,
      math.min(w * .18, 75),
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE6B7).withValues(alpha: .65),
            const Color(0xFFF2A66E).withValues(alpha: .23),
            const Color(0xFF9A73B8).withValues(alpha: .02),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: orb, radius: math.min(w * .18, 75))),
    );

    // Quiet Sanchore town silhouette at the bottom of the scene.
    final groundY = h * .82;
    final buildingPaint = Paint()..color = const Color(0xFF071D2A).withValues(alpha: .58);
    for (var i = 0; i < 11; i++) {
      final bw = w / 13;
      final bh = h * (.12 + ((i * 7) % 5) * .025);
      final x = i * (w / 11) - 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, groundY - bh, bw, bh + 12),
          const Radius.circular(2),
        ),
        buildingPaint,
      );
      for (var row = 0; row < 2; row++) {
        canvas.drawRect(
          Rect.fromLTWH(x + bw * .3, groundY - bh + 8 + row * 10, 3, 4),
          Paint()..color = const Color(0xFFFFD78A).withValues(alpha: .55),
        );
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(0, groundY + 8, w, h - groundY),
      Paint()..color = const Color(0xFF061724).withValues(alpha: .68),
    );

    // Brand lockup.
    final centerY = h * .48;
    final seal = Offset(w * .5, centerY);
    canvas.drawCircle(
      seal,
      22,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFE9B8), Color(0xFFE9A94F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: seal, radius: 22)),
    );
    final bag = TextPainter(
      text: const TextSpan(text: '🛍️', style: TextStyle(fontSize: 22)),
      textDirection: TextDirection.ltr,
    )..layout();
    bag.paint(canvas, seal - Offset(bag.width / 2, bag.height / 2));

    final title = TextPainter(
      text: const TextSpan(
        text: 'SANCHORE BAZAAR',
        style: TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.05,
          shadows: [Shadow(color: Colors.black87, blurRadius: 9)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w - 24);
    title.paint(canvas, Offset((w - title.width) / 2, centerY + 29));

    final tagline = TextPainter(
      text: const TextSpan(
        text: 'APNA BAZAAR  •  APNI PEHCHAAN',
        style: TextStyle(
          color: Color(0xFFE5FFF5),
          fontSize: 8,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w - 20);
    tagline.paint(canvas, Offset((w - tagline.width) / 2, centerY + 54));

    if (passwordActive || success) {
      final glow = Offset(w * .91, h * .18);
      canvas.drawCircle(
        glow,
        success ? 11 : 6,
        Paint()
          ..color = success ? const Color(0xFF27D69A) : const Color(0xFFFFD78A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
      if (success) {
        final check = Path()
          ..moveTo(glow.dx - 5, glow.dy)
          ..lineTo(glow.dx - 1, glow.dy + 4)
          ..lineTo(glow.dx + 6, glow.dy - 5);
        canvas.drawPath(
          check,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _drawAurora(
    Canvas canvas,
    double w,
    double h,
    double progress,
    double tilt,
    List<Color> colors,
    int layer,
  ) {
    final shift = math.sin(progress * math.pi * 2 + layer * 1.7) * w * .07;
    final path = Path()
      ..moveTo(-w * .2 + shift, h * (.27 + tilt))
      ..cubicTo(
        w * .18 + shift,
        h * (.02 + tilt),
        w * .48 - shift,
        h * (.58 + tilt),
        w * .72 + shift,
        h * (.22 + tilt),
      )
      ..cubicTo(
        w * .91 + shift,
        h * (.02 + tilt),
        w * 1.08,
        h * (.43 + tilt),
        w * 1.2,
        h * (.19 + tilt),
      )
      ..lineTo(w * 1.2, h * (.48 + tilt))
      ..cubicTo(
        w * .9,
        h * (.7 + tilt),
        w * .45,
        h * (.38 + tilt),
        -w * .2 + shift,
        h * (.55 + tilt),
      )
      ..close();

    final rect = Rect.fromLTWH(-w * .1, h * (.02 + tilt), w * 1.2, h * .72);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: colors,
        ).createShader(rect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 19)
        ..blendMode = BlendMode.screen,
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraBazaarPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.passwordActive != passwordActive ||
      oldDelegate.success != success;
}
