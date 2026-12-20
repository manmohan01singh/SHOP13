import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class RotatingBagFooter extends StatefulWidget {
  const RotatingBagFooter({super.key});
  @override
  State<RotatingBagFooter> createState() => _State();
}

class _State extends State<RotatingBagFooter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 8),
      child: Column(
        children: [
          SizedBox(
            width: 260,
            height: 300,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => CustomPaint(
                painter: _BagPainter(_c.value * 2 * math.pi),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '© Manjit Collections',
            style: TextStyle(color: AppColors.warmGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _BagPainter extends CustomPainter {
  _BagPainter(this.angle);
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final top = 58.0;
    final bottom = 268.0;
    final halfW = 78.0;
    final depth = 26.0;
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, bottom + 14),
        width: 150 + 30 * cosA.abs(),
        height: 16,
      ),
      Paint()..color = const Color(0x22000000),
    );

    Offset proj(double x, double y, double z) {
      // x: -1..1 across front, z: -1..1 depth
      final px = cx + (x * halfW) * cosA + (z * depth) * sinA;
      final py = y + (z * 4) * sinA.abs();
      return Offset(px, py);
    }

    void face(List<Offset> pts, Color color) {
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFD8D8D8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    final frontShade = 245 - (35 * (1 - cosA.abs())).round();
    final sideShade = 225 - (30 * (1 - sinA.abs())).round();

    // Side gusset (visible when turning)
    if (sinA.abs() > 0.08) {
      final sideX = sinA > 0 ? 1.0 : -1.0;
      face(
        [
          proj(sideX, top, 1),
          proj(sideX, top, -1),
          proj(sideX, bottom, -1),
          proj(sideX, bottom, 1),
        ],
        Color.fromARGB(255, sideShade, sideShade, sideShade),
      );
      // gusset crease
      canvas.drawLine(
        proj(sideX, top, 0),
        proj(sideX, bottom, 0),
        Paint()
          ..color = const Color(0xFFC9C9C9)
          ..strokeWidth = 1.2,
      );
    }

    // Front / back face
    final zFace = cosA >= 0 ? 1.0 : -1.0;
    final tl = proj(-1, top, zFace);
    final tr = proj(1, top, zFace);
    final br = proj(1, bottom, zFace);
    final bl = proj(-1, bottom, zFace);
    face(
      [tl, tr, br, bl],
      Color.fromARGB(255, frontShade, frontShade, frontShade),
    );

    // Top fold line
    canvas.drawLine(
      proj(-1, top + 18, zFace),
      proj(1, top + 18, zFace),
      Paint()
        ..color = const Color(0xFFE2E2E2)
        ..strokeWidth = 1.2,
    );

    // Die-cut handle hole
    final holeW = 44 * cosA.abs();
    if (holeW > 6) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, top + 34),
            width: holeW,
            height: 11,
          ),
          const Radius.circular(99),
        ),
        Paint()..color = const Color(0xFFDCDCDC),
      );
    }

    // Logo, only readable near front/back
    if (cosA.abs() > 0.45) {
      canvas.save();
      canvas.translate(cx, 175);
      canvas.scale(cosA.abs(), 1);
      final tp = TextPainter(
        text: const TextSpan(
          text: 'MΛNJIT',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w300,
            letterSpacing: 2,
            color: Color(0xFF111111),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      final tp2 = TextPainter(
        text: const TextSpan(
          text: 'C O L L E C T I O N S',
          style: TextStyle(
            fontSize: 9,
            letterSpacing: 3,
            color: Color(0xFF8A8A8A),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp2.paint(canvas, Offset(-tp2.width / 2, 18));
      // hanger hook above A
      final hook = Paint()
        ..color = const Color(0xFF111111)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(-24, -30), radius: 7),
        3.4,
        4.2,
        false,
        hook,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BagPainter old) => old.angle != angle;
}
