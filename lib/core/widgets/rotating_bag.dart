import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'logo_data.dart';

/// Footer centre: exact MANJIT COLLECTIONS logo + copyright only.
/// Bag animation removed on the owner's order (20 Dec).
class RotatingBagFooter extends StatelessWidget {
  const RotatingBagFooter({super.key});

  static final _logoBytes = base64Decode(manjitLogoBase64);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 8),
      child: Column(
        children: [
          Image.memory(
            _logoBytes,
            height: 72,
            fit: BoxFit.contain,
            cacheWidth: 640,
            semanticLabel: 'Manjit Collections',
          ),
          const SizedBox(height: 10),
          Text(
            '© Manjit Collections',
            style: TextStyle(color: AppColors.warmGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
