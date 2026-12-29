import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the reservation overdue warning reads one day in singular', () {
    expect(
      AppStrings.reservationOverdueWarning('Ana Pérez', 1),
      'Ana Pérez tiene 1 día de mora. Podés reservar igual.',
    );
  });

  test('the recurring slot overdue warning reads one day in singular', () {
    expect(
      AppStrings.recurringSlotOverdueWarning('Ana Pérez', 1),
      'Ana Pérez tiene 1 día de mora. Podés crear el turno igual.',
    );
  });
}
