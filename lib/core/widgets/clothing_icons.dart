import 'package:material_ui/material_ui.dart';

/// Hand-drawn line icons for clothing categories.
///
/// Material's boy/girl/man/woman glyphs rendered blank in the web
/// build on the owner's phone, and generic icons (hanger, iron)
/// don't read as the garment. These are simple stroke drawings of
/// the actual clothes, like the reference design.
class ClothingIcon extends StatelessWidget {
  const ClothingIcon({
    super.key,
    required this.kind,
    this.size = 34,
    this.color = const Color(0xFFB85A35),
  });

  /// jackets, hoodies, t-shirts, shirts, jeans, trousers, kurtis,
  /// suits, dresses, sarees, makeup, beauty, accessories, sets,
  /// seasonal, traditional, boys, girls, tops, sweatshirts, more,
  /// men, women, kids
  final String kind;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ClothingPainter(kind, color),
    );
  }
}

class _ClothingPainter extends CustomPainter {
  const _ClothingPainter(this.kind, this.color);
  final String kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48; // design on a 48 grid
    canvas.scale(s);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color.withValues(alpha: 0.16);

    Path p(List<Offset> pts, {bool close = true}) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final pt in pts.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      if (close) path.close();
      return path;
    }

    void draw(Path path, {bool filled = true}) {
      if (filled) canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }

    void line(Offset a, Offset b) => canvas.drawLine(a, b, stroke);
    void circle(Offset c, double r, {bool filled = false}) {
      if (filled) canvas.drawCircle(c, r, fill);
      canvas.drawCircle(c, r, stroke);
    }

    switch (kind) {
      case 'jackets':
        draw(
          p([
            Offset(18, 8),
            Offset(10, 13),
            Offset(7, 30),
            Offset(13, 32),
            Offset(14, 42),
            Offset(34, 42),
            Offset(35, 32),
            Offset(41, 30),
            Offset(38, 13),
            Offset(30, 8),
            Offset(24, 14),
          ]),
        );
        line(Offset(24, 14), Offset(24, 42));
        line(Offset(17, 34), Offset(21, 34));
        line(Offset(27, 34), Offset(31, 34));
      case 'hoodies':
      case 'sweatshirts':
        canvas.drawArc(Rect.fromLTWH(16, 5, 16, 14), 3.14, 3.14, false, stroke);
        draw(
          p([
            Offset(17, 12),
            Offset(10, 16),
            Offset(7, 31),
            Offset(13, 33),
            Offset(14, 42),
            Offset(34, 42),
            Offset(35, 33),
            Offset(41, 31),
            Offset(38, 16),
            Offset(31, 12),
          ]),
        );
        draw(
          p([Offset(18, 34), Offset(30, 34), Offset(28, 41), Offset(20, 41)]),
          filled: false,
        );
        line(Offset(21, 16), Offset(21, 21));
        line(Offset(27, 16), Offset(27, 21));
      case 't-shirts':
      case 'tops':
        draw(
          p([
            Offset(18, 9),
            Offset(8, 15),
            Offset(12, 24),
            Offset(16, 21),
            Offset(16, 41),
            Offset(32, 41),
            Offset(32, 21),
            Offset(36, 24),
            Offset(40, 15),
            Offset(30, 9),
          ]),
        );
        canvas.drawArc(Rect.fromLTWH(18, 5, 12, 9), 0.2, 2.7, false, stroke);
      case 'shirts':
        draw(
          p([
            Offset(18, 8),
            Offset(9, 13),
            Offset(6, 27),
            Offset(13, 29),
            Offset(14, 42),
            Offset(34, 42),
            Offset(35, 29),
            Offset(42, 27),
            Offset(39, 13),
            Offset(30, 8),
            Offset(24, 15),
          ]),
        );
        line(Offset(24, 15), Offset(24, 42));
        for (final y in [20.0, 26.0, 32.0, 38.0]) {
          canvas.drawCircle(Offset(24, y), 1.1, Paint()..color = color);
        }
        draw(
          p([Offset(16, 24), Offset(21, 24), Offset(21, 29), Offset(16, 29)]),
          filled: false,
        );
      case 'jeans':
      case 'trousers':
        draw(
          p([
            Offset(15, 7),
            Offset(33, 7),
            Offset(35, 42),
            Offset(27, 42),
            Offset(24, 20),
            Offset(21, 42),
            Offset(13, 42),
          ]),
        );
        line(Offset(15, 13), Offset(33, 13));
        line(Offset(24, 13), Offset(24, 18));
      case 'kurtis':
      case 'traditional':
        draw(
          p([
            Offset(19, 7),
            Offset(13, 12),
            Offset(10, 26),
            Offset(15, 27),
            Offset(16, 43),
            Offset(32, 43),
            Offset(33, 27),
            Offset(38, 26),
            Offset(35, 12),
            Offset(29, 7),
          ]),
        );
        canvas.drawArc(Rect.fromLTWH(19, 4, 10, 8), 0.2, 2.7, false, stroke);
        line(Offset(16, 36), Offset(32, 36));
        for (final y in [16.0, 21.0, 26.0]) {
          canvas.drawCircle(Offset(24, y), 1.1, Paint()..color = color);
        }
      case 'suits':
        draw(
          p([
            Offset(18, 7),
            Offset(11, 12),
            Offset(9, 25),
            Offset(14, 26),
            Offset(15, 34),
            Offset(33, 34),
            Offset(34, 26),
            Offset(39, 25),
            Offset(37, 12),
            Offset(30, 7),
            Offset(24, 14),
          ]),
        );
        line(Offset(24, 14), Offset(24, 34));
        draw(
          p([Offset(17, 37), Offset(23, 37), Offset(22, 44), Offset(18, 44)]),
          filled: false,
        );
        draw(
          p([Offset(25, 37), Offset(31, 37), Offset(30, 44), Offset(26, 44)]),
          filled: false,
        );
      case 'dresses':
        draw(
          p([
            Offset(19, 6),
            Offset(17, 16),
            Offset(13, 42),
            Offset(35, 42),
            Offset(31, 16),
            Offset(29, 6),
          ]),
        );
        canvas.drawArc(Rect.fromLTWH(19, 3, 10, 8), 0.2, 2.7, false, stroke);
        line(Offset(16.5, 24), Offset(31.5, 24));
      case 'sarees':
        draw(p([Offset(16, 8), Offset(32, 8), Offset(34, 42), Offset(14, 42)]));
        line(Offset(16, 14), Offset(33, 30));
        line(Offset(15, 22), Offset(33.5, 38));
        circle(Offset(24, 12), 2);
      case 'makeup':
      case 'beauty':
        draw(
          p([Offset(14, 22), Offset(22, 22), Offset(22, 42), Offset(14, 42)]),
        );
        draw(
          p([
            Offset(15.5, 22),
            Offset(20.5, 22),
            Offset(20.5, 13),
            Offset(15.5, 10),
          ]),
        );
        circle(Offset(33, 33), 8);
        circle(Offset(33, 33), 4.5);
      case 'accessories':
        draw(
          p([Offset(13, 18), Offset(35, 18), Offset(37, 42), Offset(11, 42)]),
        );
        canvas.drawArc(Rect.fromLTWH(17, 6, 14, 16), 3.14, 3.14, false, stroke);
        circle(Offset(24, 29), 3);
      case 'sets':
        draw(
          p([
            Offset(18, 6),
            Offset(9, 11),
            Offset(12, 19),
            Offset(16, 17),
            Offset(16, 27),
            Offset(32, 27),
            Offset(32, 17),
            Offset(36, 19),
            Offset(39, 11),
            Offset(30, 6),
          ]),
        );
        draw(
          p([
            Offset(16, 30),
            Offset(32, 30),
            Offset(33, 44),
            Offset(26, 44),
            Offset(24, 36),
            Offset(22, 44),
            Offset(15, 44),
          ]),
        );
      case 'seasonal':
        circle(Offset(24, 24), 5);
        for (var i = 0; i < 6; i++) {
          final a = i * 1.047;
          final dir = Offset(24 + 15 * _cos(a), 24 + 15 * _sin(a));
          line(Offset(24, 24), dir);
        }
      case 'boys':
        circle(Offset(24, 13), 7);
        canvas.drawArc(Rect.fromLTWH(17, 5, 14, 10), 3.3, 2.8, false, stroke);
        draw(
          p([Offset(16, 24), Offset(32, 24), Offset(34, 42), Offset(14, 42)]),
        );
        line(Offset(24, 30), Offset(24, 42));
      case 'girls':
        circle(Offset(24, 13), 7);
        circle(Offset(15, 9), 3.5);
        circle(Offset(33, 9), 3.5);
        draw(
          p([Offset(19, 23), Offset(29, 23), Offset(35, 42), Offset(13, 42)]),
        );
      case 'men':
        circle(Offset(24, 14), 8);
        canvas.drawArc(
          Rect.fromLTWH(10, 30, 28, 18),
          3.14,
          3.14,
          false,
          stroke,
        );
        line(Offset(10, 42), Offset(38, 42));
      case 'women':
        circle(Offset(24, 13), 7.5);
        canvas.drawArc(Rect.fromLTWH(15, 4, 18, 20), 2.6, 4.2, false, stroke);
        draw(
          p([Offset(19, 26), Offset(29, 26), Offset(34, 43), Offset(14, 43)]),
        );
      case 'kids':
        circle(Offset(24, 16), 9);
        circle(Offset(20.5, 15), 1.2, filled: true);
        circle(Offset(27.5, 15), 1.2, filled: true);
        canvas.drawArc(Rect.fromLTWH(19, 16, 10, 8), 0.3, 2.5, false, stroke);
        canvas.drawArc(
          Rect.fromLTWH(14, 32, 20, 14),
          3.14,
          3.14,
          false,
          stroke,
        );
      case 'more':
      default:
        for (final o in [
          Offset(11, 11),
          Offset(27, 11),
          Offset(11, 27),
          Offset(27, 27),
        ]) {
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(o.dx, o.dy, 12, 12),
            const Radius.circular(3.5),
          );
          canvas.drawRRect(r, fill);
          canvas.drawRRect(r, stroke);
        }
    }
  }

  double _cos(double a) {
    // Avoid dart:math import churn in painter; small table-free approx
    // is fine for a snowflake, but use series for accuracy.
    var x = a % 6.283185307;
    if (x > 3.14159265) x -= 6.283185307;
    return 1 - x * x / 2 + x * x * x * x / 24;
  }

  double _sin(double a) {
    var x = a % 6.283185307;
    if (x > 3.14159265) x -= 6.283185307;
    return x - x * x * x / 6 + x * x * x * x * x / 120;
  }

  @override
  bool shouldRepaint(_ClothingPainter old) =>
      old.kind != kind || old.color != color;
}
