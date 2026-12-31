import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sparetrack/core/router/app_router.dart';
import 'package:sparetrack/core/theme/app_theme.dart';

/// Root widget aplikasi SpareTrack.
///
/// Hanya menggunakan tema terang (tanpa darkTheme) dan bahasa Indonesia (`id_ID`)
/// sesuai PRD 2 dan PRD 3.
class SpareTrackApp extends ConsumerWidget {
  const SpareTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'SpareTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}

/// Layar fallback ketika konfigurasi environment (`--dart-define-from-file`) belum valid.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({required this.errors, super.key});

  final List<String> errors;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpareTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        appBar: AppBar(title: const Text('Konfigurasi Belum Lengkap')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aplikasi belum dapat dijalankan karena konfigurasi environment tidak valid:',
                ),
                const SizedBox(height: 12),
                for (final error in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $error'),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Jalankan aplikasi dengan --dart-define-from-file=config/dev.json.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
