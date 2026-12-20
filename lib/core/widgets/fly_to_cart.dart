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
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final screen = MediaQuery.sizeOf(context);
  // Fallback = floating bag button position (collapsed home header
  // translates its cart icon off-screen; flying there looked broken).
  var cartCenter = Offset(screen.width - 36, 32);
  final cartContext = cartIconKey.currentContext;
  final cartBox = cartContext?.findRenderObject() as RenderBox?;
  if (cartBox != null && cartBox.hasSize) {
    final c = cartBox.localToGlobal(cartBox.size.center(Offset.zero));
    if (c.dx > 0 && c.dx < screen.width && c.dy > 0 && c.dy < screen.height) {
      cartCenter = c;
    }
  }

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
    duration: const Duration(milliseconds: 1100),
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
    final control = Offset(
      (start.dx + end.dx) / 2,
      math.max(40.0, math.min(start.dy, end.dy) - 220),
    );
    const baseSize = 120.0;
    final startScale =
        (widget.from.shortestSide.clamp(130.0, 200.0)) / baseSize;

    // Lightweight flight: one fixed-size image, transform-only per frame
    // (translate + scale). No trail, ring, shadow or fold oscillation —
    // those caused hang/lag on phone web.
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          final a = Offset.lerp(start, control, t)!;
          final b = Offset.lerp(control, end, t)!;
          final pos = Offset.lerp(a, b, t)!;
          final scale = startScale * (1 - 0.88 * t);
          // Packing fold: cloth folds in during first half, light transform.
          final fold = 1 - 0.35 * math.sin((t / 0.5).clamp(0.0, 1.0) * math.pi);
          return Transform.translate(
            offset: Offset(pos.dx - baseSize / 2, pos.dy - baseSize / 2),
            child: Transform.rotate(
              angle: -0.12 * math.sin(t * math.pi),
              child: Transform.scale(
                scaleX: scale * fold,
                scaleY: scale,
                child: child,
              ),
            ),
          );
        },
        child: SizedBox(
          width: baseSize,
          height: baseSize,
          child: RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.white, width: 3),
                boxShadow: AppShadows.soft,
              ),
              clipBehavior: Clip.antiAlias,
              child: ShopImage(source: widget.imageSource),
            ),
          ),
        ),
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
    this.flyTarget = false,
  });
  final int count;
  final int pulse;
  final VoidCallback onTap;
  final bool flyTarget;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: flyTarget ? cartIconKey : null,
      onPressed: onTap,
      tooltip: 'Bag',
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
