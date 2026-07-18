import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/duo_card.dart';
import '../../models/lesson_path.dart';
import '../../services/notification_service.dart';
import '../../services/progress_provider.dart';
import '../profile/profile_screen.dart' show brainScore;
import 'parent_gate.dart';

/// Settings — reached only through the parent gate.
/// No account/login in the MVP: all data is device-local in Hive.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final progress = ref.watch(playerProgressProvider);
    final week = ref.watch(progressRepositoryProvider).recentDays(7);
    final theme = Theme.of(context);

    final weekMinutes =
        week.fold<int>(0, (sum, day) => sum + day.minutesPlayed);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          // ---- Daily goal ----
          DuoCard(
            child: Row(
              children: [
                const Icon(Icons.flag_rounded,
                    color: AppColors.skyBlue, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily goal', style: theme.textTheme.titleMedium),
                      Text('${settings.dailyGoalMinutes} minutes a day',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_rounded,
                      color: AppColors.lockedIcon),
                  onPressed: settings.dailyGoalMinutes > 5
                      ? () => ref.read(settingsProvider.notifier).update(
                          (s) => s.copyWith(
                              dailyGoalMinutes: s.dailyGoalMinutes - 5))
                      : null,
                ),
                Text('${settings.dailyGoalMinutes}',
                    style: theme.textTheme.titleLarge),
                IconButton(
                  icon: const Icon(Icons.add_circle_rounded,
                      color: AppColors.primary),
                  onPressed: settings.dailyGoalMinutes < 60
                      ? () => ref.read(settingsProvider.notifier).update(
                          (s) => s.copyWith(
                              dailyGoalMinutes: s.dailyGoalMinutes + 5))
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ---- Toggles ----
          DuoCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: Text('Sound effects',
                      style: theme.textTheme.titleMedium),
                  value: settings.soundOn,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .update((s) => s.copyWith(soundOn: v)),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: Text('Haptics (vibration)',
                      style: theme.textTheme.titleMedium),
                  value: settings.hapticsOn,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .update((s) => s.copyWith(hapticsOn: v)),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: Text('Daily reminder',
                      style: theme.textTheme.titleMedium),
                  subtitle: Text(
                    settings.reminderOn
                        ? 'At ${settings.reminderHour.toString().padLeft(2, '0')}:${settings.reminderMinute.toString().padLeft(2, '0')}'
                        : 'Off',
                    style: theme.textTheme.bodySmall,
                  ),
                  value: settings.reminderOn,
                  onChanged: (v) async {
                    if (!v) {
                      await NotificationService.cancelReminder();
                      ref
                          .read(settingsProvider.notifier)
                          .update((s) => s.copyWith(reminderOn: false));
                      return;
                    }
                    final granted =
                        await NotificationService.requestPermission();
                    if (!granted) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text(
                                'Notifications are blocked in system settings.'),
                          ),
                        );
                      }
                      return;
                    }
                    if (!context.mounted) return;
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: settings.reminderHour,
                        minute: settings.reminderMinute,
                      ),
                    );
                    if (picked != null) {
                      await NotificationService.scheduleDailyReminder(
                          picked.hour, picked.minute);
                      // Instant notification so the user sees it works.
                      await NotificationService.showConfirmation(
                          picked.hour, picked.minute);
                      ref.read(settingsProvider.notifier).update(
                            (s) => s.copyWith(
                              reminderOn: true,
                              reminderHour: picked.hour,
                              reminderMinute: picked.minute,
                            ),
                          );
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Tip: on Xiaomi/Redmi phones, also allow "Autostart" for '
                    'KidIQ in system settings so reminders arrive on time.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---- Parent dashboard ----
          Text('Parent Dashboard', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          DuoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🧠', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Text('Brain Score', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Text('${brainScore(progress)}',
                        style: theme.textTheme.titleLarge!
                            .copyWith(color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.timer_rounded,
                        color: AppColors.green, size: 26),
                    const SizedBox(width: 10),
                    Text('Play time this week',
                        style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Text('$weekMinutes min',
                        style: theme.textTheme.titleLarge!
                            .copyWith(color: AppColors.greenDark)),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Skill progress', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final unit in kUnits)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Icon(unit.icon, color: unit.color, size: 20),
                        const SizedBox(width: 8),
                        Text(unit.name, style: theme.textTheme.bodyMedium),
                        const Spacer(),
                        Text(
                          'Level ${progress.levelForSkill(unit.skillId)} • ${progress.xpForSkill(unit.skillId)} XP',
                          style: theme.textTheme.labelMedium!
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---- About / legal ----
          DuoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_rounded,
                      color: AppColors.skyBlue),
                  title: Text('Privacy policy',
                      style: theme.textTheme.titleMedium),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _openLink(
                      context, 'https://example.com/kidiq/privacy'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_rounded,
                      color: AppColors.skyBlue),
                  title: Text('Terms of service',
                      style: theme.textTheme.titleMedium),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () =>
                      _openLink(context, 'https://example.com/kidiq/terms'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---- Danger zone ----
          DuoCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.delete_forever_rounded, color: AppColors.red),
              title: Text(
                'Reset all progress',
                style: theme.textTheme.titleMedium!
                    .copyWith(color: AppColors.red),
              ),
              onTap: () => _confirmReset(context, ref),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// External links stay behind the parent gate.
  Future<void> _openLink(BuildContext context, String url) async {
    final allowed = await ParentGate.show(context);
    if (!allowed) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  /// Double confirmation before wiping Hive.
  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final first = await _ask(context, 'Reset all progress?',
        'XP, streaks, badges and settings will be deleted.');
    if (first != true || !context.mounted) return;

    final second = await _ask(context, 'Are you really sure?',
        'This cannot be undone!');
    if (second != true || !context.mounted) return;

    await NotificationService.cancelReminder();
    await ref.read(storageServiceProvider).clearAll();
    ref
      ..invalidate(playerProgressProvider)
      ..invalidate(playerNameProvider)
      ..invalidate(settingsProvider)
      ..invalidate(dailyStatsProvider);
    if (context.mounted) context.go('/onboarding');
  }

  Future<bool?> _ask(BuildContext context, String title, String message) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('RESET',
                style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }
}
