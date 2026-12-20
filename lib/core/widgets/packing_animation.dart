import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Stages of the signature order-packing sequence. The checkout drives
/// these from real order-processing steps, not a decorative timer alone.
enum PackingStage {
  validating('Checking your items…'),
  folding('Folding your clothes…'),
  packing('Placing them in the box…'),
  sealing('Sealing with care…'),
  labelling('Adding the shipping label…'),
  done('Order placed');

  const PackingStage(this.label);
  final String label;
}

/// A small hand-drawn packing scene: a folded garment drops into a box,
/// the flaps close, tape seals it and a label stamps on. Painted with a
/// CustomPainter so it stays light (no Lottie asset, no blur).
class PackingAnimation extends StatelessWidget {
  const PackingAnimation({super.key, required this.stage, this.size = 220});
  final PackingStage stage;
  final double size;

  double get _progress => switch (stage) {
    PackingStage.validating => 0.08,
    PackingStage.folding => 0.3,
    PackingStage.packing => 0.55,
    PackingStage.sealing => 0.78,
    PackingStage.labelling => 0.92,
    PackingStage.done => 1,
  };

  @override
  Widget build(BuildContext context) {
    final animate = !reducedMotion(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: _progress),
          duration: animate ? const Duration(milliseconds: 650) : Duration.zero,
          curve: AppMotion.easeInOut,
          builder: (context, t, _) => CustomPaint(
            size: Size(size, size * 0.82),
            painter: _PackingPainter(t),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: AppMotion.normal,
          child: Text(
            stage.label,
            key: ValueKey(stage),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: 190,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _progress),
              duration: animate
                  ? const Duration(milliseconds: 650)
                  : Duration.zero,
              builder: (context, t, _) => LinearProgressIndicator(
                value: t,
                minHeight: 6,
                backgroundColor: AppColors.peach,
                color: AppColors.terracotta,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PackingPainter extends CustomPainter {
  _PackingPainter(this.t);
  final double t; // 0..1 overall progress

  double _phase(double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final boxLeft = w * 0.22;
    final boxRight = w * 0.78;
    final boxTop = h * 0.52;
    final boxBottom = h * 0.88;
    final boxWidth = boxRight - boxLeft;

    final boxPaint = Paint()..color = const Color(0xFFC2C2C2);
    final boxDark = Paint()..color = const Color(0xFFAAAAAA);
    final flapPaint = Paint()..color = const Color(0xFFCECECE);
    final garmentPaint = Paint()..color = AppColors.terracotta;
    final garmentLight = Paint()..color = AppColors.softOrange;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, boxBottom + 8),
        width: boxWidth * 1.15,
        height: 16,
      ),
      Paint()..color = const Color(0x1A262626),
    );

    // Garment: folds (narrows) then drops into the box.
    final fold = _phase(0.1, 0.35);
    final drop = Curves.easeInCubic.transform(_phase(0.35, 0.58));
    if (drop < 1) {
      final garmentW = boxWidth * (0.62 - 0.22 * fold);
      final garmentH = h * 0.3 * (1 - 0.25 * fold);
      final garmentY = h * 0.1 + drop * (boxTop - h * 0.1);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, garmentY + garmentH / 2),
          width: garmentW,
          height: garmentH,
        ),
        const Radius.circular(14),
      );
      canvas.drawRRect(rect, garmentPaint);
      // Fold crease lines appear as it folds.
      final crease = Paint()
        ..color = AppColors.white.withValues(alpha: 0.55 * fold)
        ..strokeWidth = 2.4;
      canvas.drawLine(
        Offset(w / 2 - garmentW / 6, garmentY + 8),
        Offset(w / 2 - garmentW / 6, garmentY + garmentH - 8),
        crease,
      );
      canvas.drawLine(
        Offset(w / 2 + garmentW / 6, garmentY + 8),
        Offset(w / 2 + garmentW / 6, garmentY + garmentH - 8),
        crease,
      );
      // Collar hint
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w / 2, garmentY + 4),
          width: garmentW * 0.34,
          height: 18,
        ),
        0,
        math.pi,
        false,
        Paint()
          ..color = garmentLight.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }

    // Box body
    final body = RRect.fromRectAndCorners(
      Rect.fromLTRB(boxLeft, boxTop, boxRight, boxBottom),
      bottomLeft: const Radius.circular(12),
      bottomRight: const Radius.circular(12),
    );
    canvas.drawRRect(body, boxPaint);
    // Front face shading
    canvas.drawRect(
      Rect.fromLTRB(boxLeft, boxTop, boxLeft + boxWidth * 0.16, boxBottom),
      boxDark,
    );

    // Flaps close during sealing phase.
    final close = Curves.easeInOut.transform(_phase(0.58, 0.8));
    final flapH = h * 0.13;
    // Left flap rotates from open (up-out) to closed (flat).
    final leftFlap = Path()
      ..moveTo(boxLeft, boxTop)
      ..lineTo(
        boxLeft - boxWidth * 0.16 * (1 - close),
        boxTop - flapH * (1 - close) - 2,
      )
      ..lineTo(
        w / 2 - boxWidth * 0.1 * (1 - close),
        boxTop - flapH * (1 - close) - 2,
      )
      ..lineTo(w / 2, boxTop)
      ..close();
    final rightFlap = Path()
      ..moveTo(boxRight, boxTop)
      ..lineTo(
        boxRight + boxWidth * 0.16 * (1 - close),
        boxTop - flapH * (1 - close) - 2,
      )
      ..lineTo(
        w / 2 + boxWidth * 0.1 * (1 - close),
        boxTop - flapH * (1 - close) - 2,
      )
      ..lineTo(w / 2, boxTop)
      ..close();
    canvas.drawPath(leftFlap, flapPaint);
    canvas.drawPath(rightFlap, boxDark);

    // Tape strip seals the centre.
    final tape = _phase(0.78, 0.9);
    if (tape > 0) {
      final tapeRect = Rect.fromCenter(
        center: Offset(
          w / 2,
          (boxTop + boxBottom) / 2 - (boxBottom - boxTop) * 0.18,
        ),
        width: 26,
        height: (boxBottom - boxTop) * 0.72 * tape,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tapeRect, const Radius.circular(4)),
        Paint()..color = AppColors.peach.withValues(alpha: 0.9),
      );
    }

    // Shipping label stamps on with a slight overshoot scale.
    final label = Curves.easeOutBack.transform(_phase(0.88, 1));
    if (label > 0) {
      canvas.save();
      final labelCenter = Offset(
        boxLeft + boxWidth * 0.3,
        boxTop + (boxBottom - boxTop) * 0.58,
      );
      canvas.translate(labelCenter.dx, labelCenter.dy);
      canvas.scale(label);
      canvas.rotate(-0.05);
      final labelRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: boxWidth * 0.34,
          height: 40,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(labelRect, Paint()..color = AppColors.white);
      final linePaint = Paint()
        ..color = AppColors.warmGrey
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(-24, -9), const Offset(24, -9), linePaint);
      canvas.drawLine(const Offset(-24, 1), const Offset(14, 1), linePaint);
      // Barcode ticks
      for (var i = 0; i < 7; i++) {
        final x = -24.0 + i * 7;
        canvas.drawLine(
          Offset(x, 8),
          Offset(x, 15),
          linePaint..strokeWidth = i.isEven ? 3 : 1.6,
        );
      }
      canvas.restore();
    }

    // Heart seal when done.
    if (t >= 1) {
      final heart = Path();
      final cx = boxRight - 6;
      final cy = boxTop + 4;
      heart
        ..moveTo(cx, cy + 10)
        ..cubicTo(cx - 16, cy - 4, cx - 8, cy - 16, cx, cy - 6)
        ..cubicTo(cx + 8, cy - 16, cx + 16, cy - 4, cx, cy + 10)
        ..close();
      canvas.drawPath(heart, Paint()..color = AppColors.terracotta);
    }
  }

  @override
  bool shouldRepaint(_PackingPainter oldDelegate) => oldDelegate.t != t;
}
