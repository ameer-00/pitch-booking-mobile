/// Jordan has stayed on UTC+3 all year since 2022.
const _jordanOffset = Duration(hours: 3);

/// Hours before noon belong to the night before, as in the API.
const _nightCutoffHour = 12;

const _weekdays = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

/// The clock reading in Jordan, whatever time zone the phone is set to.
DateTime toJordan(DateTime moment) => moment.toUtc().add(_jordanOffset);

DateTime tonight(DateTime now) {
  final local = toJordan(now);
  final today = DateTime(local.year, local.month, local.day);
  return local.hour < _nightCutoffHour ? DateTime(today.year, today.month, today.day - 1) : today;
}

DateTime addDays(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);

String formatTime(DateTime moment) {
  final local = toJordan(moment);
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${local.hour < 12 ? 'ص' : 'م'}';
}

bool isAfterMidnight(DateTime startsAt) => toJordan(startsAt).hour < _nightCutoffHour;

String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

String formatNight(DateTime night) => '${weekdayName(night)} ${night.day}/${night.month}';

/// "الليلة" and "بكرا" when they apply, else the weekday and date.
String relativeNight(DateTime night, DateTime now) {
  final first = tonight(now);
  final day = DateTime(night.year, night.month, night.day);
  if (day == first) return 'الليلة';
  if (day == addDays(first, 1)) return 'بكرا';
  return formatNight(night);
}

String formatPrice(double price) => '${price.toStringAsFixed(2)} د.أ';

String apiDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Converts Arabic digits, so a number typed on an Arabic keyboard works.
String toLatinDigits(String input) => input.replaceAllMapped(
      RegExp('[٠-٩]'),
      (match) => '${match[0]!.codeUnitAt(0) - 0x0660}',
    );

/// Returns a number such as +962790000000, or null when it isn't a Jordanian mobile.
String? normalizePhone(String input) {
  var digits = toLatinDigits(input).replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('00962')) {
    digits = digits.substring(5);
  } else if (digits.startsWith('962')) {
    digits = digits.substring(3);
  }
  if (digits.startsWith('0')) digits = digits.substring(1);
  return RegExp(r'^7[789]\d{7}$').hasMatch(digits) ? '+962$digits' : null;
}
