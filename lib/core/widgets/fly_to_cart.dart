import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'common.dart';

/// Global key attached to the visible cart icon (header or app bar) so the
/// signature add-to-cart animation knows where to land.
final cartIconKey = GlobalKey();

/// Signature add-to-cart animation.
///
/// The product image lifts from where it was tapped, folds in on itself
/// (scaleX oscillation + growing corner radius, like cloth being folded),
/// arcs along a curved path to the cart icon, and shrinks into it. The
/// cart badge bounce is driven separately by ShopState.cartPulse.
void flyToCart(
  BuildContext context, {
  required String imageSource,
  required Rect fromRect,
}) {
  if (reducedMotion(context)) return;
  final cartContext = cartIconKey.currentContext;
  final overlay = Overlay.maybeOf(context);
  if (cartContext == null || overlay == null) return;
  final cartBox = cartContext.findRenderObject() as RenderBox?;
  if (cartBox == null || !cartBox.hasSize) return;
  final cartCenter = cartBox.localToGlobal(cartBox.size.center(Offset.zero));

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _FlyingProduct(
      imageSource: imageSource,
      from: fromRect,
      to: cartCenter,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

/// Convenience: fly from the centre of [sourceContext]'s render box.
void flyToCartFrom(BuildContext sourceContext, String imageSource) {
  final box = sourceContext.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) return;
  final topLeft = box.localToGlobal(Offset.zero);
  flyToCart(
    sourceContext,
    imageSource: imageSource,
    fromRect: topLeft & box.size,
  );
}

class _FlyingProduct extends StatefulWidget {
  const _FlyingProduct({
    required this.imageSource,
    required this.from,
    required this.to,
    required this.onDone,
  });
  final String imageSource;
  final Rect from;
  final Offset to;
  final VoidCallback onDone;

  @override
  State<_FlyingProduct> createState() => _FlyingProductState();
}

class _FlyingProductState extends State<_FlyingProduct>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.flyToCart,
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.from.center;
    final end = widget.to;
    // Control point lifts the arc above both endpoints.
    final control = Offset(
      (start.dx + end.dx) / 2,
      math.min(start.dy, end.dy) - 140,
    );
    final startSize = widget.from.shortestSide.clamp(96.0, 190.0);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final raw = _controller.value;
          final t = Curves.easeInOutCubic.transform(raw);
          // Quadratic bezier position.
          final a = Offset.lerp(start, control, t)!;
          final b = Offset.lerp(control, end, t)!;
          final pos = Offset.lerp(a, b, t)!;

          // Fold: cloth folds in half twice during the first 55% of flight.
          final foldPhase = (raw / 0.55).clamp(0.0, 1.0);
          final fold = 1 - 0.45 * math.sin(foldPhase * math.pi * 2).abs();
          final size = startSize * (1 - 0.78 * t);
          final radius = 18 + 60 * t;
          final rotation = -0.18 * math.sin(raw * math.pi);
          final opacity = raw > 0.88 ? (1 - (raw - 0.88) / 0.12) : 1.0;

          return Stack(
            children: [
              // Soft trail of fading dots behind the flying garment.
              for (var i = 1; i <= 5; i++)
                Builder(
                  builder: (context) {
                    final tt = Curves.easeInOutCubic.transform(
                      (raw - i * 0.045).clamp(0.0, 1.0),
                    );
                    final aa = Offset.lerp(start, control, tt)!;
                    final bb = Offset.lerp(control, end, tt)!;
                    final pp = Offset.lerp(aa, bb, tt)!;
                    final dotSize = 14.0 - i * 2;
                    return Positioned(
                      left: pp.dx - dotSize / 2,
                      top: pp.dy - dotSize / 2,
                      child: Container(
                        width: dotSize,
                        height: dotSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.softOrange.withValues(
                            alpha: (0.5 - i * 0.08).clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              // Landing ring pulse around the bag icon.
              if (raw > 0.82)
                Positioned(
                  left: end.dx - 26 - (raw - 0.82) * 90,
                  top: end.dy - 26 - (raw - 0.82) * 90,
                  child: Container(
                    width: 52 + (raw - 0.82) * 180,
                    height: 52 + (raw - 0.82) * 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.terracotta.withValues(
                          alpha: ((1 - raw) / 0.18).clamp(0.0, 1.0) * 0.8,
                        ),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: pos.dx - size / 2,
                top: pos.dy - size / 2,
                width: size,
                height: size * 1.18,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: rotation,
                    child: Transform.scale(
                      scaleX: fold,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          boxShadow: AppShadows.soft,
                          border: Border.all(color: AppColors.white, width: 3),
                        ),
                        child: ShopImage(
                          source: widget.imageSource,
                          borderRadius: BorderRadius.circular(radius),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Cart icon with a bouncing count badge (bounces when [pulse] changes).
class CartIconButton extends StatelessWidget {
  const CartIconButton({
    super.key,
    required this.count,
    required this.pulse,
    required this.onTap,
  });
  final int count;
  final int pulse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: cartIconKey,
      onPressed: onTap,
      tooltip: 'Cart',
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 26),
          if (count > 0)
            Positioned(
              right: -7,
              top: -7,
              child: TweenAnimationBuilder<double>(
                key: ValueKey(pulse),
                tween: Tween(begin: 1.55, end: 1),
                duration: const Duration(milliseconds: 480),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.terracotta,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.cream, width: 1.5),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
