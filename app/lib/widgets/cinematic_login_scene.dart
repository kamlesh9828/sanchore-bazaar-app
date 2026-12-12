import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A lightweight, dependency-free animated login scene. The character reacts to
/// password focus and successful authentication without touching auth state.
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
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.sizeOf(context).width >= 700;
    return ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: SizedBox(
          height: isWideScreen ? 250 : 190,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _LoginScenePainter(
                progress: _controller.value,
                passwordActive: widget.passwordActive,
                success: widget.success,
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 0, 12),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Text(
                      widget.success
                          ? 'स्वागत है! आपका बाज़ार तैयार है।'
                          : widget.passwordActive
                              ? 'लगभग हो गया… सुरक्षित लॉगिन करें।'
                              : 'आपका अपना बाज़ार, आपका स्वागत है।',
                      key: ValueKey('${widget.success}-${widget.passwordActive}'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  }
}

class _LoginScenePainter extends CustomPainter {
  final double progress;
  final bool passwordActive;
  final bool success;

  const _LoginScenePainter({
    required this.progress,
    required this.passwordActive,
    required this.success,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = progress;
    final walk = Curves.easeInOutCubic.transform(((t - .04) / .43).clamp(0.0, 1.0).toDouble());
    final personX = w * (.13 + .29 * walk);
    final floorY = h * .84;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101A35), Color(0xFF263A60), Color(0xFF35445C)],
        ).createShader(Offset.zero & size),
    );

    // Soft window and distant city lights.
    final window = Rect.fromLTWH(w * .69, h * .13, w * .22, h * .48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(window, const Radius.circular(9)),
      Paint()..color = const Color(0xFF172B4A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(window.deflate(4), const Radius.circular(6)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF344E76), Color(0xFF172641)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(window),
    );
    for (var i = 0; i < 7; i++) {
      final dx = window.left + 12 + (i * 17.0) % (window.width - 18);
      final dy = window.top + 20 + (i * 23.0) % (window.height - 35);
      canvas.drawCircle(Offset(dx, dy), 1.5, Paint()..color = const Color(0xFFFFDFA0).withOpacity(.65));
    }
    canvas.drawLine(Offset(window.center.dx, window.top), Offset(window.center.dx, window.bottom), Paint()..color = const Color(0xFF8FA5C2).withOpacity(.45)..strokeWidth = 2);
    canvas.drawLine(Offset(window.left, window.center.dy), Offset(window.right, window.center.dy), Paint()..color = const Color(0xFF8FA5C2).withOpacity(.45)..strokeWidth = 2);

    // Perspective floor.
    final floor = Path()
      ..moveTo(0, floorY - 5)
      ..lineTo(w, floorY - 5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(floor, Paint()..color = const Color(0xFF1B2940));
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(Offset(w * i / 5, floorY), Offset(w * (.5 + (i - 2.5) * .35), h), Paint()..color = const Color(0xFF71819A).withOpacity(.12)..strokeWidth = 1);
    }

    // Two warm pendant lamps with animated pools of light.
    _drawLamp(canvas, Offset(w * .16, 0), h * .29, .75 + .25 * math.sin(t * math.pi * 2));
    _drawLamp(canvas, Offset(w * .88, 0), h * .35, .72 + .28 * math.sin(t * math.pi * 2 + 1.4));

    // Character shadow and the arriving young man.
    canvas.drawOval(Rect.fromCenter(center: Offset(personX + 5, floorY + 3), width: 62, height: 10), Paint()..color = Colors.black.withOpacity(.28)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    final legSwing = (1 - walk) * math.sin(t * math.pi * 9) * 7;
    final bodyTop = floorY - 62;
    final skin = Paint()..color = const Color(0xFFE8B58E);
    final shirt = Paint()..color = const Color(0xFFFFB347);
    final dark = Paint()..color = const Color(0xFF172238);

    // Legs.
    final legPaint = Paint()..color = const Color(0xFF25344D)..strokeWidth = 8..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(personX - 7, floorY - 24), Offset(personX - 11 + legSwing, floorY - 2), legPaint);
    canvas.drawLine(Offset(personX + 7, floorY - 24), Offset(personX + 12 - legSwing, floorY - 2), legPaint);
    canvas.drawLine(Offset(personX - 11 + legSwing, floorY - 2), Offset(personX - 1 + legSwing, floorY - 2), Paint()..color = const Color(0xFF101A2B)..strokeWidth = 6..strokeCap = StrokeCap.round);
    canvas.drawLine(Offset(personX + 12 - legSwing, floorY - 2), Offset(personX + 22 - legSwing, floorY - 2), Paint()..color = const Color(0xFF101A2B)..strokeWidth = 6..strokeCap = StrokeCap.round);

    // Body, neck and head.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(personX, bodyTop + 22), width: 29, height: 39), const Radius.circular(10)), shirt);
    canvas.drawRect(Rect.fromLTWH(personX - 4, bodyTop - 2, 8, 9), skin);
    canvas.drawCircle(Offset(personX, bodyTop - 12), 13, skin);
    final hair = Path()
      ..moveTo(personX - 13, bodyTop - 12)
      ..quadraticBezierTo(personX - 11, bodyTop - 31, personX + 3, bodyTop - 26)
      ..quadraticBezierTo(personX + 16, bodyTop - 24, personX + 13, bodyTop - 8)
      ..quadraticBezierTo(personX + 2, bodyTop - 17, personX - 13, bodyTop - 12)
      ..close();
    canvas.drawPath(hair, dark);

    // Eyes glance toward the login form while password is entered.
    final eyeY = bodyTop - 12;
    canvas.drawOval(Rect.fromCenter(center: Offset(personX - 5, eyeY), width: 5.5, height: 3.5), Paint()..color = const Color(0xFFFFF4E7));
    canvas.drawOval(Rect.fromCenter(center: Offset(personX + 4, eyeY), width: 5.5, height: 3.5), Paint()..color = const Color(0xFFFFF4E7));
    final glance = passwordActive ? 1.2 : 0.0;
    canvas.drawCircle(Offset(personX - 5 + glance, eyeY + .2), 1.5, Paint()..color = const Color(0xFF263047));
    canvas.drawCircle(Offset(personX + 4 + glance, eyeY + .2), 1.5, Paint()..color = const Color(0xFF263047));
    canvas.drawLine(Offset(personX - 2, bodyTop - 3), Offset(personX + 3, bodyTop - 3), Paint()..color = const Color(0xFF9D5B50)..strokeWidth = 1.2..strokeCap = StrokeCap.round);

    // Arms: one swings during arrival, then reaches toward the bag.
    final armPaint = Paint()..color = const Color(0xFFE8B58E)..strokeWidth = 6..strokeCap = StrokeCap.round;
    final reach = Curves.easeInOut.transform(((t - .52) / .22).clamp(0.0, 1.0).toDouble());
    canvas.drawLine(Offset(personX - 12, bodyTop + 10), Offset(personX - 20, bodyTop + 26 + legSwing * .25), armPaint);
    final handEnd = success
        ? Offset(personX + 28, bodyTop - 7)
        : Offset(personX + 17 + reach * 18, bodyTop + 27 + reach * 10);
    canvas.drawLine(Offset(personX + 12, bodyTop + 10), handEnd, armPaint);

    // Backpack rides on his back while walking, then drops beside him and opens.
    final carriedAlpha = (1 - walk).clamp(0.0, 1.0).toDouble();
    final bagX = personX + 34;
    final bagY = floorY - 22;
    if (carriedAlpha > .01) {
      final carried = Offset(personX - 17, bodyTop + 21);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: carried, width: 22, height: 30), const Radius.circular(7)),
        Paint()..color = const Color(0xFF0F6C66).withOpacity(carriedAlpha),
      );
      canvas.drawLine(Offset(personX - 8, bodyTop + 8), Offset(personX - 5, bodyTop + 30), Paint()..color = const Color(0xFF55C8B8).withOpacity(carriedAlpha)..strokeWidth = 3);
    }
    final placedAlpha = walk;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bagX, bagY), width: 26, height: 36), const Radius.circular(8)),
      Paint()..color = const Color(0xFF0F6C66).withOpacity(placedAlpha),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bagX, bagY + 2), width: 17, height: 13), const Radius.circular(5)),
      Paint()..color = const Color(0xFF2BA69A).withOpacity(placedAlpha),
    );
    final open = Curves.easeOutBack.transform(((t - .72) / .18).clamp(0.0, 1.0).toDouble());
    canvas.save();
    canvas.translate(bagX - 10, bagY - 17);
    canvas.rotate(-open * .9);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, -5, 20, 10), const Radius.circular(4)), Paint()..color = const Color(0xFF42C7B5).withOpacity(placedAlpha));
    canvas.restore();

    if (success) {
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final r = 18 + 5 * math.sin(t * math.pi * 2 + i);
        final p = Offset(personX + math.cos(a) * r, bodyTop - 14 + math.sin(a) * r);
        canvas.drawCircle(p, 2.2, Paint()..color = i.isEven ? const Color(0xFFFFD166) : const Color(0xFF72E6CE));
      }
      canvas.drawArc(Rect.fromCenter(center: Offset(personX, bodyTop + 17), width: 42, height: 38), math.pi, math.pi, false, Paint()..color = const Color(0xFFE8B58E)..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round);
    }
  }

  void _drawLamp(Canvas canvas, Offset top, double length, double glow) {
    final x = top.dx;
    canvas.drawLine(Offset(x, 0), Offset(x, length * .55), Paint()..color = const Color(0xFF7D8CA8)..strokeWidth = 2);
    final center = Offset(x, length * .62);
    canvas.drawCircle(center, 22 * glow, Paint()..color = const Color(0xFFFFC66D).withOpacity(.10)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
    canvas.drawCircle(center, 8, Paint()..color = const Color(0xFFFFD58C).withOpacity(.85));
    final shade = Path()
      ..moveTo(x - 17, length * .54)
      ..quadraticBezierTo(x - 13, length * .76, x, length * .77)
      ..quadraticBezierTo(x + 13, length * .76, x + 17, length * .54)
      ..close();
    canvas.drawPath(shade, Paint()..color = const Color(0xFF34435D));
    canvas.drawCircle(Offset(x, length * .81), 2, Paint()..color = const Color(0xFFFFE2A8));
  }

  @override
  bool shouldRepaint(covariant _LoginScenePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.passwordActive != passwordActive ||
      oldDelegate.success != success;
}
