import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'features/catalog/data/supabase_catalog_repository.dart';
import 'features/shop/shop_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Real backend only when credentials are supplied at build time:
  //   --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...
  // Otherwise the app runs in explicit mock/demo mode.
  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        if (AppConfig.hasSupabase)
          catalogRepositoryProvider.overrideWithValue(
            SupabaseCatalogRepository(Supabase.instance.client),
          ),
      ],
      child: const Shop13App(),
    ),
  );
}
