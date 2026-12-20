import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'common.dart';

/// Global key attached to the visible cart icon (header or app bar) so the
/// signature add-to-cart animation knows where to land.
final cartIconKey = GlobalKey();

/// Signature add-to-cart animation (new design, owner order).
///
/// Product image forms a card, folds into a bag (squash + handle),
/// arcs smoothly up into the cart, and the cart pulses on landing.
/// Transform + opacity only, for 60fps on phone web.
void flyToCart(
  BuildContext context, {
  required String imageSource,
  required Rect fromRect,
}) {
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
    duration: const Duration(milliseconds: 1500),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static double _phase(double v, double a, double b) =>
      Curves.easeInOutCubic.transform(((v - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final start = widget.from.center;
    final end = widget.to;
    final control = Offset(
      (start.dx + end.dx) / 2,
      math.max(40.0, math.min(start.dy, end.dy) - 120),
    );
    const baseSize = 120.0;
    final startScale =
        (widget.from.shortestSide.clamp(130.0, 190.0)) / baseSize;

    // New design (owner order): product image forms a card, folds
    // into a bag (squash + handle fades in), arcs up into the cart,
    // cart pulses on landing. Transform + opacity only per frame
    // (60fps): one RepaintBoundary image, no blur/shadow animation.
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final v = _controller.value;
          final form = _phase(v, 0, 0.18); // card forms + lifts
          final fold = _phase(v, 0.18, 0.42); // folds into bag
          final fly = _phase(v, 0.42, 0.92); // arc to cart
          final pulse = _phase(v, 0.92, 1); // cart pulse

          final a = Offset.lerp(start, control, fly)!;
          final b = Offset.lerp(control, end, fly)!;
          var pos = Offset.lerp(a, b, fly)!;
          pos = pos.translate(0, -14 * form * (1 - fly));

          final scale = startScale * (0.92 + 0.13 * form) * (1 - 0.82 * fly);
          final scaleX = scale * (1 - 0.38 * fold);
          final scaleY = scale * (1 - 0.15 * fold);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Landing pulse ring + bag pop at the cart.
              if (pulse > 0)
                Positioned(
                  left: end.dx - 26,
                  top: end.dy - 26,
                  child: Opacity(
                    opacity: (1 - pulse).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.5 + 1.1 * pulse,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.charcoal,
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Transform.translate(
                offset: Offset(pos.dx - baseSize / 2, pos.dy - 80),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                  child: Opacity(
                    opacity: (1 - pulse).clamp(0.0, 1.0),
                    // Bounds include the bag handle (opacity layers
                    // clip negative offsets, so it lives inside).
                    child: SizedBox(
                      width: baseSize,
                      height: 160,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned(bottom: 0, child: child!),
                          // Bag icon: appears as the card folds.
                          Positioned(
                            top: 0,
                            child: Opacity(
                              opacity: fold,
                              child: Container(
                                width: 64,
                                height: 40,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.charcoal,
                                    width: 7,
                                  ),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(32),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: SizedBox(
          width: baseSize,
          height: baseSize,
          child: RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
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
