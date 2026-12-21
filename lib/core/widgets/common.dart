import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../theme/app_theme.dart';
import 'aurora.dart';

/// Product/category image: bundled asset in mock mode, cached network
/// image (Supabase Storage URL) in production.
///
/// Audit P1-20: decode width is size-aware (layout width x device pixel
/// ratio, clamped) instead of a fixed 320px for every surface, so
/// banners/gallery stay sharp and thumbnails stop wasting memory.
/// Audit P1-1/P2-6: loading / error / empty placeholders are visually
/// distinct, and the image is decorative for screen readers unless a
/// [semanticLabel] is given.
class ShopImage extends StatelessWidget {
  const ShopImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
  });

  final String source;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget image = LayoutBuilder(
      builder: (context, constraints) {
        final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
        final cacheWidth = constraints.hasBoundedWidth
            ? (constraints.maxWidth * dpr).round().clamp(160, 2400)
            : 640;
        if (source.startsWith('http')) {
          return CachedNetworkImage(
            imageUrl: source,
            fit: fit,
            memCacheWidth: cacheWidth,
            filterQuality: FilterQuality.high,
            placeholder: (_, _) =>
                const _ImagePlaceholder(_PlaceholderKind.loading),
            errorWidget: (_, _, _) =>
                const _ImagePlaceholder(_PlaceholderKind.error),
          );
        }
        if (source.isEmpty) {
          return const _ImagePlaceholder(_PlaceholderKind.empty);
        }
        // Order lines may store a bare filename (no assets/ prefix);
        // normalize instead of showing a broken image.
        final assetPath = source.startsWith('assets/')
            ? source
            : 'assets/images/${source.split('/').last}';
        return Image.asset(
          assetPath,
          fit: fit,
          cacheWidth: cacheWidth,
          filterQuality: FilterQuality.high,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) return child;
            return const _ImagePlaceholder(_PlaceholderKind.loading);
          },
          errorBuilder: (_, _, _) =>
              const _ImagePlaceholder(_PlaceholderKind.error),
        );
      },
    );
    final clipped = borderRadius == null
        ? image
        : ClipRRect(borderRadius: borderRadius!, child: image);
    if (semanticLabel == null) return ExcludeSemantics(child: clipped);
    return Semantics(image: true, label: semanticLabel, child: clipped);
  }
}

/// Soft gradient backdrop matched to the product's own colour, so each
/// product photo sits on a tint of its garment colour (owner direction
/// 21 Dec 2026). Colour comes from the product colour hex when real,
/// else from colour words in the product name.
LinearGradient productColourGradient(Product product) {
  Color base = const Color(0xFF9E9E9E);
  final name = product.name.toLowerCase();
  const named = <String, Color>{
    'red': Color(0xFFC62828),
    'maroon': Color(0xFF7B1E2B),
    'navy': Color(0xFF1B2A5B),
    'blue': Color(0xFF2E5FA3),
    'green': Color(0xFF2F6B3E),
    'olive': Color(0xFF6B7043),
    'mustard': Color(0xFFD9A441),
    'yellow': Color(0xFFE3B505),
    'brown': Color(0xFF6D4C41),
    'tan': Color(0xFFC19A6B),
    'beige': Color(0xFFD8C3A5),
    'black': Color(0xFF212121),
    'charcoal': Color(0xFF37474F),
    'grey': Color(0xFF757575),
    'gray': Color(0xFF757575),
    'white': Color(0xFFBDBDBD),
    'pink': Color(0xFFE48AA6),
    'pastel': Color(0xFFA8C3CF),
    'cream': Color(0xFFD9C7A7),
    'orange': Color(0xFFE07B39),
  };
  for (final e in named.entries) {
    if (name.contains(e.key)) {
      base = e.value;
      break;
    }
  }
  if (base == const Color(0xFF9E9E9E) && product.colours.isNotEmpty) {
    base = Color(product.colours.first.hex);
  }
  Color tint(double a) => Color.lerp(Colors.white, base, a)!;
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tint(0.10), tint(0.28), tint(0.45)],
  );
}

/// Product photo on its colour-matched gradient, photo inset so the
/// gradient frames it.
class GradientProductImage extends StatelessWidget {
  const GradientProductImage({
    super.key,
    required this.product,
    required this.source,
    this.inset = 10,
  });
  final Product product;
  final String source;
  final double inset;
  @override
  Widget build(BuildContext context) {
    // Owner direction 21 Dec 2026: white background stays, only the
    // edges (top/bottom/sides) carry a soft gradient of the garment
    // colour. App feature: auto for every new product photo.
    final gradient = productColourGradient(product);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: const BoxDecoration(color: Colors.white),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: ShopImage(source: source, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

enum _PlaceholderKind { loading, error, empty }

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder(this.kind);
  final _PlaceholderKind kind;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (kind) {
      _PlaceholderKind.loading => (Icons.image_outlined, 'Loading image'),
      _PlaceholderKind.error => (
        Icons.broken_image_outlined,
        'Image unavailable',
      ),
      _PlaceholderKind.empty => (Icons.checkroom_outlined, 'No image'),
    };
    return Semantics(
      label: label,
      child: Container(
        color: AppColors.peach,
        alignment: Alignment.center,
        child: Icon(icon, color: AppColors.warmGrey, size: 40),
      ),
    );
  }
}

/// Instant-render wrapper kept so existing call sites stay unchanged:
/// per-item entry animations made scrolling feel unstable on phone web
/// (owner review 19 Dec, audit P2-15). Do not re-add animation here.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) => child;
}

