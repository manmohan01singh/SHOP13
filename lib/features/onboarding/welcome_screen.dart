import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';

/// Welcome screen inspired by the reference: full-screen lifestyle photo,
/// soft light, and a translucent blurred glass panel at the bottom.
/// The blur is clipped to the panel only — one small BackdropFilter, not a
/// full-screen effect — so it stays cheap to render.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Rack loading plays once on app open, then reveals welcome.
    // Start after first frame: boot time must not eat the animation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _loading = false);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final desktop = size.width >= 900;

    final photo = Stack(
      fit: StackFit.expand,
      children: [
        const ShopImage(source: 'assets/images/welcome-v2.jpg'),
        // Soft warm light treatment + bottom gradient into the glass panel.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.cream.withValues(alpha: 0.05),
                Colors.transparent,
                AppColors.charcoal.withValues(alpha: 0.28),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
      ],
    );

    final panel = _GlassPanel(desktop: desktop);

    final page = desktop
        ? Scaffold(
            body: Row(
              children: [
                Expanded(flex: 6, child: photo),
                Expanded(
                  flex: 5,
                  child: Container(
                    color: AppColors.cream,
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: panel,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                photo,
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.md,
                      AppSpacing.page,
                      0,
                    ),
                    child: const Align(
                      alignment: Alignment.topLeft,
                      child: ShopLogo(light: true),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                    child: GlassPanel(
                      blur: 30,
                      opacity: 0.52,
                      padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                      child: SingleChildScrollView(child: panel),
                    ),
                  ),
                ),
              ],
            ),
          );
    return Stack(
      fit: StackFit.expand,
      children: [
        page,
        if (_loading)
          _RackLoading(
            onSkip: () {
              _timer?.cancel();
              setState(() => _loading = false);
            },
          ),
      ],
    );
  }
}

/// App-open loading (owner): exact Manjit Collections logo on top,
/// below it a premium clothing rack where jackets/shirts join one by
/// one on hangers. Painted, no video/image weight, tap to skip.
class _RackLoading extends StatefulWidget {
  const _RackLoading({required this.onSkip});
  final VoidCallback onSkip;

  @override
  State<_RackLoading> createState() => _RackLoadingState();
}

class _RackLoadingState extends State<_RackLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1550),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onSkip,
      child: Container(
        color: AppColors.white,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 56),
              const ShopLogo(fontSize: 34),
              const Spacer(),
              // Professional splash only: thin line progress, no rack.
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    value: _controller.value,
                    minHeight: 2,
                    backgroundColor: const Color(0xFFE5E5E5),
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Loading your store...',
                style: TextStyle(
                  color: AppColors.warmGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3.2,
                ),
              ),
              const Spacer(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.desktop});
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Live in comfort,\ndress with joy.',
          style: TextStyle(
            fontSize: 40,
            height: 1.08,
            fontWeight: FontWeight.w800,
            color: AppColors.charcoal,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Wear the everyday, beautifully. Men, women and kids — '
          'thoughtfully chosen clothing and lifestyle pieces from your '
          'local store.',
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: AppColors.warmGrey,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: () => context.go('/auth'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.charcoal,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Get Started',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: () => context.go('/home'),
            child: const Text(
              'Browse the store first',
              style: TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Demo mode — sample catalogue, no real orders or payments.',
          style: TextStyle(fontSize: 12.5, color: AppColors.warmGrey),
        ),
      ],
    );
  }
}
