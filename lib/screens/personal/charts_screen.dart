import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../db/db_helper.dart';
import '../../models/personal_transaction.dart';
import '../../utils/jalali_utils.dart';

class PersonalChartsScreen extends StatefulWidget {
  const PersonalChartsScreen({super.key});

  @override
  State<PersonalChartsScreen> createState() => _PersonalChartsScreenState();
}

class _PersonalChartsScreenState extends State<PersonalChartsScreen> {
  bool _loading = true;
  late Jalali _month;
  List<PersonalTransaction> _txs = [];

  @override
  void initState() {
    super.initState();
    _month = Jalali.fromDateTime(DateTime.now());
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final first = Jalali(_month.year, _month.month, 1);
    final from = first.toDateTime();
    final to = Jalali(_month.year, _month.month, first.monthLength)
        .toDateTime()
        .add(const Duration(days: 1));
    final txs = await DBHelper.instance.getPersonalTransactions(from: from, to: to);
    setState(() {
      _txs = txs;
      _loading = false;
    });
  }

  void _changeMonth(int delta) {
    setState(() {
      var year = _month.year;
      var month = _month.month + delta;
      if (month > 12) {
        month = 1;
        year += 1;
      } else if (month < 1) {
        month = 12;
        year -= 1;
      }
      _month = Jalali(year, month, 1);
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final totalIncome = _txs.where((t) => t.isIncome).fold<double>(0, (s, t) => s + t.amount);
    final totalExpense = _txs.where((t) => !t.isIncome).fold<double>(0, (s, t) => s + t.amount);

    final expenseByCategory = <String, double>{};
    for (final t in _txs.where((t) => !t.isIncome)) {
      expenseByCategory[t.category] = (expenseByCategory[t.category] ?? 0) + t.amount;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('نمودارها')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: () => _changeMonth(-1), icon: const Icon(Icons.chevron_right)),
                    Text('${kJalaliMonthNames[_month.month - 1]} ${_month.year}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_left)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('درآمد در برابر هزینه', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: totalIncome == 0 && totalExpense == 0
                      ? const Center(child: Text('داده‌ای برای این ماه نیست'))
                      : BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: [totalIncome, totalExpense].reduce((a, b) => a > b ? a : b) * 1.2 + 1,
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return Text(value == 0 ? 'درآمد' : 'هزینه');
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: false),
                            barGroups: [
                              BarChartGroupData(x: 0, barRods: [
                                BarChartRodData(toY: totalIncome, color: Colors.green, width: 32, borderRadius: BorderRadius.circular(6)),
                              ]),
                              BarChartGroupData(x: 1, barRods: [
                                BarChartRodData(toY: totalExpense, color: Colors.red, width: 32, borderRadius: BorderRadius.circular(6)),
                              ]),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'خالص ماه: ${formatToman(totalIncome - totalExpense)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: (totalIncome - totalExpense) >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                    ),
                  ),
                ),
                const Divider(height: 40),
                const Text('هزینه‌ها به تفکیک دسته‌بندی', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (expenseByCategory.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('هزینه‌ای برای این ماه ثبت نشده است')),
                  )
                else
                  SizedBox(
                    height: 240,
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sections: _buildPieSections(expenseByCategory, totalExpense),
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            children: expenseByCategory.entries.map((e) {
                              final idx = expenseByCategory.keys.toList().indexOf(e.key);
                              return Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: _pieColors[idx % _pieColors.length],
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(e.key, style: const TextStyle(fontSize: 12))),
                                  Text(formatNumber(e.value), style: const TextStyle(fontSize: 12)),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  static const _pieColors = [
    Colors.orange,
    Colors.blue,
    Colors.purple,
    Colors.teal,
    Colors.brown,
    Colors.pink,
    Colors.indigo,
  ];

  List<PieChartSectionData> _buildPieSections(Map<String, double> data, double total) {
    final entries = data.entries.toList();
    return List.generate(entries.length, (i) {
      final e = entries[i];
      final percent = total == 0 ? 0 : (e.value / total * 100);
      return PieChartSectionData(
        value: e.value,
        color: _pieColors[i % _pieColors.length],
        title: '${percent.toStringAsFixed(0)}%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
      );
    });
  }
}
