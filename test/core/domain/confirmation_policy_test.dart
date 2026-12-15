import 'package:flutter_test/flutter_test.dart';
import 'package:docentrack/core/domain/activity_status.dart';
import 'package:docentrack/core/domain/confirmation_policy.dart';

void main() {
  group('ConfirmationPolicy', () {
    final start = DateTime(2026, 12, 12, 8);

    test('accepts confirmation exactly at the three-hour deadline', () {
      final confirmedAt = start.add(const Duration(hours: 3));
      expect(
        ConfirmationPolicy.classifyConfirmation(
          plannedStart: start,
          confirmedAt: confirmedAt,
        ),
        ActivityStatus.completedOnTime,
      );
    });

    test('classifies confirmation after deadline as late', () {
      final confirmedAt = start.add(const Duration(hours: 3, minutes: 1));
      expect(
        ConfirmationPolicy.classifyConfirmation(
          plannedStart: start,
          confirmedAt: confirmedAt,
        ),
        ActivityStatus.completedLate,
      );
    });

    test('does not mark an unconfirmed activity as not executed', () {
      final now = start.add(const Duration(hours: 4));
      expect(
        ConfirmationPolicy.statusWhenUnconfirmed(
          plannedStart: start,
          now: now,
        ),
        ActivityStatus.awaitingOnTimeConfirmation,
      );
    });

    test('shows a started activity as in progress before the deadline', () {
      final now = start.add(const Duration(hours: 2, minutes: 59));
      expect(
        ConfirmationPolicy.statusWhenUnconfirmed(
          plannedStart: start,
          now: now,
        ),
        ActivityStatus.inProgress,
      );
    });

    test('shows a future activity as scheduled', () {
      final now = start.subtract(const Duration(minutes: 1));
      expect(
        ConfirmationPolicy.statusWhenUnconfirmed(
          plannedStart: start,
          now: now,
        ),
        ActivityStatus.scheduled,
      );
    });

    test('records a late report as not executed when teacher declares so', () {
      final reportedAt = start.add(const Duration(hours: 5));
      expect(
        ConfirmationPolicy.classifyReportedOutcome(
          plannedStart: start,
          reportedAt: reportedAt,
          wasExecuted: false,
        ),
        ActivityStatus.notExecuted,
      );
    });

    test('classifies a late report of an executed activity as late', () {
      final reportedAt = start.add(const Duration(hours: 5));
      expect(
        ConfirmationPolicy.classifyReportedOutcome(
          plannedStart: start,
          reportedAt: reportedAt,
          wasExecuted: true,
        ),
        ActivityStatus.completedLate,
      );
    });

    test('classifies an on-time report of an executed activity as on time', () {
      final reportedAt = start.add(const Duration(hours: 2));
      expect(
        ConfirmationPolicy.classifyReportedOutcome(
          plannedStart: start,
          reportedAt: reportedAt,
          wasExecuted: true,
        ),
        ActivityStatus.completedOnTime,
      );
    });
  });
}
