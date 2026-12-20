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
  // Owner bags: either one, chosen once per flight.
  final String _bagAsset = math.Random().nextBool()
      ? 'assets/images/manjit-bag-a.png'
      : 'assets/images/manjit-bag-b.png';

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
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

    // Owner design v4 (bag reference): the straight-front Manjit
    // store bag slides in fast from the left, the cloth rolls into
    // the bag, then the bag flies up to the cart and it pulses.
    // Transform + opacity only (60fps).
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final v = _controller.value;
          final slide = Curves.easeOutCubic.transform(
            (v / 0.25).clamp(0.0, 1.0),
          ); // bag slides L->R with speed
          final roll = _phase(v, 0.25, 0.55); // cloth rolls in
          final settle = _phase(v, 0.55, 0.66);
          final fly = _phase(v, 0.66, 0.95);
          final pulse = _phase(v, 0.95, 1);

          final a = Offset.lerp(start, control, fly)!;
          final b = Offset.lerp(control, end, fly)!;
          final pos = Offset.lerp(a, b, fly)!;
          final bounce = 1 + 0.07 * math.sin(settle * math.pi);
          final scale = bounce * (1 - 0.86 * fly);
          final bagX = -200 * (1 - slide);
          final bagTilt = -0.06 * (1 - slide);

          // Cloth roll: rotates and squashes as it sinks behind
          // the bag front, like rolling a garment into the bag.
          final clothY = -86 + 96 * roll;
          final clothAngle = -1.15 * roll;
          final clothScaleY = 1 - 0.55 * roll;
          final clothScaleX = 1 - 0.25 * roll;
          final clothOpacity = (1 - _phase(v, 0.5, 0.58)).clamp(0.0, 1.0);

          return Stack(
            clipBehavior: Clip.none,
            children: [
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
                offset: Offset(pos.dx - 80, pos.dy - 120),
                child: Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: (1 - pulse).clamp(0.0, 1.0),
                    child: SizedBox(
                      width: 160,
                      height: 240,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          // Cloth rolling into the bag (behind front).
                          Positioned(
                            top: 66,
                            child: Transform.translate(
                              offset: Offset(0, clothY),
                              child: Transform.rotate(
                                angle: clothAngle,
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.diagonal3Values(
                                    clothScaleX,
                                    clothScaleY,
                                    1,
                                  ),
                                  child: Opacity(
                                    opacity: clothOpacity,
                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Manjit store bag, straight front,
                          // transparent background, slides in.
                          Positioned(
                            top: 74,
                            child: Transform.translate(
                              offset: Offset(bagX, 0),
                              child: Transform.rotate(
                                angle: bagTilt,
                                child: Image.asset(
                                  _bagAsset,
                                  width: 128,
                                  height: 161,
                                  fit: BoxFit.contain,
                                  cacheWidth: 320,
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
          width: 104,
          height: 104,
          child: RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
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
