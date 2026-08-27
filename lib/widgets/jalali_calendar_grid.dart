import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../utils/jalali_utils.dart';

/// یک شبکه تقویم شمسی ماهانه با قابلیت نمایش رنگ برای هر روز (بر اساس داده‌ای
/// که والد فراهم می‌کند) و کال‌بک برای انتخاب روز.
class JalaliCalendarGrid extends StatelessWidget {
  final Jalali displayedMonth;
  final DateTime? selectedDate;
  final void Function(DateTime day) onDaySelected;

  /// برای هر روز (کلید = تاریخ میلادی نرمال‌شده به نیمه‌شب) یک رنگ اختیاری
  /// برمی‌گرداند، مثلاً سبز برای روزهایی که سود بیشتر بوده.
  final Color? Function(DateTime day)? dayColor;

  const JalaliCalendarGrid({
    super.key,
    required this.displayedMonth,
    required this.onDaySelected,
    this.selectedDate,
    this.dayColor,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = Jalali(displayedMonth.year, displayedMonth.month, 1);
    final monthLength = firstDay.monthLength;
    final firstWeekdayIndex = (firstDay.toDateTime().weekday + 1) % 7; // 0=شنبه

    final cells = <Widget>[];
    for (final w in kJalaliWeekDays) {
      cells.add(Center(
        child: Text(
          w.substring(0, 1),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ));
    }
    for (var i = 0; i < firstWeekdayIndex; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= monthLength; day++) {
      final jalaliDay = Jalali(displayedMonth.year, displayedMonth.month, day);
      final gregDay = jalaliDay.toDateTime();
      final normalized = DateTime(gregDay.year, gregDay.month, gregDay.day);
      final isSelected = selectedDate != null &&
          normalized.year == selectedDate!.year &&
          normalized.month == selectedDate!.month &&
          normalized.day == selectedDate!.day;
      final isToday = _isToday(normalized);
      final color = dayColor?.call(normalized);

      cells.add(GestureDetector(
        onTap: () => onDaySelected(normalized),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : (color ?? Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: isToday && !isSelected
                ? Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '$day',
            style: TextStyle(
              color: isSelected ? Colors.white : null,
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ));
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cells,
    );
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }
}
