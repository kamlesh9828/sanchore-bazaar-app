import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated blue 3D-inspired Sanchore Bazaar character scene.
/// Purely visual: Firebase authentication remains in the calling screens.
class CinematicLoginScene extends StatefulWidget {
  final bool passwordActive;
  final bool success;
  final bool compact;
  const CinematicLoginScene({
    super.key,
    this.passwordActive = false,
    this.success = false,
    this.compact = false,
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
      duration: const Duration(seconds: 7),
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
    if (widget.compact) {
      return SizedBox(
        width: 132,
        height: 154,
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(0, math.sin(_motion.value * math.pi * 2) * 3),
                  child: Image.network(
                    'https://raw.githubusercontent.com/kamlesh9828/sanchore-bazaar/main/mascot.PNG',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    errorBuilder: (_, __, ___) => const Icon(Icons.storefront_rounded, size: 72, color: Color(0xFF087E58)),
                  ),
                ),
              ),
              Positioned(
                right: -2,
                top: 62,
                child: Transform.rotate(
                  angle: -.10 + math.sin(_motion.value * math.pi * 2) * .025,
                  child: const CustomPaint(
                    size: Size(76, 34),
                    painter: _PointingArmPainter(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: wide ? 310 : 225,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _CinematicBazaarPainter(
                    progress: _motion.value,
                    passwordActive: widget.passwordActive,
                    success: widget.success,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                bottom: -4,
                width: wide ? 235 : 175,
                height: wide ? 310 : 225,
                child: IgnorePointer(
                  child: Transform.translate(
                    offset: Offset(0, math.sin(_motion.value * math.pi * 2) * 3),
                    child: Image.network(
                      'https://raw.githubusercontent.com/kamlesh9828/sanchore-bazaar/main/mascot.PNG',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomLeft,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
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


/// Small foreground arm gesture that points from the mascot toward the form.
class _PointingArmPainter extends CustomPainter {
  const _PointingArmPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sleeve = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF168CFF), Color(0xFF06469E)],
      ).createShader(Offset.zero & size);
    final skin = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD7B8), Color(0xFFE39A78)],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 12, 35, 17),
        const Radius.circular(9),
      ),
      sleeve,
    );
    final hand = Path()
      ..moveTo(29, 14)
      ..lineTo(56, 14)
      ..lineTo(66, 9)
      ..quadraticBezierTo(72, 7, 73, 11)
      ..quadraticBezierTo(74, 15, 68, 17)
      ..lineTo(58, 22)
      ..lineTo(43, 25)
      ..lineTo(31, 25)
      ..close();
    canvas.drawPath(hand, skin);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(48, 21, 17, 8),
        const Radius.circular(5),
      ),
      skin,
    );
    final outline = Paint()
      ..color = const Color(0x66522D25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    canvas.drawPath(hand, outline);
  }

  @override
  bool shouldRepaint(covariant _PointingArmPainter oldDelegate) => false;
}

class _CinematicBazaarPainter extends CustomPainter {
  final double progress;
  final bool passwordActive;
  final bool success;

