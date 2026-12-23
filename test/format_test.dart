import 'package:flutter_test/flutter_test.dart';
import 'package:pitch_booking_mobile/utils/format.dart';

void main() {
  test('times are shown in Jordan time', () {
    expect(formatTime(DateTime.utc(2026, 12, 22, 17)), '8:00 م');
    expect(formatTime(DateTime.utc(2026, 12, 22, 21, 30)), '12:30 ص');
    expect(formatTime(DateTime.utc(2026, 12, 22, 9, 5)), '12:05 م');
  });

  test('hours after midnight belong to the night before', () {
    final evening = DateTime.utc(2026, 12, 22, 17); // 8 pm in Jordan
    final lateNight = DateTime.utc(2026, 12, 22, 22); // 1 am on the 23rd
    final noon = DateTime.utc(2026, 12, 23, 9); // 12 pm on the 23rd

    expect(tonight(evening), DateTime(2026, 12, 22));
    expect(tonight(lateNight), DateTime(2026, 12, 22));
    expect(tonight(noon), DateTime(2026, 12, 23));
    expect(isAfterMidnight(lateNight), isTrue);
    expect(isAfterMidnight(evening), isFalse);
  });

  test('nights are named relative to tonight', () {
    final now = DateTime.utc(2026, 12, 31, 17);
    expect(relativeNight(DateTime(2026, 12, 31), now), 'الليلة');
    expect(relativeNight(DateTime(2027), now), 'بكرا');
    expect(relativeNight(DateTime(2027, 1, 2), now), 'السبت 2/1');
  });

  test('phone numbers are normalized', () {
    for (final input in [
      '0790000001',
      '790000001',
      '079 000 0001',
      '+962790000001',
      '00962790000001',
      '٠٧٩٠٠٠٠٠٠١',
    ]) {
      expect(normalizePhone(input), '+962790000001', reason: input);
    }
    for (final input in ['', '0690000001', '07900000', '07900000011']) {
      expect(normalizePhone(input), isNull, reason: input);
    }
  });

  test('prices have two decimals', () {
    expect(formatPrice(2.5), '2.50 د.أ');
  });
}
