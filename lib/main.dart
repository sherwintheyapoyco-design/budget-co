import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/account.dart';
import 'core/backend_config.dart';
import 'core/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Restores a saved sign-in from the phone. Needs no internet to start.
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        accountServiceProvider.overrideWithValue(SupabaseAccountService(Supabase.instance.client)),
      ],
      child: const BudgetCoApp(),
    ),
  );
}
