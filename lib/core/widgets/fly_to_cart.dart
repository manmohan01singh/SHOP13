import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'bag_data.dart';
import 'common.dart';

/// Global key attached to the visible cart icon (header or app bar) so the
/// signature add-to-cart animation knows where to land.
final cartIconKey = GlobalKey();

/// Fires the exact frame the flying bag reaches the cart icon.
/// The badge count only increments on this signal (owner order:
/// "bag jdo cart wale icon kol pahunche odo hi plus krna"),
/// never on a guessed timer.
final cartLanding = ValueNotifier<int>(0);
bool _flyActive = false;

// Decoded once: base64Decode in build() every frame janked the
// flight and could leave the bag blank.
final Uint8List _bagABytes = base64Decode(manjitBagABase64);
final Uint8List _bagBBytes = base64Decode(manjitBagBBase64);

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
  // Precache both owner bags so the first flight is never blank.
  precacheImage(MemoryImage(_bagABytes), context);
  precacheImage(MemoryImage(_bagBBytes), context);
  // Keep the whole scene on screen even if the tapped card is
  // half scrolled off — an off-screen start looked like no animation.
  final sceneCenter = Offset(
    fromRect.center.dx.clamp(90.0, screen.width - 90.0),
    fromRect.center.dy.clamp(280.0, screen.height - 300.0),
  );
  final sceneRect = Rect.fromCenter(
    center: sceneCenter,
    width: fromRect.width,
    height: fromRect.height,
  );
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
  late Timer safety;
  entry = OverlayEntry(
    builder: (context) => _FlyingProduct(
      imageSource: imageSource,
      from: sceneRect,
      to: cartCenter,
      onDone: () {
        safety.cancel();
        _flyActive = false;
        if (entry.mounted) entry.remove();
      },
    ),
  );
  _flyActive = true;
  overlay.insert(entry);
  // Safety: never leave a ghost entry behind.
  safety = Timer(const Duration(milliseconds: 3000), () {
    _flyActive = false;
    if (entry.mounted) entry.remove();
  });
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
  final Uint8List _bagBytes = math.Random().nextBool()
      ? _bagABytes
      : _bagBBytes;

  bool _landed = false;
  late final AnimationController _controller =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2800),
        )
        ..addListener(() {
          // Fly phase ends at 0.92: bag is at the cart icon.
          if (!_landed && _controller.value >= 0.92) {
            _landed = true;
            cartLanding.value++;
          }
        })
        ..forward().whenComplete(widget.onDone);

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
          final slide = Curves.easeOutQuint.transform(
            (v / 0.24).clamp(0.0, 1.0),
          ); // bag slides L->R, fast then glides to stop
          final roll = _phase(v, 0.3, 0.58); // cloth rolls in
          final settle = _phase(v, 0.58, 0.7);
          final fly = Curves.easeInOutQuart.transform(
            ((v - 0.7) / 0.25).clamp(0.0, 1.0),
          );
          final pulse = _phase(v, 0.95, 1);

          final a = Offset.lerp(start, control, fly)!;
          final b = Offset.lerp(control, end, fly)!;
          final pos = Offset.lerp(a, b, fly)!;
          // Gentle settle: tiny squash-and-stretch, no cartoon bounce.
          final squash = math.sin(settle * math.pi);
          final scale = (1 + 0.03 * squash) * (1 - 0.86 * fly);
          final bagX = -210 * (1 - slide) + 5 * math.sin(slide * math.pi);
          final bagTilt =
              -0.05 * (1 - slide) + 0.012 * math.sin(settle * math.pi * 2);

          // Cloth roll: rotates and squashes as it sinks behind
          // the bag front, like rolling a garment into the bag.
          // Natural roll: cloth arcs in from the right, turning
          // as it sinks behind the bag front.
          final clothX = 52 * (1 - roll);
          final clothY = -92 + 104 * roll - 16 * math.sin(roll * math.pi);
          final clothAngle = 0.22 - 1.05 * roll;
          final clothScaleY = 1 - 0.5 * roll;
          final clothScaleX = 1 - 0.2 * roll;
          final clothIn = _phase(v, 0.2, 0.3);
          final clothOpacity = (clothIn * (1 - _phase(v, 0.52, 0.6))).clamp(
            0.0,
            1.0,
          );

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
                      height: 280,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          // Cloth rolling into the bag (behind front).
                          Positioned(
                            top: 66,
                            child: Transform.translate(
                              offset: Offset(clothX, clothY),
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
                                child: Image.memory(
                                  _bagBytes,
                                  gaplessPlayback: true,
                                  cacheWidth: 640,
                                  filterQuality: FilterQuality.high,
                                  width: 170,
                                  height: 212,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 170,
                                    height: 212,
                                    color: AppColors.charcoal,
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
          width: 104,
          height: 104,
          child: RepaintBoundary(
            // No white border/card: the cloth itself goes into
            // the bag, not a framed photo (owner order).
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: ShopImage(source: widget.imageSource),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cart icon with a bouncing count badge. Count increases are
/// shown only after the bag lands (~2.35s), never instantly;
/// decreases (removing items) show immediately.
class CartIconButton extends StatefulWidget {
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
  State<CartIconButton> createState() => _CartIconButtonState();
}

class _CartIconButtonState extends State<CartIconButton> {
  late int _shown = widget.count;
  int _pulseKey = 0;

  void _onLanding() {
    if (!mounted || widget.count <= _shown) return;
    setState(() {
      _shown = widget.count;
      _pulseKey++;
    });
  }

  @override
  void initState() {
    super.initState();
    cartLanding.addListener(_onLanding);
  }

  @override
  void dispose() {
    cartLanding.removeListener(_onLanding);
    super.dispose();
  }

  @override
  void didUpdateWidget(CartIconButton old) {
    super.didUpdateWidget(old);
    if (widget.count > _shown && !_flyActive) {
      // No flight running (first paint / back navigation): fresh.
      _shown = widget.count;
    } else if (widget.count > _shown) {
      // Fallback only if no flight ever lands (e.g. add from a
      // page without animation): show after 3.4s, never instantly.
      final target = widget.count;
      Future<void>.delayed(const Duration(milliseconds: 3400), () {
        if (!mounted || widget.count != target || _shown >= target) return;
        setState(() {
          _shown = target;
          _pulseKey++;
        });
      });
    } else if (widget.count < _shown) {
      _shown = widget.count;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _shown;
    return IconButton(
      key: widget.flyTarget ? cartIconKey : null,
      onPressed: widget.onTap,
      tooltip: 'Bag',
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 26),
          if (count > 0)
            Positioned(
              right: -4,
              top: -7,
              child: TweenAnimationBuilder<double>(
                key: ValueKey(_pulseKey),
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
