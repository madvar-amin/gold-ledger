import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../db/db_helper.dart';
import '../../models/personal_transaction.dart';
import '../../utils/jalali_utils.dart';
import '../../widgets/jalali_calendar_grid.dart';
import 'add_edit_personal_transaction.dart';

class JalaliCalendarScreen extends StatefulWidget {
  const JalaliCalendarScreen({super.key});

  @override
  State<JalaliCalendarScreen> createState() => _JalaliCalendarScreenState();
}

class _JalaliCalendarScreenState extends State<JalaliCalendarScreen> {
  late Jalali _displayedMonth;
  DateTime _selectedDate = DateTime.now();
  Map<String, double> _dailyNet = {}; // key: yyyy-MM-dd -> net (income-expense)
  List<PersonalTransaction> _selectedDayTx = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _displayedMonth = Jalali.fromDateTime(DateTime.now());
    _load();
  }

  String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Future<void> _load() async {
    setState(() => _loading = true);
    final firstOfMonth = Jalali(_displayedMonth.year, _displayedMonth.month, 1);
    final from = firstOfMonth.toDateTime();
    final to = Jalali(_displayedMonth.year, _displayedMonth.month, firstOfMonth.monthLength)
        .toDateTime()
        .add(const Duration(days: 1));
    final all = await DBHelper.instance.getPersonalTransactions(from: from, to: to);
    final net = <String, double>{};
    for (final t in all) {
      final k = _key(t.date);
      net[k] = (net[k] ?? 0) + (t.isIncome ? t.amount : -t.amount);
    }
    final selectedTx = await DBHelper.instance.getPersonalTransactions(
      from: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      to: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day)
          .add(const Duration(days: 1)),
    );
    setState(() {
      _dailyNet = net;
      _selectedDayTx = selectedTx;
      _loading = false;
    });
  }

  Color? _colorForDay(DateTime day) {
    final net = _dailyNet[_key(day)];
    if (net == null || net == 0) return null;
    return net > 0 ? Colors.green.withOpacity(0.25) : Colors.red.withOpacity(0.25);
  }

  Future<void> _onDaySelected(DateTime day) async {
    setState(() => _selectedDate = day);
    final selectedTx = await DBHelper.instance.getPersonalTransactions(
      from: DateTime(day.year, day.month, day.day),
      to: DateTime(day.year, day.month, day.day).add(const Duration(days: 1)),
    );
    setState(() => _selectedDayTx = selectedTx);
  }

  void _changeMonth(int delta) {
    setState(() {
      var year = _displayedMonth.year;
      var month = _displayedMonth.month + delta;
      if (month > 12) {
        month = 1;
        year += 1;
      } else if (month < 1) {
        month = 12;
        year -= 1;
      }
      _displayedMonth = Jalali(year, month, 1);
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final selectedNet = _dailyNet[_key(_selectedDate)] ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('تقویم روزانه')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
            builder: (_) => AddEditPersonalTransactionScreen(initialDate: _selectedDate),
          ));
          if (changed == true) _load();
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_right)),
                    Text(
                      '${kJalaliMonthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_left)),
                  ],
                ),
                const SizedBox(height: 8),
                JalaliCalendarGrid(
                  displayedMonth: _displayedMonth,
                  selectedDate: _selectedDate,
                  onDaySelected: _onDaySelected,
                  dayColor: _colorForDay,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _legendDot(Colors.green.withOpacity(0.5), 'روز سودده'),
                    const SizedBox(width: 16),
                    _legendDot(Colors.red.withOpacity(0.5), 'روز زیان‌ده'),
                  ],
                ),
                const Divider(height: 32),
                Text(
                  formatJalaliFull(_selectedDate),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'خالص این روز: ${formatToman(selectedNet)}',
                  style: TextStyle(
                    color: selectedNet >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (_selectedDayTx.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('تراکنشی برای این روز ثبت نشده است')),
                  )
                else
                  ..._selectedDayTx.map((t) => Card(
                        child: ListTile(
                          leading: Icon(
                            t.isIncome ? Icons.arrow_circle_up : Icons.arrow_circle_down,
                            color: t.isIncome ? Colors.green : Colors.red,
                          ),
                          title: Text(t.category),
                          subtitle: t.note.isNotEmpty ? Text(t.note) : null,
                          trailing: Text(
                            formatToman(t.amount),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: t.isIncome ? Colors.green.shade700 : Colors.red.shade700,
                            ),
                          ),
                          onTap: () async {
                            final changed = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => AddEditPersonalTransactionScreen(existing: t),
                              ),
                            );
                            if (changed == true) _onDaySelected(_selectedDate).then((_) => _load());
                          },
                        ),
                      )),
                const SizedBox(height: 80),
              ],
            ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
