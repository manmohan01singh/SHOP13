import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Select only rendered slices (audit P0-4).
    final user = ref.watch(shopProvider.select((s) => s.user));
    final orders = ref.watch(shopProvider.select((s) => s.orders));
    final addresses = ref.watch(shopProvider.select((s) => s.addresses));
    final wishlistIds = ref.watch(shopProvider.select((s) => s.wishlist));
    final wishlistProducts = ref.watch(productsProvider).value ?? const [];
    final wishlistCount = wishlistProducts
        .where((p) => wishlistIds.contains(p.id))
        .length;
    final cartCount = ref.watch(shopProvider.select((s) => s.cartCount));
    final location = ref.watch(shopProvider.select((s) => s.location));
    final notificationsOn = ref.watch(
      shopProvider.select((s) => s.notificationsOn),
    );
    // Audit P0-21: seeded sample order/address must never look like the
    // guest's own data.
    final hasSampleOrder = orders.any((o) => o.id == 'order-sample');
    final hasSampleAddress = addresses.any(
      (a) => a.id == 'addr-home' || a.label.toLowerCase().contains('sample'),
    );

    return ListView(
      // Extra bottom padding so Log out clears the floating nav (P0-14).
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.page,
        AppSpacing.page,
        144,
      ),
      children: [
        // Editorial header, no card (owner rebuild): avatar + name on
        // white, sign-in pill under, demo note as plain small text.
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.charcoal,
              child: Text(
                (user?.name ?? 'G').characters.first.toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name ?? 'Guest shopper',
                    maxLines: 2,
                    softWrap: true,
                    style: const TextStyle(
                      color: AppColors.charcoal,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user == null
                        ? 'Sign in for orders, tracking and saved addresses'
                        : '${user.phone}${user.email == null ? '' : ' · ${user.email}'}',
                    style: const TextStyle(
                      color: AppColors.warmGrey,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (user == null)
              FilledButton(
                onPressed: () => context.go('/auth'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                child: const Text('Sign in'),
              ),
          ],
        ),
        if (AppConfig.mockMode && (hasSampleOrder || hasSampleAddress)) ...[
          const SizedBox(height: AppSpacing.md),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: AppColors.warmGrey),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Demo: sample order/address below are examples, not yours.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.warmGrey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        // One divided quick strip instead of three separate cards.
        Container(
          decoration: BoxDecoration(
            color: AppColors.peach,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              _StatCard(
                icon: Icons.receipt_long_outlined,
                value: '${orders.length}',
                label: 'Orders',
                onTap: () => context.push('/orders'),
              ),
              const _StripDivider(),
              _StatCard(
                icon: Icons.favorite_border,
                value: '$wishlistCount',
                label: 'Wishlist',
                onTap: () => context.go('/wishlist'),
              ),
              const _StripDivider(),
              _StatCard(
                icon: Icons.shopping_bag_outlined,
                value: '$cartCount',
                label: 'In bag',
                onTap: () => context.go('/cart'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _SectionLabel('My account'),
        const SizedBox(height: AppSpacing.md),
        _MenuTile(
          icon: Icons.receipt_long_outlined,
          title: 'Order history',
          subtitle: hasSampleOrder
              ? 'Includes 1 sample order (demo)'
              : 'Track and review past orders',
          onTap: () => context.push('/orders'),
        ),
        _MenuTile(
          icon: Icons.location_on_outlined,
          title: 'Saved addresses',
          subtitle:
              '${addresses.length} saved${hasSampleAddress ? ' (sample)' : ''} · $location',
          onTap: () => _showAddresses(context, ref),
        ),
        _MenuTile(
          icon: Icons.local_offer_outlined,
          title: 'Coupons & offers',
          subtitle: 'Offers and coupon codes',
          onTap: () => _showCoupons(context, ref),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _SectionLabel('Settings'),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(
              Icons.notifications_none_outlined,
              color: AppColors.charcoal,
            ),
            title: const Text(
              'Order & offer notifications',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              AppConfig.mockMode
                  ? 'Demo: no notifications are sent yet'
                  : 'Updates when your order status changes',
            ),
            value: notificationsOn,
            activeThumbColor: AppColors.charcoal,
            onChanged: (value) =>
                ref.read(shopProvider.notifier).setNotifications(value),
          ),
        ),
        const SizedBox(height: 12),
        if (AppConfig.mockMode || user != null)
          _MenuTile(
            icon: Icons.storefront_outlined,
            title: 'Store owner dashboard',
            subtitle: AppConfig.mockMode
                ? 'Demo admin — sample data, this device only'
                : 'Manage products, orders and offers',
            onTap: () => context.push('/admin'),
          ),
        _MenuTile(
          icon: Icons.help_outline,
          leading: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.charcoal, width: 1.8),
            ),
            child: const Text(
              '?',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.charcoal,
                height: 1,
              ),
            ),
          ),
          title: 'Help & support',
          subtitle: 'Delivery, returns and sizing help',
          onTap: () => _showHelp(context),
        ),
        if (user != null) ...[
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Log out?'),
                  content: const Text(
                    'Your bag, wishlist, orders and addresses on this device will be cleared. You can sign in again anytime.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              ref.read(shopProvider.notifier).signOut();
              showShopToast(context, 'Signed out. See you soon!');
              context.go('/home');
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              minimumSize: const Size.fromHeight(54),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Text(
            AppConfig.mockMode
                ? 'Manjit Collections · Demo build'
                : 'Manjit Collections · Wear the everyday, beautifully.',
            style: TextStyle(color: AppColors.warmGrey, fontSize: 13),
          ),
        ),
      ],
    );
  }

  void _showAddresses(BuildContext context, WidgetRef ref) {
    final shop = ref.read(shopProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saved addresses',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              if (shop.addresses.isEmpty)
                const Text('No saved addresses yet. Add one at checkout.'),
              for (final address in shop.addresses)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.home_outlined,
                    color: AppColors.charcoal,
                  ),
                  title: Text(
                    '${address.label} · ${address.name}'
                    '${address.id == 'addr-home' ? ' (sample)' : ''}',
                  ),
                  subtitle: Text('${address.summary}\n${address.phone}'),
                  isThreeLine: true,
                ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _addAddress(context, ref);
                  },
                  child: const Text('Add new address'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addAddress(BuildContext context, WidgetRef ref) {
    final label = TextEditingController(text: 'Home');
    final name = TextEditingController();
    final phone = TextEditingController();
    final line = TextEditingController();
    final city = TextEditingController(text: 'Firozpur');
    final pin = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: label,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Label (Home / Work)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: name,
                autofocus: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                maxLength: 10,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  hintText: '10-digit number',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: line,
                decoration: const InputDecoration(
                  labelText: 'House / street / landmark',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: city,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: pin,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      autofillHints: const [AutofillHints.postalCode],
                      decoration: const InputDecoration(
                        labelText: 'PIN code',
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final phoneDigits = phone.text.replaceAll(RegExp(r'\D'), '');
              final pinDigits = pin.text.trim();
              if (name.text.trim().length < 3 ||
                  phoneDigits.length != 10 ||
                  line.text.trim().length < 8 ||
                  city.text.trim().isEmpty ||
                  pinDigits.length != 6 ||
                  pinDigits == '000000') {
                showShopToast(
                  context,
                  'Check name, 10-digit mobile, address, city and PIN',
                );
                return;
              }
              ref
                  .read(shopProvider.notifier)
                  .addAddress(
                    SavedAddress(
                      id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
                      label: label.text.trim().isEmpty
                          ? 'Saved'
                          : label.text.trim(),
                      name: name.text.trim(),
                      phone: phoneDigits,
                      line: line.text.trim(),
                      city: city.text.trim(),
                      pinCode: pin.text.trim(),
                    ),
                  );
              Navigator.pop(dialogContext);
              showShopToast(context, 'Address saved');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) {
      for (final c in [label, name, phone, line, city, pin]) {
        c.dispose();
      }
    });
  }

  void _showCoupons(BuildContext context, WidgetRef ref) {
    final coupons = ref.read(couponsProvider).value ?? const <Coupon>[];
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Coupons & offers',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              if (coupons.isEmpty)
                const Text('No coupons right now. Check back soon.'),
              for (final coupon in coupons)
                _CouponTile(
                  code: coupon.code,
                  text: coupon.description,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: coupon.code));
                    if (sheetContext.mounted) {
                      showShopToast(sheetContext, '${coupon.code} copied');
                    }
                  },
                ),
              const Text(
                'Tap a code to copy it, then apply it in your bag.',
                style: TextStyle(color: AppColors.warmGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help & support',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              const _HelpTile(
                icon: Icons.local_shipping_outlined,
                title: 'Delivery',
                text:
                    'Demo checkout only right now. Planned: standard delivery '
                    'in 2–4 days, free above ₹999, express at checkout.',
              ),
              const _HelpTile(
                icon: Icons.assignment_return_outlined,
                title: 'Returns & exchange',
                text:
                    'Planned at launch: 7-day exchange for size or colour. '
                    'Not a live policy yet.',
              ),
              const _HelpTile(
                icon: Icons.straighten_outlined,
                title: 'Sizing',
                text: 'Between sizes? Size up for hoodies and jackets. Kids sizes are by age (4-5Y to 10-11Y).',
              ),
              _HelpTile(
                icon: Icons.payments_outlined,
                title: 'Payments',
                text: AppConfig.mockMode
                    ? 'Demo checkout: Cash on Delivery sample orders only. UPI/cards arrive with the payment gateway.'
                    : 'Cash on Delivery is available on every order.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 12.5,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w800,
        color: AppColors.warmGrey,
      ),
    );
  }
}

