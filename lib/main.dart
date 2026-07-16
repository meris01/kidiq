import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'core/theme/app_theme.dart';
import 'services/notification_service.dart';
import 'services/progress_provider.dart';
import 'services/progress_repository.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  await storage.init();

  // Re-arm the daily reminder (survives app updates); don't block startup.
  final settings = ProgressRepository(storage).loadSettings();
  if (settings.reminderOn) {
    NotificationService.scheduleDailyReminder(
      settings.reminderHour,
      settings.reminderMinute,
    ).catchError((_) {});
  }

  runApp(
    ProviderScope(
      overrides: [storageServiceProvider.overrideWithValue(storage)],
      child: const KidIqApp(),
    ),
  );
}

class KidIqApp extends ConsumerWidget {
  const KidIqApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'KidIQ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