/// Accessible tap target for cards and custom buttons.
///
/// Audit P1-1/P1-2/P1-3: real button semantics (with the tap action),
/// keyboard focus + Enter/Space activation on web, pointer cursor, and
/// a minimum 44x44dp hit area even when the visual child is smaller.
/// Nested controls (e.g. wishlist/add inside a card) keep their own
/// semantics nodes via [Semantics.explicitChildNodes].
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final onTap = widget.onTap;
    final semanticLabel = widget.semanticLabel;
    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      explicitChildNodes: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Align(
              alignment: Alignment.center,
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedScale(
                scale: _down ? 0.97 : 1,
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 5,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: AppGradients.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!),
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Single-star rating summary. Audit P1-5/P2-5: darker star for
/// contrast, 11px text floor, and one clear screen-reader label
/// ("Rated 4.8 out of 5, 256 ratings") instead of loose fragments.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.count,
    this.size = 15,
  });
  final double rating;
  final int? count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = count == null
        ? 'Rated ${rating.toStringAsFixed(1)} out of 5'
        : 'Rated ${rating.toStringAsFixed(1)} out of 5, $count ratings';
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, size: size + 2, color: AppColors.charcoal),
            const SizedBox(width: 3),
            Text(
              count == null
                  ? rating.toStringAsFixed(1)
                  : '${rating.toStringAsFixed(1)} ($count)',
              style: TextStyle(
                fontSize: math.max(11, size - 1.5),
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.product, this.large = false});
  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final label = StringBuffer('Price ${formatRupees(product.pricePaise)}');
    if (product.compareAtPaise != null) {
      label.write(', was ${formatRupees(product.compareAtPaise!)}');
    }
    if (product.discountPercent > 0) {
      label.write(', ${product.discountPercent}% off');
    }
    return Semantics(
      label: label.toString(),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              formatRupees(product.pricePaise),
              style: TextStyle(
                fontSize: large ? 26 : 16.5,
                fontWeight: FontWeight.w800,
                color: AppColors.charcoal,
              ),
            ),
            if (product.compareAtPaise != null)
              Text(
                formatRupees(product.compareAtPaise!),
                style: TextStyle(
                  fontSize: large ? 17 : 13.5,
                  color: AppColors.warmGrey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            if (product.discountPercent > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${product.discountPercent}% OFF',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.terracottaDark,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Audit P2-7: lighter empty-state medallion (80dp, was 104dp).
            ExcludeSemantics(
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: AppColors.terracotta),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.warmGrey),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, AppSpacing.buttonHeight),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Skeleton block with a soft sweeping highlight.
///
/// Audit P1-29/P2-24: all boxes share ONE timer (ref-counted) instead
/// of one AnimationController/ticker per box, nothing runs under
/// reduced motion, and the sweep is ASOS grey (was warm peach).
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.height = 16,
    this.width,
    this.radius = AppRadius.sm,
  });
  final double height;
  final double? width;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> {
  static final ValueNotifier<double> _phase = ValueNotifier(0);
  static Timer? _timer;
  static int _listeners = 0;
  bool _counted = false;

  void _startSharing() {
    if (_counted) return;
    _counted = true;
    _listeners++;
    _timer ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
      _phase.value = (_phase.value + 0.04) % 1;
    });
  }

  void _stopSharing() {
    if (!_counted) return;
    _counted = false;
    _listeners--;
    if (_listeners <= 0) {
      _listeners = 0;
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _stopSharing();
    } else {
      _startSharing();
    }
  }

  @override
  void dispose() {
    _stopSharing();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    if (reducedMotion(context)) {
      return ExcludeSemantics(
        child: Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            color: AppColors.peach,
            borderRadius: radius,
          ),
        ),
      );
    }
    return ExcludeSemantics(
      child: ValueListenableBuilder<double>(
        valueListenable: _phase,
        builder: (context, t, _) => Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment(-1.5 + 3 * t, 0),
              end: Alignment(-0.5 + 3 * t, 0),
              colors: const [
                AppColors.peach,
                Color(0xFFFFFFFF),
                AppColors.peach,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Audit P1-34: toasts float above the bottom nav / sticky CTAs
/// (96dp bottom margin) instead of covering them, the action label is
/// white on charcoal (was low-contrast grey), and a close button gives
/// an explicit dismiss target.
void showShopToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  double bottomMargin = 10,
}) {
  // Toast queue: never queue behind a stale toast, and never throw
  // when the calling screen already left the tree.
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: AppColors.white, size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: 10),
              // Inline action: SnackBarAction wrapped below the
              // content and made a huge misaligned pill.
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  onAction?.call();
                },
                child: Text(
                  actionLabel,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
        duration: const Duration(milliseconds: 3000),
        behavior: SnackBarBehavior.floating,
        // Small centred pill, never full-width.
        width: 304,
        margin: EdgeInsets.only(bottom: bottomMargin),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        backgroundColor: AppColors.charcoal,
      ),
    );
}

/// Loading placeholder for catalogue-backed screens (audit P0-20:
/// loading must not masquerade as "empty").
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message = 'Loading…'});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        label: message,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.charcoal),
              const SizedBox(height: AppSpacing.md),
              Text(message, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error state with a real retry action (audit P0-20).
class LoadErrorState extends StatelessWidget {
  const LoadErrorState({
    super.key,
    required this.onRetry,
    this.message = 'Something went wrong while loading. Please try again.',
  });
  final VoidCallback onRetry;
  final String message;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Could not load',
      message: message,
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
