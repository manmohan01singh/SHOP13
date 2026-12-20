import 'dart:convert';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'logo_data.dart';

/// Footer turntable: the exact Manjit Collections bag photo from the
/// approved logo presentation, rotating 360 in ~10s.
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
            height: 300,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final scaleX = math.cos(_c.value * 2 * math.pi);
                return Center(
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(_c.value * 2 * math.pi),
                    child: Image.memory(
                      base64Decode(manjitBagBase64),
                      height: 290,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      // Dim the back face slightly like a real turntable.
                      color: scaleX < 0
                          ? const Color(0xFFE8E8E8)
                          : Colors.white,
                      colorBlendMode: BlendMode.modulate,
                    ),
                  ),
                );
              },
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
