import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// ASOS white/grey/black gradient system: soft grey aurora orbs, glass
/// panels and gradient buttons. No BackdropFilter anywhere (audit
/// P1-31 + owner FPS verdict): panels are high-opacity gradients, orbs
/// are radial gradients, so nothing pays a blur pass during scroll.
abstract final class AppGradients {
  static const primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A3A3A), Color(0xFF111111), Color(0xFF000000)],
  );
  static const sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFBDBDBD), Color(0xFF3A3A3A), Color(0xFF111111)],
  );
  static const dark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2B2B2B), Color(0xFF111111)],
  );
  static const glassBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xE6FFFFFF),
      Color(0x66E7E7E7),
      Color(0x33FFFFFF),
      Color(0x99BDBDBD),
    ],
  );
}

abstract final class AppGlow {
  static const terracotta = [
    BoxShadow(color: Color(0x33111111), blurRadius: 14, offset: Offset(0, 6)),
  ];
  static const soft = [
    BoxShadow(color: Color(0x1A111111), blurRadius: 16, offset: Offset(0, 7)),
  ];
}

/// Animated grey aurora: drifting light orbs over white.
/// Pure radial gradients (no BackdropFilter). Audit P1-29/P2-24: the
/// controller does not run at all under reduced motion or when the
/// subtree's ticker is muted, instead of repainting every frame.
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
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldAnimate =
        !reducedMotion(context) && TickerMode.valuesOf(context).enabled;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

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
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = animate ? _controller.value : 0.5;
                return CustomPaint(
                  painter: _AuroraPainter(t, widget.intensity),
                );
              },
            ),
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
    // Audit P1-18: ASOS grey wash, warm peach/amber tints removed.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4F4F4), AppColors.cream],
        ).createShader(Offset.zero & size),
    );
    final drift = math.sin(t * math.pi * 2);
    _orb(
      canvas,
      Offset(size.width * (0.85 + 0.06 * drift), size.height * 0.02),
      size.width * 0.75,
      const Color(0xFF3A3A3A).withValues(alpha: 0.10 * intensity),
    );
    _orb(
      canvas,
      Offset(size.width * (0.05 - 0.04 * drift), size.height * 0.22),
      size.width * 0.6,
      const Color(0xFFEDEDED).withValues(alpha: 0.40 * intensity),
    );
    _orb(
      canvas,
      Offset(size.width * 0.55, size.height * (0.42 + 0.03 * drift)),
      size.width * 0.5,
      const Color(0xFFBDBDBD).withValues(alpha: 0.22 * intensity),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.t != t || old.intensity != intensity;
}

/// Glass-look panel: gradient border + high-opacity white gradient.
///
/// Audit P1-31/P2-9: the BackdropFilter blur is gone (it covered half
/// the welcome screen on the first frame). Opacity is lifted so text
/// contrast no longer depends on the photo underneath. [blur] is kept
/// only so existing call sites compile; it is ignored.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = AppRadius.xl,
    this.blur = 0,
    this.opacity = 0.55,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final double radius;

  /// Ignored: no backdrop blur is applied (see class doc).
  final double blur;
  final double opacity;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top = (opacity + 0.34).clamp(0.0, 0.96);
    final mid = (opacity + 0.22).clamp(0.0, 0.92);
    final bottom = (opacity + 0.14).clamp(0.0, 0.90);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: AppGradients.glassBorder,
        boxShadow: AppGlow.soft,
      ),
      padding: const EdgeInsets.all(1.4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.white.withValues(alpha: top),
                AppColors.white.withValues(alpha: mid),
                AppColors.peach.withValues(alpha: bottom),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Primary gradient button with press feedback.
///
/// Audit P1-1/P1-2/P1-3: real button semantics with enabled state,
/// keyboard focus + Enter/Space activation, pointer cursor, minimum
/// 48dp height, and a visible disabled icon/label (was white icon on
/// light grey).
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = AppSpacing.buttonHeight,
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
    final foreground = enabled ? AppColors.white : AppColors.warmGrey;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: enabled ? () => setState(() => _down = false) : null,
          child: AnimatedScale(
            scale: _down && !reducedMotion(context) ? 0.97 : 1,
            duration: AppMotion.fast,
            curve: AppMotion.easeOut,
            child: Container(
              height: math.max(48, widget.height),
              constraints: const BoxConstraints(minWidth: 48),
              decoration: BoxDecoration(
                gradient: enabled ? AppGradients.primary : null,
                color: enabled ? null : AppColors.peach,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: enabled ? AppGlow.terracotta : null,
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    if (widget.icon != null) ...[
                      const SizedBox(width: 9),
                      Icon(widget.icon, color: foreground, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Audit P2-15: ShineSweep and GradientText were unused anywhere in
// lib/ or test/ (grep-verified) and have been removed.
