import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'app_shell.dart';

/// Footer turntable bag (owner request, Bluorng-inspired, own asset):
/// white paper bag with the hanger-A logo, seamless 360 spin ~10s.
/// Transform + custom paint only; pauses when off-screen via TickerMode
/// from the scroll view's cache, and stops on dispose.
class RotatingBagFooter extends StatefulWidget {
  const RotatingBagFooter({super.key});
  @override
  State<RotatingBagFooter> createState() => _RotatingBagFooterState();
}

class _RotatingBagFooterState extends State<RotatingBagFooter>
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
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 8),
      child: Column(
        children: [
          SizedBox(
            height: 250,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final angle = _c.value * 2 * math.pi;
                final scaleX = math.cos(angle);
                final front = scaleX >= 0;
                final width = 150 * scaleX.abs().clamp(0.12, 1.0);
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: width,
                        height: 215,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.border),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 18,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            Container(
                              width: width * 0.34,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.peach,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            const Spacer(),
                            if (width > 70)
                              Transform.scale(
                                scaleX: front ? 1 : -1,
                                child: const ShopLogo(fontSize: 17),
                              ),
                            const Spacer(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: width * 0.9,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0x1A000000),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '© Manjit Collections',
            style: TextStyle(color: AppColors.warmGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
