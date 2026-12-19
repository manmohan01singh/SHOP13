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
    final shop = ref.watch(shopProvider);
    final user = shop.user;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B2B2B), AppColors.charcoal],
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.soft,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.softOrange,
                child: Text(
                  (user?.name ?? 'G').characters.first.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest shopper',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user == null
                          ? 'Sign in for orders, tracking and saved addresses'
                          : '${user.phone}${user.email == null ? '' : ' · ${user.email}'}',
                      style: const TextStyle(
                        color: AppColors.peach,
                        fontSize: 13.5,
                      ),
                    ),
                    if (user == null) ...[
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: () => context.go('/auth'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.terracotta,
                          minimumSize: const Size(0, 46),
                        ),
                        child: const Text('Sign In'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            _StatCard(
              icon: Icons.receipt_long_outlined,
              value: '${shop.orders.length}',
              label: 'Orders',
              onTap: () => context.push('/orders'),
            ),
            const SizedBox(width: 12),
            _StatCard(
              icon: Icons.favorite_border,
              value: '${shop.wishlist.length}',
              label: 'Wishlist',
              onTap: () => context.go('/wishlist'),
            ),
            const SizedBox(width: 12),
            _StatCard(
              icon: Icons.shopping_bag_outlined,
              value: '${shop.cartCount}',
              label: 'In bag',
              onTap: () => context.go('/cart'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('My account', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        _MenuTile(
          icon: Icons.receipt_long_outlined,
          title: 'Order history',
          subtitle: 'Track and review past orders',
          onTap: () => context.push('/orders'),
        ),
        _MenuTile(
          icon: Icons.location_on_outlined,
          title: 'Saved addresses',
          subtitle: '${shop.addresses.length} saved · ${shop.location}',
          onTap: () => _showAddresses(context, ref),
        ),
        _MenuTile(
          icon: Icons.favorite_border,
          title: 'Wishlist',
          subtitle: 'Pieces you saved for later',
          onTap: () => context.go('/wishlist'),
        ),
        _MenuTile(
          icon: Icons.local_offer_outlined,
          title: 'Coupons & offers',
          subtitle: 'WELCOME10 · FESTIVE15',
          onTap: () => _showCoupons(context),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Settings', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: SwitchListTile(
            secondary: const Icon(
              Icons.notifications_none_outlined,
              color: AppColors.terracotta,
            ),
            title: const Text(
              'Order & offer notifications',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Updates when your order status changes'),
            value: shop.notificationsOn,
            activeThumbColor: AppColors.terracotta,
            onChanged: (value) =>
                ref.read(shopProvider.notifier).setNotifications(value),
          ),
        ),
        const SizedBox(height: 12),
        _MenuTile(
          icon: Icons.storefront_outlined,
          title: 'Store owner dashboard',
          subtitle: AppConfig.mockMode
              ? 'Demo admin — production needs an admin account'
              : 'Manage products, orders and offers',
          onTap: () => context.push('/admin'),
        ),
        _MenuTile(
          icon: Icons.help_outline,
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
                  content: const Text('You can sign in again anytime.'),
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
              context.go('/');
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
        const Center(
          child: Text(
            'SHOP13 · Wear the everyday, beautifully.',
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
                    color: AppColors.terracotta,
                  ),
                  title: Text('${address.label} · ${address.name}'),
                  subtitle: Text('${address.summary}\n${address.phone}'),
                  isThreeLine: true,
                ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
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
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile number'),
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
                      decoration: const InputDecoration(labelText: 'PIN code'),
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
              if (name.text.trim().isEmpty ||
                  line.text.trim().isEmpty ||
                  pin.text.trim().length != 6) {
                showShopToast(
                  context,
                  'Please fill name, address and 6-digit PIN',
                );
                return;
              }
              ref
                  .read(shopProvider.notifier)
                  .addAddress(
                    SavedAddress(
                      id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
                      label: 'Saved',
                      name: name.text.trim(),
                      phone: phone.text.trim(),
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
    );
  }

  void _showCoupons(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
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
              const _CouponTile(
                code: 'WELCOME10',
                text: '10% off up to ₹300 on orders above ₹999',
              ),
              const _CouponTile(
                code: 'FESTIVE15',
                text: '15% off up to ₹600 on orders above ₹1,999',
              ),
              const Text(
                'Apply the code in your bag before checkout.',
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
                    'Standard delivery in 2–4 days, free above ₹999. '
                    'Express next-day delivery is available at checkout.',
              ),
              const _HelpTile(
                icon: Icons.assignment_return_outlined,
                title: 'Returns & exchange',
                text: '7-day easy exchange for size or colour, in store or by pickup.',
              ),
              const _HelpTile(
                icon: Icons.payments_outlined,
                title: 'Payments',
                text: 'Cash on Delivery is available on every order.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.terracotta, size: 26),
              const SizedBox(height: 7),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: AppColors.peach,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.terracottaDark, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right, color: AppColors.warmGrey),
        onTap: onTap,
      ),
    );
  }
}

class _CouponTile extends StatelessWidget {
  const _CouponTile({required this.code, required this.text});
  final String code;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined, color: AppColors.terracotta),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(text, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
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
          Icon(icon, color: AppColors.terracotta, size: 25),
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
