import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sparetrack/app.dart';
import 'package:sparetrack/core/constants/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final config = AppConfig.fromEnvironment();
  final errors = config.validate();
  if (errors.isNotEmpty) {
    runApp(ConfigErrorApp(errors: errors));
    return;
  }

  await Supabase.initialize(
    url: config.supabaseUrl.trim(),
    publishableKey: config.supabasePublishableKey.trim(),
  );

  runApp(const ProviderScope(child: SpareTrackApp()));
}
