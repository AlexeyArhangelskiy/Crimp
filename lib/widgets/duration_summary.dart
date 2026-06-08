import 'package:flutter/material.dart';

class DurationSummary extends StatelessWidget {
  final int? totalSeconds;

  const DurationSummary({super.key, required this.totalSeconds});

  @override
  Widget build(BuildContext context) {
    if (totalSeconds == null) return const SizedBox.shrink();
    final m = totalSeconds! ~/ 60;
    final s = totalSeconds! % 60;
    final label = m > 0 ? 'Total: ${m}m ${s}s' : 'Total: ${s}s';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
