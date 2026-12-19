import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';

/// Welcome screen inspired by the reference: full-screen lifestyle photo,
/// soft light, and a translucent blurred glass panel at the bottom.
/// The blur is clipped to the panel only — one small BackdropFilter, not a
/// full-screen effect — so it stays cheap to render.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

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

    if (desktop) {
      return Scaffold(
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
      );
    }

    return Scaffold(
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
                child: panel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.desktop});
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktop) ...[
          const ShopLogo(fontSize: 28),
          const SizedBox(height: AppSpacing.xl),
        ],
        FadeSlideIn(
          child: Text(
            'Live in\ncomfort,\ndress with joy.',
            style: textTheme.displayMedium?.copyWith(
              color: desktop ? AppColors.charcoal : AppColors.charcoal,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          index: 1,
          child: Text(
            '${AppConfig.storeTagline} Men, women and kids — '
            'thoughtfully chosen clothing and lifestyle pieces from your local store.',
            style: textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF5C534C),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          index: 2,
          child: SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: 'Get Started',
              icon: Icons.arrow_forward,
              height: 60,
              onPressed: () => context.go('/auth'),
            ),
          ),
        ),
        const SizedBox(height: 10),
        FadeSlideIn(
          index: 3,
          child: SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Browse the store first'),
            ),
          ),
        ),
        if (AppConfig.mockMode)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Demo mode — sample catalogue, no real orders or payments.',
              style: TextStyle(fontSize: 12.5, color: AppColors.warmGrey),
            ),
          ),
      ],
    );
  }
}
