import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// ابزارهای کمکی برای نمایش تاریخ شمسی و اعداد فارسی/تومان در سراسر برنامه.

const List<String> kJalaliMonthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

const List<String> kJalaliWeekDays = [
  'شنبه',
  'یک‌شنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنج‌شنبه',
  'جمعه',
];

Jalali toJalali(DateTime date) => Jalali.fromDateTime(date);

String formatJalaliFull(DateTime date) {
  final j = toJalali(date);
  final weekDay = kJalaliWeekDays[(date.weekday + 1) % 7];
  return '$weekDay ${j.day} ${kJalaliMonthNames[j.month - 1]} ${j.year}';
}

String formatJalaliShort(DateTime date) {
  final j = toJalali(date);
  return '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
}

final NumberFormat _numberFormat = NumberFormat('#,###');

String formatToman(num amount) {
  return '${_numberFormat.format(amount.round())} تومان';
}

String formatNumber(num amount) {
  if (amount == amount.roundToDouble()) {
    return _numberFormat.format(amount);
  }
  return NumberFormat('#,##0.##').format(amount);
}

String formatGrams(num grams) {
  return '${formatNumber(grams)} گرم';
}