  const _CinematicBazaarPainter({
    required this.progress,
    required this.passwordActive,
    required this.success,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF06265F), Color(0xFF0756B8), Color(0xFF087FE0)],
        ).createShader(rect),
    );

    // Neon technology grid and soft light pools.
    final grid = Paint()
      ..color = const Color(0xFF78E6FF).withValues(alpha: .12)
      ..strokeWidth = .7;
    for (double x = 0; x < w; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (double y = 0; y < h; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    final glow = Offset(w * .32, h * .40);
    canvas.drawCircle(
      glow,
      h * .58,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFF45CFFF).withValues(alpha: .36),
          const Color(0xFF087EFF).withValues(alpha: .02),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(center: glow, radius: h * .58)),
    );

    // Animated circuit paths.
    final circuitPaint = Paint()
      ..color = const Color(0xFF69E9FF).withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final circuit = Path()
      ..moveTo(w * .48, h * .78)
      ..lineTo(w * .62, h * .78)
      ..lineTo(w * .69, h * .56)
      ..lineTo(w * .91, h * .56)
      ..moveTo(w * .56, h * .19)
      ..lineTo(w * .72, h * .19)
      ..lineTo(w * .81, h * .34)
      ..lineTo(w, h * .34);
    canvas.drawPath(circuit, circuitPaint);
    final pulseX = (progress * 1.35 % 1) * w;
    canvas.drawCircle(Offset(pulseX, h * .78), 3.2,
        Paint()..color = const Color(0xFFB9F8FF));

    // Floating shopping icons.
    _drawChip(canvas, Offset(w * .78, h * .72), '🛒', 25);
    _drawChip(canvas, Offset(w * .91, h * .20), '🏪', 23);
    _drawChip(canvas, Offset(w * .55, h * .31), '✦', 18);

    // The branded transparent PNG mascot is layered above this animated scene.

    // Brand logo at the top-left of the animated scene.
    final brandBox = RRect.fromRectAndRadius(
      const Rect.fromLTWH(12, 10, 27, 27), const Radius.circular(8));
    canvas.drawRRect(brandBox, Paint()..color = const Color(0xFFFF9B25));
    _drawText(canvas, 'S', const Offset(20, 11), size: 22,
        color: const Color(0xFF062B70), weight: FontWeight.w900);
    _drawText(canvas, 'Sanchore', const Offset(45, 10), size: 11,
        color: Colors.white, weight: FontWeight.w900);
    _drawText(canvas, 'Bazaar', const Offset(45, 22), size: 11,
        color: const Color(0xFFFFB13B), weight: FontWeight.w900);

    // Welcome message on the right.
    final titleX = w * .48;
    _drawText(canvas, 'Welcome to', Offset(titleX, h * .18),
        size: w < 390 ? 15 : 19, color: Colors.white, weight: FontWeight.w600);
    _drawText(canvas, 'Sanchore Bazaar', Offset(titleX, h * .31),
        size: w < 390 ? 17 : 23, color: const Color(0xFFFFB13B),
        weight: FontWeight.w900);
    _drawText(canvas, 'SHOP  •  SELL  •  CONNECT  •  GROW',
        Offset(titleX, h * .44), size: w < 390 ? 7 : 9,
        color: const Color(0xFFBCEEFF), weight: FontWeight.w700);

    if (passwordActive || success) {
      final center = Offset(w * .92, h * .10);
      canvas.drawCircle(
        center,
        success ? 13 : 8,
        Paint()
          ..color = success ? const Color(0xFF47F2B0) : const Color(0xFFFFB13B)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
      );
      if (success) {
        final check = Path()
          ..moveTo(center.dx - 5, center.dy)
          ..lineTo(center.dx - 1, center.dy + 4)
          ..lineTo(center.dx + 6, center.dy - 5);
        canvas.drawPath(check, Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round);
      }
    }
  }

  void _drawBoy(Canvas canvas, double w, double h, double progress) {
    final scale = math.min(h / 225, w / 500);
    canvas.save();
    canvas.translate(w * .035, h * .06);
    canvas.scale(scale);
    final shadow = Paint()..color = const Color(0xFF00143D).withValues(alpha: .35);
    canvas.drawOval(Rect.fromLTWH(8, 197, 132, 13), shadow);

    // Legs and blue hoodie.
    final jeans = Paint()
      ..shader = const LinearGradient(colors: [Color(0xFF164A9A), Color(0xFF3985D9)])
          .createShader(const Rect.fromLTWH(38, 150, 88, 62));
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(42, 150, 36, 57), const Radius.circular(13)), jeans);
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(82, 150, 36, 57), const Radius.circular(13)), jeans);
    final hoodie = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF168CFF), Color(0xFF0750B7), Color(0xFF06377F)],
      ).createShader(const Rect.fromLTWH(15, 85, 135, 105));
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 86, 130, 104), const Radius.circular(34)), hoodie);
    // Hood and drawstrings.
    canvas.drawArc(const Rect.fromLTWH(52, 76, 63, 53), math.pi, math.pi,
        false, Paint()..color = const Color(0xFF073D91)..style = PaintingStyle.stroke..strokeWidth = 10);
    final stringPaint = Paint()..color = const Color(0xFFFFD58A)..strokeWidth = 2.2;
    canvas.drawLine(const Offset(67, 119), const Offset(71, 145), stringPaint);
    canvas.drawLine(const Offset(94, 119), const Offset(91, 145), stringPaint);
    final badge = RRect.fromRectAndRadius(
        const Rect.fromLTWH(48, 137, 70, 43), const Radius.circular(9));
    canvas.drawRRect(badge, Paint()..color = const Color(0xFF052D70).withValues(alpha: .72));
    canvas.drawRRect(badge, Paint()
      ..color = const Color(0xFF8DEBFF).withValues(alpha: .8)
      ..style = PaintingStyle.stroke..strokeWidth = 1.2);
    _drawText(canvas, 'S', const Offset(78, 138), size: 18,
        color: const Color(0xFFFFB02E), weight: FontWeight.w900);
    _drawText(canvas, 'Sanchore', const Offset(54, 157), size: 9,
        color: Colors.white, weight: FontWeight.w900);
    _drawText(canvas, 'Bazaar', const Offset(68, 167), size: 9,
        color: const Color(0xFFFFB02E), weight: FontWeight.w900);

    // Arms pointing toward the form.
    final skin = Paint()..color = const Color(0xFFE8A17E);
    final sleeve = Paint()..color = const Color(0xFF0962C9);
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 103, 69, 22), const Radius.circular(12)), sleeve);
    canvas.save();
    canvas.translate(13, 113);
    canvas.rotate(.32);
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 76, 17), const Radius.circular(9)), skin);
    canvas.restore();
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(106, 103, 65, 18), const Radius.circular(10)), sleeve);
    canvas.save();
    canvas.translate(150, 105);
    canvas.rotate(-.22 + math.sin(progress * math.pi * 2) * .09);
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 45, 15), const Radius.circular(8)), skin);
    canvas.restore();

    // Neck, ears, face.
    canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(67, 65, 31, 28), const Radius.circular(9)), skin);
    canvas.drawCircle(const Offset(38, 53), 13, skin);
    canvas.drawCircle(const Offset(119, 53), 13, skin);
    final face = Paint()
      ..shader = const LinearGradient(colors: [Color(0xFFFFD7B8), Color(0xFFE89B78)])
          .createShader(const Rect.fromLTWH(34, 16, 90, 83));
    canvas.drawOval(const Rect.fromLTWH(34, 15, 90, 88), face);

    // Hair silhouette with swept-up spikes.
    final hair = Paint()..color = const Color(0xFF292333);
    final hairPath = Path()
      ..moveTo(30, 55)
      ..quadraticBezierTo(18, 8, 53, 14)
      ..lineTo(62, 0)
      ..lineTo(78, 12)
      ..lineTo(96, 2)
      ..lineTo(104, 19)
      ..quadraticBezierTo(132, 24, 124, 58)
      ..quadraticBezierTo(108, 38, 91, 40)
      ..quadraticBezierTo(64, 25, 30, 55)
      ..close();
    canvas.drawPath(hairPath, hair);
    // Eyes, brows, smile.
    final white = Paint()..color = Colors.white;
    canvas.drawOval(const Rect.fromLTWH(51, 51, 18, 22), white);
    canvas.drawOval(const Rect.fromLTWH(88, 51, 18, 22), white);
    final iris = Paint()..color = const Color(0xFF26324A);
    canvas.drawCircle(const Offset(61, 62), 5, iris);
    canvas.drawCircle(const Offset(98, 62), 5, iris);
    canvas.drawLine(const Offset(50, 47), const Offset(68, 45),
        Paint()..color = const Color(0xFF51372F)..strokeWidth = 4..strokeCap = StrokeCap.round);
    canvas.drawLine(const Offset(88, 45), const Offset(106, 47),
        Paint()..color = const Color(0xFF51372F)..strokeWidth = 4..strokeCap = StrokeCap.round);
    canvas.drawArc(const Rect.fromLTWH(62, 69, 33, 22), .12, math.pi - .25,
        false, Paint()..color = const Color(0xFF873E3B)..style = PaintingStyle.stroke..strokeWidth = 3);
    canvas.restore();
  }

  void _drawChip(Canvas canvas, Offset center, String label, double size) {
    final rect = Rect.fromCenter(center: center, width: size * 1.8, height: size * 1.55);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = const Color(0xFF65DFFF).withValues(alpha: .18));
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = const Color(0xFF9CEBFF).withValues(alpha: .75)
          ..style = PaintingStyle.stroke..strokeWidth = 1);
    _drawText(canvas, label, Offset(center.dx, center.dy - size * .38),
        size: size, color: Colors.white, weight: FontWeight.w700);
  }

  void _drawText(Canvas canvas, String value, Offset position, {
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w500,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: TextStyle(
        color: color, fontSize: size, fontWeight: weight,
        shadows: const [Shadow(color: Color(0x99001845), blurRadius: 7)],
      )),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 250);
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _CinematicBazaarPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.passwordActive != passwordActive ||
      oldDelegate.success != success;
}
