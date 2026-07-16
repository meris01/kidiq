import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Parent gate for kids apps: blocks children from settings and external
/// links behind a math problem an adult solves. 3 attempts, then closes.
///
/// Usage: `if (await ParentGate.show(context)) { ...protected action }`
class ParentGate {
  ParentGate._();

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _ParentGateDialog(),
    );
    return result ?? false;
  }
}

class _ParentGateDialog extends StatefulWidget {
  const _ParentGateDialog();

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  static const _maxAttempts = 3;

  late int _a, _b, _c, _answer;
  String _input = '';
  int _attempts = 0;
  bool _shake = false;

  @override
  void initState() {
    super.initState();
    _newProblem();
  }

  void _newProblem() {
    final random = Random();
    _a = random.nextInt(4) + 6; // 6..9
    _b = random.nextInt(4) + 6;
    _c = random.nextInt(8) + 2; // 2..9
    _answer = _a * _b + _c;
  }

  void _tapDigit(String digit) {
    if (_input.length >= 3) return;
    setState(() => _input += digit);
  }

  void _backspace() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _submit() {
    if (_input.isEmpty) return;
    if (int.tryParse(_input) == _answer) {
      Navigator.of(context).pop(true);
      return;
    }
    _attempts++;
    if (_attempts >= _maxAttempts) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _input = '';
      _shake = true;
      _newProblem();
    });
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _shake = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text('Ask a grown-up! 🔒',
                    style: theme.textTheme.headlineSmall),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: AppColors.lockedIcon),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'A grown-up needs to solve this to continue:',
              style: theme.textTheme.bodyMedium!
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(
              'What is $_a × $_b + $_c?',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 120,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _shake ? AppColors.red : AppColors.border,
                  width: 2,
                ),
              ),
              child: Text(
                _input.isEmpty ? '···' : _input,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (_attempts > 0) ...[
              const SizedBox(height: 6),
              Text(
                '${_maxAttempts - _attempts} attempts left',
                style: theme.textTheme.labelMedium!
                    .copyWith(color: AppColors.red),
              ),
            ],
            const SizedBox(height: 16),

            // Number pad
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['⌫', '0', 'OK'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final key in row)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _PadKey(
                          label: key,
                          onTap: () => switch (key) {
                            '⌫' => _backspace(),
                            'OK' => _submit(),
                            _ => _tapDigit(key),
                          },
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAction = label == 'OK';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isAction ? AppColors.primary : AppColors.divider,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isAction ? AppColors.primaryDark : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: isAction ? Colors.white : AppColors.text,
              ),
        ),
      ),
    );
  }
}
