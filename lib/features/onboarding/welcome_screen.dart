import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';

/// Welcome screen inspired by the reference: full-screen lifestyle photo,
/// soft light, and a translucent blurred glass panel at the bottom.
/// The blur is clipped to the panel only — one small BackdropFilter, not a
/// full-screen effect — so it stays cheap to render.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Rack loading plays once on app open, then reveals welcome.
    // Start after first frame: boot time must not eat the animation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _loading = false);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final desktop = size.width >= 900;

    final photo = Stack(
      fit: StackFit.expand,
      children: [
        const ShopImage(source: 'assets/images/welcome-v2.jpg'),
        // Soft warm light treatment + bottom gradient into the glass panel.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.cream.withValues(alpha: 0.05),
                Colors.transparent,
                AppColors.charcoal.withValues(alpha: 0.28),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
      ],
    );

    final panel = _GlassPanel(desktop: desktop);

    final page = desktop
        ? Scaffold(
            body: Row(
              children: [
                Expanded(flex: 6, child: photo),
                Expanded(
                  flex: 5,
                  child: Container(
                    color: AppColors.cream,
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: panel,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                photo,
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.md,
                      AppSpacing.page,
                      0,
                    ),
                    child: const Align(
                      alignment: Alignment.topLeft,
                      child: ShopLogo(light: true),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                    child: GlassPanel(
                      blur: 30,
                      opacity: 0.52,
                      padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                      child: SingleChildScrollView(child: panel),
                    ),
                  ),
                ),
              ],
            ),
          );
    return Stack(
      fit: StackFit.expand,
      children: [
        page,
        if (_loading)
          _RackLoading(
            onSkip: () {
              _timer?.cancel();
              setState(() => _loading = false);
            },
          ),
      ],
    );
  }
}

/// App-open loading (owner): exact Manjit Collections logo on top,
/// below it a premium clothing rack where jackets/shirts join one by
/// one on hangers. Painted, no video/image weight, tap to skip.
class _RackLoading extends StatefulWidget {
  const _RackLoading({required this.onSkip});
  final VoidCallback onSkip;

  @override
  State<_RackLoading> createState() => _RackLoadingState();
}

class _RackLoadingState extends State<_RackLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1550),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onSkip,
      child: Container(
        color: AppColors.white,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 56),
              const ShopLogo(fontSize: 34),
              const Spacer(),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  size: const Size(330, 270),
                  painter: _RackPainter(progress: _controller.value),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Loading your store…',
                style: TextStyle(
                  color: AppColors.warmGrey,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _RackPainter extends CustomPainter {
  const _RackPainter({required this.progress});
  final double progress;

  static const _colours = [
    Color(0xFF2B2B2B),
    Color(0xFFC9B79C),
    Color(0xFF8A8F7A),
    Color(0xFFE8E2D6),
    Color(0xFF6B7280),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final railY = 34.0;
    final left = 26.0;
    final right = size.width - 26;
    final floorY = size.height - 18;
    final metal = Paint()
      ..color = const Color(0xFF1C1C1C)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    // Premium arched rack frame.
    final arch = Path()
      ..moveTo(left, floorY)
      ..lineTo(left, railY + 26)
      ..quadraticBezierTo(left, railY - 8, left + 34, railY - 8)
      ..lineTo(right - 34, railY - 8)
      ..quadraticBezierTo(right, railY - 8, right, railY + 26)
      ..lineTo(right, floorY);
    canvas.drawPath(
      arch,
      Paint()
        ..color = const Color(0xFF1C1C1C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(Offset(left, railY + 16), Offset(right, railY + 16), metal);
    for (final x in [left, right]) {
      canvas.drawLine(Offset(x - 18, floorY), Offset(x + 18, floorY), metal);
    }
    // Five garments join one by one: slide in from the right, settle
    // onto their hanger spot with a gentle sway.
    const count = 5;
    for (var i = 0; i < count; i++) {
      final start = 0.08 + i * 0.16;
      final t = ((progress - start) / 0.22).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final eased = Curves.easeOutCubic.transform(t);
      final slotX = left + 42 + i * ((right - left - 84) / (count - 1));
      final x = slotX + (1 - eased) * 90;
      final sway = math.sin((progress * 6) + i) * 0.02 * eased;
      canvas.save();
      canvas.translate(x, railY + 16);
      canvas.rotate(sway);
      canvas.translate(-x, -(railY + 16));
      _garment(canvas, x, railY + 16, _colours[i], i, eased);
      canvas.restore();
    }
  }

  void _garment(
    Canvas canvas,
    double cx,
    double railY,
    Color colour,
    int kind,
    double alpha,
  ) {
    final paint = Paint()..color = colour.withValues(alpha: alpha);
    final line = Paint()
      ..color = const Color(0xFF444444).withValues(alpha: alpha)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Hanger hook + triangle.
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, railY - 2), width: 14, height: 16),
      math.pi,
      math.pi,
      false,
      line,
    );
    final hanger = Path()
      ..moveTo(cx, railY + 6)
      ..lineTo(cx - 24, railY + 26)
      ..lineTo(cx + 24, railY + 26)
      ..close();
    canvas.drawPath(hanger, line);
    // Garment body: shoulders, sleeves, hem (length varies by kind).
    final hem = railY + (kind.isEven ? 168 : 138);
    final body = Path()
      ..moveTo(cx - 13, railY + 24)
      ..lineTo(cx - 30, railY + 38)
      ..lineTo(cx - 38, railY + 86)
      ..lineTo(cx - 26, railY + 92)
      ..lineTo(cx - 24, hem)
      ..quadraticBezierTo(cx, hem + 8, cx + 24, hem)
      ..lineTo(cx + 26, railY + 92)
      ..lineTo(cx + 38, railY + 86)
      ..lineTo(cx + 30, railY + 38)
      ..lineTo(cx + 13, railY + 24)
      ..quadraticBezierTo(cx, railY + 36, cx - 13, railY + 24)
      ..close();
    canvas.drawPath(body, paint);
    // Centre placket line for shirt/jacket read.
    canvas.drawLine(
      Offset(cx, railY + 34),
      Offset(cx, hem - 4),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18 * alpha)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RackPainter old) => old.progress != progress;
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.desktop});
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktop) ...[
          const ShopLogo(fontSize: 28),
          const SizedBox(height: AppSpacing.xl),
        ],
        FadeSlideIn(
          child: Text(
            'Live in\ncomfort,\ndress with joy.',
            style: textTheme.displayMedium?.copyWith(
              color: desktop ? AppColors.charcoal : AppColors.charcoal,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          index: 1,
          child: Text(
            '${AppConfig.storeTagline} Men, women and kids — '
            'thoughtfully chosen clothing and lifestyle pieces from your local store.',
            style: textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF5C534C),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          index: 2,
          child: SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: 'Get Started',
              icon: Icons.arrow_forward,
              height: 60,
              onPressed: () => context.go('/auth'),
            ),
          ),
        ),
        const SizedBox(height: 10),
        FadeSlideIn(
          index: 3,
          child: SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Browse the store first'),
            ),
          ),
        ),
        if (AppConfig.mockMode)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Demo mode — sample catalogue, no real orders or payments.',
              style: TextStyle(fontSize: 12.5, color: AppColors.warmGrey),
            ),
          ),
      ],
    );
  }
}
