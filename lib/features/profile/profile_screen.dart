import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/duo_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../models/avatar.dart';
import '../../models/daily_stats.dart';
import '../../models/lesson_path.dart';
import '../../models/player_progress.dart';
import '../../services/progress_provider.dart';
import '../settings/parent_gate.dart';
import 'widgets/edit_profile_sheet.dart';

/// Composite score across all skills: grows with every level and every
/// XP earned, so it only ever goes up.
int brainScore(PlayerProgress p) {
  final totalLevels =
      kUnits.fold<int>(0, (sum, u) => sum + p.levelForSkill(u.skillId));
  return 100 + totalLevels * 10 + p.xp ~/ 50;
}

/// Profile: avatar + stats + per-skill levels (the visible "IQ
/// improvement" feedback) + weekly activity chart.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(playerProgressProvider);
    final name = ref.watch(playerNameProvider) ?? 'Brain Explorer';
    final week = ref.watch(progressRepositoryProvider).recentDays(7);
    final theme = Theme.of(context);

    final joined = progress.joinedAt;
    final joinedLabel = joined == null
        ? ''
        : 'Joined ${_months[joined.month - 1]} ${joined.year}';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          // Settings gear (behind parent gate)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.settings_rounded,
                    color: AppColors.lockedIcon, size: 28),
                onPressed: () async {
                  final allowed = await ParentGate.show(context);
                  if (allowed && context.mounted) {
                    context.push('/settings');
                  }
                },
              ),
            ],
          ),
          Center(child: PlayerAvatar(index: progress.avatarIndex)),
          const SizedBox(height: 12),
          Center(child: Text(name, style: theme.textTheme.headlineSmall)),
          if (joinedLabel.isNotEmpty)
            Center(
              child: Text(joinedLabel, style: theme.textTheme.bodySmall),
            ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () => showEditProfileSheet(context),
              icon: const Icon(Icons.edit_rounded,
                  size: 18, color: AppColors.primary),
              label: Text(
                'Edit',
                style: theme.textTheme.labelLarge!
                    .copyWith(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            children: [
              _StatCard(
                icon: Icons.bolt_rounded,
                color: AppColors.amber,
                value: '${progress.xp}',
                label: 'Total XP',
              ),
              const SizedBox(width: 10),
              _StatCard(
                icon: Icons.local_fire_department_rounded,
                color: AppColors.red,
                value: '${progress.streak}',
                label: 'Streak',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _StatCard(
                icon: Icons.trending_up_rounded,
                color: AppColors.skyBlue,
                value: '${progress.longestStreak}',
                label: 'Best streak',
              ),
              const SizedBox(width: 10),
              _StatCard(
                icon: Icons.military_tech_rounded,
                color: AppColors.primary,
                value: '${progress.badges.length}',
                label: 'Badges',
              ),
            ],
          ),
          const SizedBox(height: 24),

          _BrainScoreCard(progress: progress, week: week),
          const SizedBox(height: 24),

          Text('Skills', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          DuoCard(
            child: Column(
              children: [
                for (final unit in kUnits) ...[
                  _SkillRow(unit: unit, progress: progress),
                  if (unit != kUnits.last) const SizedBox(height: 16),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('This week', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          DuoCard(
            child: SizedBox(
              height: 160,
              child: _WeeklyChart(
                xpByDay: [for (final day in week) day.xpEarned],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// One number that grows as every skill grows — the kid-visible (and
/// parent-visible) "your brain is getting stronger" metric.
class _BrainScoreCard extends StatelessWidget {
  const _BrainScoreCard({required this.progress, required this.week});

  final PlayerProgress progress;
  final List<DailyStats> week;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = brainScore(progress);
    final weekXp = week.fold<int>(0, (sum, d) => sum + d.xpEarned);
    final weekGain = weekXp ~/ 50;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: AppColors.primaryDark, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          const Text('🧠', style: TextStyle(fontSize: 44)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BRAIN SCORE',
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    letterSpacing: 2,
                  ),
                ),
                TweenAnimationBuilder<int>(
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  tween: IntTween(begin: 0, end: score),
                  builder: (context, value, _) => Text(
                    '$value',
                    style: theme.textTheme.displaySmall!
                        .copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          if (weekGain > 0)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '▲ $weekGain this week',
                style: theme.textTheme.labelLarge!
                    .copyWith(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: DuoCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleLarge),
                Text(label, style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Level + XP-within-level bar for one skill.
class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.unit, required this.progress});

  final LessonUnit unit;
  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = progress.levelForSkill(unit.skillId);
    final inLevel = progress.xpInCurrentLevel(unit.skillId);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: unit.color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(unit.icon, color: unit.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(unit.name, style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    'Lv $level  •  $inLevel/${PlayerProgress.xpPerSkillLevel} XP',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ProgressBar(
                value: inLevel / PlayerProgress.xpPerSkillLevel,
                color: unit.color,
                height: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 7-day XP bar chart; today highlighted violet.
class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.xpByDay});

  final List<int> xpByDay;

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final maxXp =
        xpByDay.fold<int>(0, (m, v) => v > m ? v : m).clamp(10, 1 << 31);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxXp * 1.2,
        barTouchData: BarTouchData(enabled: false),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final dayIndex = value.toInt();
                final date =
                    today.subtract(Duration(days: 6 - dayIndex));
                final isToday = dayIndex == 6;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _dayLetters[date.weekday - 1],
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: isToday
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < xpByDay.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: xpByDay[i].toDouble(),
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                  color: i == 6 ? AppColors.primary : AppColors.primaryLight,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
