import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../courts/domain/entities/clock_time.dart';
import '../../domain/entities/start_option.dart';
import '../formatting/reservation_formats.dart';

class ReservationCourtField extends StatelessWidget {
  final Map<int, String> courtNamesById;
  final int? courtId;
  final ValueChanged<int> onChanged;

  const ReservationCourtField({
    super.key,
    required this.courtNamesById,
    required this.courtId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: courtId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: AppStrings.reservationFormCourt,
        prefixIcon: Icon(Icons.sports_tennis_rounded),
      ),
      items: [
        for (final MapEntry(key: id, value: name) in courtNamesById.entries)
          DropdownMenuItem(value: id, child: Text(name)),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class ReservationDurationField extends StatelessWidget {
  final int minutes;
  final ValueChanged<int> onChanged;

  const ReservationDurationField({
    super.key,
    required this.minutes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: minutes,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: AppStrings.reservationFormDuration,
        prefixIcon: Icon(Icons.timelapse_rounded),
      ),
      items: [
        for (final option in SlotRules.durationsInMinutes)
          DropdownMenuItem(
            value: option,
            child: Text(AppStrings.reservationDuration(option)),
          ),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class ReservationStartChoices extends StatelessWidget {
  final List<StartOption> options;
  final ClockTime? selected;
  final ValueChanged<ClockTime> onSelected;

  const ReservationStartChoices({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.reservationFormStart, style: AppTextStyles.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        if (!options.any((option) => option.isAvailable))
          Text(
            AppStrings.reservationFormNoSlots,
            style: AppTextStyles.bodyLargeMuted,
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(ReservationFormats.startOption(option)),
                selected: option.start == selected,
                onSelected:
                    option.isAvailable ? (_) => onSelected(option.start) : null,
              ),
          ],
        ),
      ],
    );
  }
}
