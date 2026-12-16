import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated desk lamp scene inspired by the supplied login animation video.
/// No character image is used. Authentication logic stays in the calling screens.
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
    _motion = AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.compact ? const Size(118, 142) : const Size(double.infinity, 230);
    return SizedBox(
      width: size.width,
      height: size.height,
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, _) => CustomPaint(
          painter: _DeskLampPainter(
            progress: _motion.value,
            passwordActive: widget.passwordActive,
            success: widget.success,
          ),
        ),
      ),
    );
  }
}

class _DeskLampPainter extends CustomPainter {
  final double progress;
  final bool passwordActive;
  final bool success;
  const _DeskLampPainter({required this.progress, required this.passwordActive, required this.success});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bounds = Offset.zero & size;
    final phase = math.sin(progress * math.pi * 2);
    final warm = Color.lerp(const Color(0xFFB7833C), const Color(0xFFE8C27B), (phase + 1) / 2)!;
    canvas.drawRect(bounds, Paint()..shader = const RadialGradient(
      center: Alignment(-.25, -.15),
      radius: 1.15,
      colors: [Color(0x332F654B), Color(0x11131F1B), Color(0x000B1110)],
    ).createShader(bounds));

    final lampScale = math.min(w / 220, h / 285);
    canvas.save();
    canvas.translate((w - 220 * lampScale) / 2, (h - 285 * lampScale) / 2 + phase * 2);
    canvas.scale(lampScale);

    // Warm moving pool of light from the shade.
    final halo = Rect.fromCircle(center: const Offset(122, 102), radius: 120);
    canvas.drawCircle(const Offset(122, 102), 120, Paint()
      ..shader = RadialGradient(colors: [warm.withValues(alpha: .24 + (phase + 1) * .06), warm.withValues(alpha: .05), Colors.transparent])
          .createShader(halo));
    final beam = Path()
      ..moveTo(70, 70)..lineTo(178, 70)..lineTo(218, 238)..lineTo(18, 238)..close();
    canvas.drawPath(beam, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [warm.withValues(alpha: .16), warm.withValues(alpha: .015), Colors.transparent],
    ).createShader(const Rect.fromLTWH(18, 70, 200, 168)));

    // Lamp shade.
    final shade = Path()
      ..moveTo(63, 64)..quadraticBezierTo(66, 16, 112, 18)
      ..quadraticBezierTo(158, 16, 163, 64)
      ..quadraticBezierTo(115, 82, 63, 64)..close();
    canvas.drawPath(shade, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF626763), Color(0xFF242C2A), Color(0xFF101716)],
    ).createShader(const Rect.fromLTWH(63, 18, 100, 64)));
    canvas.drawPath(shade, Paint()..color = warm.withValues(alpha: .72)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawLine(const Offset(75, 64), const Offset(152, 64), Paint()..color = warm..strokeWidth = 3..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    // Hinged arm and stand.
    final metal = Paint()..shader = const LinearGradient(colors: [Color(0xFF343B38), Color(0xFFD4B16D), Color(0xFF424944)]).createShader(const Rect.fromLTWH(0, 0, 180, 240));
    canvas.drawLine(const Offset(114, 75), const Offset(126, 132), metal..strokeWidth = 6..strokeCap = StrokeCap.round);
    canvas.drawCircle(const Offset(126, 132), 8, Paint()..color = warm);
    canvas.drawCircle(const Offset(126, 132), 4, Paint()..color = const Color(0xFF303936));
    canvas.drawLine(const Offset(126, 132), const Offset(73, 213), metal..strokeWidth = 6..strokeCap = StrokeCap.round);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(32, 216, 100, 14), const Radius.circular(9)),
      Paint()..shader = const LinearGradient(colors: [Color(0xFF4E5751), Color(0xFF171D1A)]).createShader(const Rect.fromLTWH(32,216,100,14)));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(32, 216, 100, 14), const Radius.circular(9)),
      Paint()..color = warm.withValues(alpha: .6)..style = PaintingStyle.stroke..strokeWidth = 1);
    canvas.drawOval(const Rect.fromLTWH(15, 228, 135, 9), Paint()..color = Colors.black.withValues(alpha: .38)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.restore();

    if (passwordActive || success) {
      final dot = Paint()..color = success ? const Color(0xFF5EE6A8) : warm
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(Offset(w * .86, h * .12), 6, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _DeskLampPainter old) =>
      old.progress != progress || old.passwordActive != passwordActive || old.success != success;
}
