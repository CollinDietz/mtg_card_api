import 'package:mtg_card_api/mtg_card_api.dart';
import 'package:test/test.dart';

void main() {
  group('RateLimiter', () {
    test('enforces minimum delay between calls', () async {
      final limiter = RateLimiter(delay: Duration(milliseconds: 50));
      final times = <DateTime>[];

      for (var i = 0; i < 3; i++) {
        await limiter.throttle(() async {
          times.add(DateTime.now());
        });
      }

      for (var i = 1; i < times.length; i++) {
        final gap = times[i].difference(times[i - 1]);
        expect(gap.inMilliseconds, greaterThanOrEqualTo(45)); // small tolerance
      }
    });
  });

  group('EdhrecApiClient', () {
    test('sanitizeCardName converts display names to slugs', () {
      expect(EdhrecApiClient.sanitizeCardName('Sol Ring'), equals('sol-ring'));
      expect(
        EdhrecApiClient.sanitizeCardName("Thalia, Guardian of Thraben"),
        equals('thalia-guardian-of-thraben'),
      );
      expect(
        EdhrecApiClient.sanitizeCardName("Teferi's Protection"),
        equals('teferis-protection'),
      );
    });
  });

  group('MtgCardApi', () {
    test('can be instantiated', () {
      final api = MtgCardApi();
      expect(api, isNotNull);
      api.close();
    });
  });
}
