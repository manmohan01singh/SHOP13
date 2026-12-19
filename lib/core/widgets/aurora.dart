import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Warm gradient-light system: soft aurora orbs, glass panels and
/// gradient buttons. Blur is always clipped to small surfaces so it
/// stays cheap; orbs are radial gradients, not blur filters.
abstract final class AppGradients {
  static const primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2A477), Color(0xFFD9774E), Color(0xFFB85A35)],
  );
  static const sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD9A0), Color(0xFFF2A477), Color(0xFFE2703A)],
  );
  static const dark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A2E28), Color(0xFF292522)],
  );
  static const glassBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xE6FFFFFF),
      Color(0x66F8D5BE),
      Color(0x33FFFFFF),
      Color(0x99F2A477),
    ],
  );
}

abstract final class AppGlow {
  static const terracotta = [
    BoxShadow(color: Color(0x59D9774E), blurRadius: 28, offset: Offset(0, 12)),
  ];
  static const soft = [
    BoxShadow(color: Color(0x33F2A477), blurRadius: 36, offset: Offset(0, 14)),
  ];
}

/// Animated warm aurora: drifting peach/terracotta light orbs over cream.
/// Pure radial gradients (no BackdropFilter), respects reduced motion.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child, this.intensity = 1});
  final Widget child;
  final double intensity;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = !reducedMotion(context);
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = animate ? _controller.value : 0.5;
              return CustomPaint(painter: _AuroraPainter(t, widget.intensity));
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t, this.intensity);
  final double t;
  final double intensity;

  void _orb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF3E6), AppColors.cream],
        ).createShader(Offset.zero & size),
    );
    final drift = math.sin(t * math.pi * 2);
    _orb(
      canvas,
      Offset(size.width * (0.85 + 0.06 * drift), size.height * 0.02),
      size.width * 0.75,
      const Color(0xFFF2A477).withValues(alpha: 0.34 * intensity),
    );
    _orb(
      canvas,
      Offset(size.width * (0.05 - 0.04 * drift), size.height * 0.22),
      size.width * 0.6,
      const Color(0xFFF8D5BE).withValues(alpha: 0.55 * intensity),
    );
    _orb(
      canvas,
      Offset(size.width * 0.55, size.height * (0.42 + 0.03 * drift)),
      size.width * 0.5,
      const Color(0xFFFFD9A0).withValues(alpha: 0.28 * intensity),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.t != t || old.intensity != intensity;
}

/// Frosted glass panel: clipped backdrop blur + gradient border + inner
/// light. Keep these small (panels, bars) for performance.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = AppRadius.xl,
    this.blur = 22,
    this.opacity = 0.55,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final double radius;
  final double blur;
  final double opacity;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: AppGradients.glassBorder,
        boxShadow: AppGlow.soft,
      ),
      padding: const EdgeInsets.all(1.4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: _maybeBlur(
          Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.white.withValues(alpha: opacity + 0.14),
                  AppColors.white.withValues(alpha: opacity - 0.12),
                  AppColors.peach.withValues(alpha: opacity - 0.18),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _maybeBlur(Widget child) {
    if (blur <= 0) return child;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: child,
    );
  }
}

/// Primary gradient button with warm glow and press feedback.
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 58,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      onTap: widget.onPressed,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      child: AnimatedScale(
        scale: _down && !reducedMotion(context) ? 0.97 : 1,
        duration: AppMotion.fast,
        curve: AppMotion.easeOut,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            gradient: enabled ? AppGradients.primary : null,
            color: enabled ? null : AppColors.border,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: enabled ? AppGlow.terracotta : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  color: enabled ? AppColors.white : AppColors.warmGrey,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 9),
                Icon(widget.icon, color: AppColors.white, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Light sweep that periodically glides across a banner/card.
class ShineSweep extends StatefulWidget {
  const ShineSweep({
    super.key,
    required this.child,
    this.radius = AppRadius.xl,
  });
  final Widget child;
  final double radius;

  @override
  State<ShineSweep> createState() => _ShineSweepState();
}

class _ShineSweepState extends State<ShineSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  if (t >= 1) return const SizedBox.shrink();
                  return CustomPaint(painter: _ShinePainter(t));
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShinePainter extends CustomPainter {
  _ShinePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final x = -size.width * 0.4 + t * size.width * 1.9;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.white.withValues(alpha: 0),
          AppColors.white.withValues(alpha: 0.22),
          AppColors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(x, 0, size.width * 0.45, size.height));
    canvas.save();
    canvas.translate(x + size.width * 0.22, size.height / 2);
    canvas.rotate(0.32);
    canvas.translate(-(x + size.width * 0.22), -size.height / 2);
    canvas.drawRect(
      Rect.fromLTWH(
        x,
        -size.height * 0.3,
        size.width * 0.45,
        size.height * 1.6,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShinePainter old) => old.t != t;
}

/// Gradient text for headline accents.
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => AppGradients.primary.createShader(bounds),
      child: Text(text, style: style.copyWith(color: AppColors.white)),
    );
  }
}
