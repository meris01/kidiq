import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/bouncy.dart';
import '../../core/widgets/mascot.dart';
import '../../services/progress_provider.dart';

/// Brief branded splash, then routes to onboarding or home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final hasName = ref.read(playerNameProvider) != null;
      context.go(hasName ? '/home' : '/onboarding');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Bouncy(child: Mascot(size: 170)),
            const SizedBox(height: 20),
            Text(
              'KidIQ',
              style: theme.textTheme.displaySmall!
                  .copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              'Train your brain, have fun!',
              style: theme.textTheme.bodyLarge!
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
