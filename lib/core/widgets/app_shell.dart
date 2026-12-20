import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../../features/shop/shop_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'fly_to_cart.dart';

/// Responsive shell: bottom navigation on phones, premium top header with
/// department navigation on tablet/desktop. Content is width-capped.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.index, required this.child});

  /// 0 Home, 1 Categories, 2 Wishlist, 3 Orders, 4 Profile
  final int index;
  final Widget child;

  static const _routes = ['/home', '/shop', '/wishlist', '/orders', '/profile'];

  @override
  Widget build(BuildContext context) {
    // No shop watch here (audit P0-4): cart/wishlist changes must not
    // rebuild the shell (and through it, the page). Header/app-bar
    // select only the slices they render.
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 900;

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (desktop) _DesktopHeader(index: index),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: desktop ? null : _MobileNav(index: index),
    );
  }
}

class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, Icons.home, 'Home'),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Categories'),
      (Icons.favorite_border, Icons.favorite, 'Wishlist'),
      (Icons.inventory_2_outlined, Icons.inventory_2, 'Orders'),
      (Icons.person_outline, Icons.person, 'Profile'),
    ];
    // Floating glass bar: detached from the bottom edge, blur-look
    // translucent gradient. NOT a real BackdropFilter — that caused
    // sticky scroll and black tiles on the owner's phone; this gives
    // the same frosted look with zero per-frame cost.
    return SafeArea(
      top: false,
      child: Container(
        // Narrower side margins (was 46): labels like Profile/
        // Categories were truncating at the pill edge.
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.white.withValues(alpha: 0.96),
                    const Color(0xFFF2F2F2).withValues(alpha: 0.96),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFE7E7E7)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26111111),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        onTap: () => context.go(AppShell._routes[i]),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: index == i
                                    ? AppColors.charcoal
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                index == i ? items[i].$2 : items[i].$1,
                                size: 21,
                                color: index == i
                                    ? AppColors.white
                                    : AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 3),
                            // Label never truncates: scales to fit its slot
                            // instead of cutting to "Profil"/"Categorie…".
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                items[i].$3,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: index == i
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: AppColors.charcoal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Bag badge on the nav (audit P0-13): only when the bag
            // has items; taps through to the bag. Own consumer so
            // cart changes rebuild only this pill.
            const Positioned(top: -12, right: -6, child: _NavBagBadge()),
          ],
        ),
      ),
    );
  }
}

/// Small bag pill overlapping the floating nav's top-right corner.
class _NavBagBadge extends ConsumerWidget {
  const _NavBagBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(shopProvider.select((s) => s.cartCount));
    if (cartCount == 0) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: 'Bag, $cartCount item${cartCount == 1 ? '' : 's'}',
      child: Material(
        color: AppColors.charcoal,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => context.go('/cart'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 16,
                  color: AppColors.white,
                ),
                const SizedBox(width: 4),
                Text(
                  '$cartCount',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopHeader extends ConsumerWidget {
  const _DesktopHeader({required this.index});
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selectedDepartment, cartCount, cartPulse) = ref.watch(
      shopProvider.select((s) => (s.department, s.cartCount, s.cartPulse)),
    );
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: 14,
            ),
            child: Row(
              children: [
                Pressable(
                  onTap: () => context.go('/home'),
                  child: const ShopLogo(),
                ),
                const SizedBox(width: 36),
                for (final department in Department.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: TextButton(
                      onPressed: () {
                        ref
                            .read(shopProvider.notifier)
                            .setDepartment(department);
                        context.go('/shop/${department.name}/all');
                      },
                      child: Text(
                        department.label.toUpperCase(),
                        style: TextStyle(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: selectedDepartment == department && index == 1
                              ? AppColors.terracottaDark
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () => context.go(
                    '/shop/${selectedDepartment.name}/all?focusSearch=1',
                  ),
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  tooltip: 'Wishlist',
                  onPressed: () => context.go('/wishlist'),
                  icon: const Icon(Icons.favorite_border),
                ),
                CartIconButton(
                  count: cartCount,
                  pulse: cartPulse,
                  onTap: () => context.go('/cart'),
                ),
                IconButton(
                  tooltip: 'Profile',
                  onPressed: () => context.go('/profile'),
                  icon: const Icon(Icons.person_outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShopLogo extends StatelessWidget {
  const ShopLogo({super.key,this.light=false,this.fontSize=24,this.showTagline=false});
  final bool light; final double fontSize; final bool showTagline;
  @override Widget build(BuildContext context){
    final c=light?AppColors.white:AppColors.charcoal;
    final st=TextStyle(fontSize:fontSize,fontWeight:FontWeight.w300,letterSpacing:1.5,color:c,height:1);
    final word=Row(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.end,children:[
      Text('M',style:st),
      Padding(padding:EdgeInsets.only(bottom:fontSize*0.02),child:CustomPaint(size:Size(fontSize*0.95,fontSize*1.25),painter:_HangerPainter(c))),
      Text('NJIT',style:st),
    ]);
    if(!showTagline && fontSize<28) return Semantics(label:'Manjit Collections',child:word);
    return Semantics(label:'Manjit Collections',child:Column(mainAxisSize:MainAxisSize.min,children:[word,SizedBox(height:fontSize*0.18),Text('C O L L E C T I O N S',style:TextStyle(fontSize:fontSize*0.34,letterSpacing:2,color:light?AppColors.peach:AppColors.warmGrey))]));
  }
}
class _HangerPainter extends CustomPainter{
  const _HangerPainter(this.color); final Color color;
  @override void paint(Canvas canvas,Size size){
    final p=Paint()..color=color..style=PaintingStyle.stroke..strokeWidth=size.width*0.07..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final cx=size.width*0.5, top=size.height*0.28;
    // hook
    canvas.drawArc(Rect.fromCircle(center:Offset(cx,size.height*0.14),radius:size.width*0.16),3.4,4.2,false,p);
    canvas.drawLine(Offset(cx,size.height*0.14),Offset(cx,top),p);
    // hanger A: left slope, right slope, slanted bar
    final path=Path()..moveTo(size.width*0.05,size.height*0.92)..lineTo(cx,top)..lineTo(size.width*0.95,size.height*0.92)..quadraticBezierTo(size.width*0.98,size.height*1.0,size.width*0.86,size.height*0.98)..lineTo(size.width*0.18,size.height*0.80);
    canvas.drawPath(path,p);
  }
  @override bool shouldRepaint(_HangerPainter old)=>old.color!=color;
}

class ShopAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ShopAppBar({super.key, required this.title, this.showCart = true});
  final String title;
  final bool showCart;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (cartCount, cartPulse) = ref.watch(
      shopProvider.select((s) => (s.cartCount, s.cartPulse)),
    );
    return AppBar(
      leading: IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      actions: [
        if (showCart)
          CartIconButton(
            count: cartCount,
            pulse: cartPulse,
            flyTarget: true,
            onTap: () => context.go('/cart'),
          ),
        const SizedBox(width: 6),
      ],
    );
  }
}
