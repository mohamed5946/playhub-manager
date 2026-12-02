import 'package:flutter_test/flutter_test.dart';
import 'package:playhub_manager/core/services.dart';

void main() {
  group('PricingService.computeBillPiasters', () {
    test('zero when elapsed is zero', () {
      expect(
        PricingService.computeBillPiasters(
            elapsed: Duration.zero,
            hourlyRatePiasters: 3000,
            roundingMinutes: 1),
        0,
      );
    });

    test('one full hour at 30 EGP', () {
      expect(
        PricingService.computeBillPiasters(
            elapsed: const Duration(hours: 1),
            hourlyRatePiasters: 3000,
            roundingMinutes: 1),
        3000,
      );
    });

    test('30 minutes at 30 EGP/hr = 15 EGP', () {
      expect(
        PricingService.computeBillPiasters(
            elapsed: const Duration(minutes: 30),
            hourlyRatePiasters: 3000,
            roundingMinutes: 1),
        1500,
      );
    });

    test('rounds up to 15-minute block', () {
      // 61 minutes at 30 EGP/hr = 1.02h → rounds to 75 min = 37.5 EGP
      expect(
        PricingService.computeBillPiasters(
            elapsed: const Duration(minutes: 61),
            hourlyRatePiasters: 3000,
            roundingMinutes: 15),
        3750,
      );
    });

    test('10 seconds rounds up to 1 minute', () {
      expect(
        PricingService.computeBillPiasters(
            elapsed: const Duration(seconds: 10),
            hourlyRatePiasters: 3000,
            roundingMinutes: 1),
        50,
      );
    });
  });
}