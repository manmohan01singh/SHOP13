import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../theme/app_theme.dart';

/// Animated delivery scene: a rider on a scooter carrying your package
/// through a warm sunset street toward home. The rider's position is
/// driven by the order's real status; wheels spin, road dashes and
/// buildings parallax past, and the destination pin pulses.
///
/// Painted entirely with CustomPainter — light, no video asset needed,
/// and it loops smoothly like a living illustration.
class DeliveryAnimation extends StatefulWidget {
  const DeliveryAnimation({super.key, required this.status, this.height = 210});
  final OrderStatus status;
  final double height;

  double get _progress => switch (status) {
    OrderStatus.placed => 0.06,
    OrderStatus.confirmed => 0.16,
    OrderStatus.packing => 0.28,
    OrderStatus.readyToShip => 0.42,
    OrderStatus.shipped => 0.62,
    OrderStatus.outForDelivery => 0.85,
    OrderStatus.delivered => 1,
  };

  bool get _moving =>
      status == OrderStatus.shipped || status == OrderStatus.outForDelivery;

  @override
  State<DeliveryAnimation> createState() => _DeliveryAnimationState();
}

class _DeliveryAnimationState extends State<DeliveryAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = !reducedMotion(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget._progress),
        duration: animate ? const Duration(milliseconds: 1100) : Duration.zero,
        curve: AppMotion.easeInOut,
        builder: (context, progress, _) => AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size(double.infinity, widget.height),
            painter: _DeliveryPainter(
              progress: progress,
              phase: animate ? _controller.value : 0,
              moving: widget._moving && animate,
              delivered: widget.status == OrderStatus.delivered,
              status: widget.status,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryPainter extends CustomPainter {
  _DeliveryPainter({
    required this.progress,
    required this.phase,
    required this.moving,
    required this.delivered,
    required this.status,
  });

  final double progress; // 0..1 along the route
  final double phase; // 0..1 loop for wheels/road/clouds
  final bool moving;
  final bool delivered;
  final OrderStatus status;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final roadY = h * 0.78;

    // Sunset sky gradient
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE8E8E8), Color(0xFFDDDDDD), Color(0xFFF5F5F5)],
        ).createShader(Offset.zero & size),
    );

    // Sun with glow
    final sunCenter = Offset(w * 0.82, h * 0.24);
    canvas.drawCircle(
      sunCenter,
      52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFB6B6B6).withValues(alpha: 0.55),
            const Color(0xFFB6B6B6).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: 52)),
    );
    canvas.drawCircle(sunCenter, 24, Paint()..color = const Color(0xFFBFBFBF));

    // Clouds drifting
    final cloudPaint = Paint()..color = AppColors.white.withValues(alpha: 0.85);
    for (var i = 0; i < 3; i++) {
      final speed = moving ? phase : 0.0;
      var cx = ((i * 0.38 + 0.12 - speed * 0.08) % 1.15) * w;
      if (cx < -60) cx += w + 120;
      final cy = h * (0.14 + i * 0.1);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 74, height: 24),
        cloudPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + 24, cy - 8), width: 48, height: 22),
        cloudPaint,
      );
    }

    // Parallax buildings
    final buildingColors = [
      const Color(0xFFD3D3D3),
      const Color(0xFFC1C1C1),
      const Color(0xFFDCDCDC),
      const Color(0xFFB4B4B4),
    ];
    final scroll = moving ? phase * 90 : progress * 60;
    for (var i = 0; i < 9; i++) {
      final bw = 52.0 + (i % 3) * 16;
      final bh = h * (0.3 + ((i * 37) % 40) / 130);
      var bx = i * (w / 7.2) - (scroll % (w / 7.2));
      if (bx + bw < 0) bx += w + bw;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTRB(bx, roadY - bh, bx + bw, roadY),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = buildingColors[i % 4]);
      // Windows
      final windowPaint = Paint()
        ..color = AppColors.white.withValues(alpha: 0.75);
      for (var wy = roadY - bh + 12; wy < roadY - 14; wy += 20) {
        for (var wx = bx + 9; wx < bx + bw - 10; wx += 17) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(wx, wy, 8, 10),
              const Radius.circular(2),
            ),
            windowPaint,
          );
        }
      }
    }

    // Store (start) and home (destination)
    _drawStore(canvas, Offset(w * 0.07, roadY), h);
    _drawHome(canvas, Offset(w * 0.93, roadY), h, delivered);

    // Route dotted line
    // Progress colour: yellow in transit, yellow-green gradient
    // out for delivery, full green delivered (owner order).
    final progressColor = delivered
        ? const Color(0xFF2F9E44)
        : const Color(0xFFF2B705);
    final routePaint = Paint()
      ..color = progressColor.withValues(alpha: 0.5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var x = w * 0.1; x < w * 0.9; x += 18) {
      final done = x < w * (0.1 + 0.8 * progress);
      canvas.drawLine(
        Offset(x, roadY + 26),
        Offset(x + 9, roadY + 26),
        routePaint
          ..color = done
              ? (status == OrderStatus.outForDelivery
                    ? Color.lerp(
                        const Color(0xFFF2B705),
                        const Color(0xFF2F9E44),
                        ((x / w) - 0.1) / 0.8,
                      )!
                    : progressColor)
              : progressColor.withValues(alpha: 0.3),
      );
    }

    // Road
    canvas.drawRect(
      Rect.fromLTRB(0, roadY, w, h),
      Paint()..color = const Color(0xFF3E3E3E),
    );
    final dashPaint = Paint()
      ..color = AppColors.peach
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final dashOffset = moving ? (phase * 56) % 56 : 0.0;
    for (var x = -56.0 + dashOffset; x < w; x += 56) {
      canvas.drawLine(
        Offset(w - x - 30, roadY + 16),
        Offset(w - x, roadY + 16),
        dashPaint,
      );
    }

    // Rider
    final riderX = w * (0.13 + 0.74 * progress);
    final bob = moving ? math.sin(phase * math.pi * 4) * 2.2 : 0.0;
    _drawRider(canvas, Offset(riderX, roadY + bob), phase, moving);

    // Destination pin pulse
    if (!delivered) {
      final pulse = 1 + 0.25 * math.sin(phase * math.pi * 2);
      canvas.drawCircle(
        Offset(w * 0.93, roadY - h * 0.34),
        13 * pulse,
        Paint()..color = AppColors.terracotta.withValues(alpha: 0.25),
      );
    }
  }

  void _drawStore(Canvas canvas, Offset base, double h) {
    final w = 54.0;
    final bh = h * 0.3;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(base.dx - w / 2, base.dy - bh, base.dx + w / 2, base.dy),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      ),
      Paint()..color = AppColors.white,
    );
    // Awning
    final awning = Path()
      ..moveTo(base.dx - w / 2 - 5, base.dy - bh + 16)
      ..lineTo(base.dx + w / 2 + 5, base.dy - bh + 16)
      ..lineTo(base.dx + w / 2, base.dy - bh + 30)
      ..lineTo(base.dx - w / 2, base.dy - bh + 30)
      ..close();
    canvas.drawPath(awning, Paint()..color = AppColors.terracotta);
    // Door
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(base.dx - 10, base.dy - 30, base.dx + 10, base.dy),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = AppColors.peach,
    );
    _label(canvas, 'MANJIT', Offset(base.dx, base.dy - bh - 12));
  }

  void _drawHome(Canvas canvas, Offset base, double h, bool delivered) {
    final w = 56.0;
    final bh = h * 0.26;
    canvas.drawRect(
      Rect.fromLTRB(base.dx - w / 2, base.dy - bh, base.dx + w / 2, base.dy),
      Paint()..color = AppColors.white,
    );
    final roof = Path()
      ..moveTo(base.dx - w / 2 - 7, base.dy - bh)
      ..lineTo(base.dx, base.dy - bh - 24)
      ..lineTo(base.dx + w / 2 + 7, base.dy - bh)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF727272));
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(base.dx - 9, base.dy - 28, base.dx + 9, base.dy),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      ),
      Paint()..color = AppColors.charcoal,
    );
    // Pin
    final pinCenter = Offset(base.dx, base.dy - bh - 42);
    canvas.drawCircle(pinCenter, 12, Paint()..color = AppColors.terracotta);
    canvas.drawCircle(pinCenter, 5, Paint()..color = AppColors.white);
    final pinTip = Path()
      ..moveTo(pinCenter.dx - 7, pinCenter.dy + 8)
      ..lineTo(pinCenter.dx + 7, pinCenter.dy + 8)
      ..lineTo(pinCenter.dx, pinCenter.dy + 20)
      ..close();
    canvas.drawPath(pinTip, Paint()..color = AppColors.terracotta);
    if (delivered) {
      canvas.drawCircle(
        Offset(base.dx + 24, base.dy - bh - 18),
        13,
        Paint()..color = AppColors.success,
      );
      final check = Path()
        ..moveTo(base.dx + 18, base.dy - bh - 18)
        ..lineTo(base.dx + 22.5, base.dy - bh - 13)
        ..lineTo(base.dx + 30, base.dy - bh - 24);
      canvas.drawPath(
        check,
        Paint()
          ..color = AppColors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _label(Canvas canvas, String text, Offset center) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
          color: AppColors.terracottaDark,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  void _drawRider(Canvas canvas, Offset ground, double phase, bool moving) {
    final wheelR = 13.0;
    final rearWheel = Offset(ground.dx - 30, ground.dy - wheelR);
    final frontWheel = Offset(ground.dx + 34, ground.dy - wheelR);
    final bodyPaint = Paint()..color = AppColors.terracotta;
    final darkPaint = Paint()..color = AppColors.charcoal;
    final skinPaint = Paint()..color = const Color(0xFF878787);

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(ground.dx, ground.dy + 3),
        width: 104,
        height: 11,
      ),
      Paint()..color = const Color(0x33000000),
    );

    // Package box on the back
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(ground.dx - 58, ground.dy - 78, 34, 34),
      const Radius.circular(6),
    );
    canvas.drawRRect(boxRect, Paint()..color = const Color(0xFFC2C2C2));
    canvas.drawRect(
      Rect.fromLTWH(ground.dx - 44, ground.dy - 78, 6, 34),
      Paint()..color = AppColors.peach,
    );
    // Heart on package
    final hx = ground.dx - 41;
    final hy = ground.dy - 62;
    final heart = Path()
      ..moveTo(hx, hy + 6)
      ..cubicTo(hx - 8, hy - 2, hx - 4, hy - 8, hx, hy - 3)
      ..cubicTo(hx + 4, hy - 8, hx + 8, hy - 2, hx, hy + 6)
      ..close();
    canvas.drawPath(heart, Paint()..color = AppColors.terracotta);

    // Scooter body
    final body = Path()
      ..moveTo(rearWheel.dx - 8, rearWheel.dy - 6)
      ..quadraticBezierTo(
        ground.dx - 6,
        ground.dy - 44,
        ground.dx + 16,
        ground.dy - 40,
      )
      ..lineTo(frontWheel.dx - 4, frontWheel.dy - 4)
      ..lineTo(frontWheel.dx + 8, frontWheel.dy + 2)
      ..lineTo(rearWheel.dx - 12, rearWheel.dy + 4)
      ..close();
    canvas.drawPath(body, bodyPaint);
    // Floorboard + leg shield
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ground.dx + 2, ground.dy - 26, 30, 8),
        const Radius.circular(4),
      ),
      darkPaint,
    );
    final shield = Path()
      ..moveTo(ground.dx + 22, ground.dy - 24)
      ..quadraticBezierTo(
        ground.dx + 38,
        ground.dy - 52,
        ground.dx + 34,
        ground.dy - 72,
      )
      ..lineTo(ground.dx + 44, ground.dy - 70)
      ..quadraticBezierTo(
        ground.dx + 46,
        ground.dy - 44,
        ground.dx + 34,
        ground.dy - 22,
      )
      ..close();
    canvas.drawPath(shield, bodyPaint);
    // Handlebar + mirror
    canvas.drawLine(
      Offset(ground.dx + 36, ground.dy - 72),
      Offset(ground.dx + 26, ground.dy - 80),
      Paint()
        ..color = darkPaint.color
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(ground.dx + 44, ground.dy - 84),
      5,
      Paint()..color = AppColors.peach,
    );
    // Headlight glow
    canvas.drawCircle(
      Offset(ground.dx + 47, ground.dy - 58),
      6,
      Paint()..color = const Color(0xFFDEDEDE),
    );
    canvas.drawCircle(
      Offset(ground.dx + 58, ground.dy - 58),
      16,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFDEDEDE).withValues(alpha: 0.5),
                const Color(0xFFDEDEDE).withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(ground.dx + 58, ground.dy - 58),
                radius: 16,
              ),
            ),
    );
    // Seat
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ground.dx - 34, ground.dy - 52, 40, 9),
        const Radius.circular(5),
      ),
      darkPaint,
    );

    // Rider legs
    final legPaint = Paint()
      ..color = const Color(0xFF5E5E5E)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(ground.dx - 12, ground.dy - 54),
      Offset(ground.dx + 8, ground.dy - 40),
      legPaint,
    );
    canvas.drawLine(
      Offset(ground.dx + 8, ground.dy - 40),
      Offset(ground.dx + 12, ground.dy - 24),
      legPaint,
    );
    // Shoe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ground.dx + 6, ground.dy - 27, 17, 7),
        const Radius.circular(3),
      ),
      Paint()..color = AppColors.white,
    );

    // Rider torso (jacket) leaning forward
    final torso = Path()
      ..moveTo(ground.dx - 24, ground.dy - 56)
      ..quadraticBezierTo(
        ground.dx - 20,
        ground.dy - 92,
        ground.dx - 2,
        ground.dy - 100,
      )
      ..quadraticBezierTo(
        ground.dx + 12,
        ground.dy - 92,
        ground.dx + 8,
        ground.dy - 58,
      )
      ..close();
    canvas.drawPath(torso, Paint()..color = const Color(0xFF424242));
    // Reflective stripe
    canvas.drawLine(
      Offset(ground.dx - 18, ground.dy - 72),
      Offset(ground.dx + 9, ground.dy - 76),
      Paint()
        ..color = AppColors.softOrange
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Arm to handlebar
    canvas.drawLine(
      Offset(ground.dx + 2, ground.dy - 94),
      Offset(ground.dx + 28, ground.dy - 79),
      Paint()
        ..color = const Color(0xFF424242)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(ground.dx + 29, ground.dy - 79), 5, skinPaint);

    // Head + helmet
    final headCenter = Offset(ground.dx + 2, ground.dy - 112);
    canvas.drawCircle(headCenter, 12, skinPaint);
    final helmet = Path()
      ..addArc(
        Rect.fromCircle(center: headCenter, radius: 14),
        math.pi,
        math.pi,
      )
      ..lineTo(headCenter.dx + 14, headCenter.dy + 2)
      ..lineTo(headCenter.dx - 14, headCenter.dy + 2)
      ..close();
    canvas.drawPath(helmet, bodyPaint);
    canvas.drawRect(
      Rect.fromLTWH(headCenter.dx + 2, headCenter.dy - 14, 5, 16),
      Paint()..color = AppColors.white.withValues(alpha: 0.85),
    );
    // Smile eye
    canvas.drawCircle(
      Offset(headCenter.dx + 6, headCenter.dy + 2),
      1.8,
      darkPaint,
    );

    // Scarf flowing behind (wind)
    final wave = moving ? math.sin(phase * math.pi * 6) * 4 : 0.0;
    final scarf = Path()
      ..moveTo(headCenter.dx - 10, headCenter.dy + 8)
      ..quadraticBezierTo(
        headCenter.dx - 30,
        headCenter.dy + 2 + wave,
        headCenter.dx - 44,
        headCenter.dy + 12 + wave,
      )
      ..quadraticBezierTo(
        headCenter.dx - 28,
        headCenter.dy + 14 + wave,
        headCenter.dx - 10,
        headCenter.dy + 14,
      )
      ..close();
    canvas.drawPath(scarf, Paint()..color = AppColors.softOrange);

    // Wheels with rotating spokes
    for (final wheel in [rearWheel, frontWheel]) {
      canvas.drawCircle(wheel, wheelR, darkPaint);
      canvas.drawCircle(wheel, wheelR - 4, Paint()..color = AppColors.cream);
      final angle = moving ? phase * math.pi * 2 * 3 : 0.6;
      for (var i = 0; i < 3; i++) {
        final a = angle + i * math.pi / 3;
        canvas.drawLine(
          wheel - Offset(math.cos(a), math.sin(a)) * (wheelR - 5),
          wheel + Offset(math.cos(a), math.sin(a)) * (wheelR - 5),
          Paint()
            ..color = AppColors.warmGrey
            ..strokeWidth = 2.4,
        );
      }
      canvas.drawCircle(wheel, 3.4, bodyPaint);
    }

    // Speed lines
    if (moving) {
      final linePaint = Paint()
        ..color = AppColors.terracotta.withValues(alpha: 0.45)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final ly = ground.dy - 40 - i * 18;
        final lx = ground.dx - 78 - ((phase * 60 + i * 22) % 36);
        canvas.drawLine(Offset(lx, ly), Offset(lx + 22, ly), linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(_DeliveryPainter old) =>
      old.progress != progress ||
      old.phase != phase ||
      old.moving != moving ||
      old.delivered != delivered;
}
