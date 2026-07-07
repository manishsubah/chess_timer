import 'package:flutter/material.dart';

import 'package:chess_timer/app/constants/app_constants.dart';
import 'package:chess_timer/design_system/spacing.dart';

class TimeSelector extends StatelessWidget {
  const TimeSelector({
    super.key,
    required this.selectedMinutes,
    required this.onSelected,
  });

  final int selectedMinutes;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: AppConstants.timePresetsMinutes.map((minutes) {
        final isSelected = minutes == selectedMinutes;
        return ChoiceChip(
          label: Text('$minutes min'),
          selected: isSelected,
          onSelected: (_) => onSelected(minutes),
        );
      }).toList(),
    );
  }
}

class IncrementSelector extends StatelessWidget {
  const IncrementSelector({
    super.key,
    required this.selectedSeconds,
    required this.onSelected,
  });

  final int selectedSeconds;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: AppConstants.incrementOptionsSeconds.map((seconds) {
        final isSelected = seconds == selectedSeconds;
        return ChoiceChip(
          label: Text('+$seconds s'),
          selected: isSelected,
          onSelected: (_) => onSelected(seconds),
        );
      }).toList(),
    );
  }
}