class _StripDivider extends StatelessWidget {
  const _StripDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 52, color: AppColors.border);
  }
}

/// One cell of the quick strip: icon, count and label in a row.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Pressable(
        semanticLabel: '$label: $value',
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: AppColors.charcoal, size: 21),
                  const SizedBox(width: 7),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warmGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flat grouped-list row with a hairline divider — no separate cards.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
  });
  final IconData icon;

  /// Painted leading override (Help '?': icon-font glyphs blanked on
  /// the owner's phone from stale subset-font cache; text cannot).
  final Widget? leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListTile(
        minTileHeight: 66,
        contentPadding: EdgeInsets.zero,
        leading: leading ?? Icon(icon, color: AppColors.charcoal, size: 24),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          softWrap: true,
          style: const TextStyle(color: AppColors.warmGrey, fontSize: 13),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.warmGrey),
        onTap: onTap,
      ),
    );
  }
}

class _CouponTile extends StatelessWidget {
  const _CouponTile({required this.code, required this.text, this.onTap});
  final String code;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.local_offer_outlined, color: AppColors.charcoal),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      code,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(text, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.copy_outlined,
                  size: 18,
                  color: AppColors.warmGrey,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpTile extends StatelessWidget {
  const _HelpTile({
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.charcoal, size: 25),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(text, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
