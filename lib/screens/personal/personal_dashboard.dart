import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../models/personal_transaction.dart';
import '../../utils/jalali_utils.dart';
import '../../widgets/summary_card.dart';
import 'add_edit_personal_transaction.dart';
import 'charts_screen.dart';
import 'jalali_calendar_screen.dart';

class PersonalDashboard extends StatefulWidget {
  const PersonalDashboard({super.key});

  @override
  State<PersonalDashboard> createState() => _PersonalDashboardState();
}

class _PersonalDashboardState extends State<PersonalDashboard> {
  bool _loading = true;
  double _todayNet = 0;
  double _monthIncome = 0;
  double _monthExpense = 0;
  List<PersonalTransaction> _recent = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final now = DateTime.now();
    final todayFrom = DateTime(now.year, now.month, now.day);
    final todayTo = todayFrom.add(const Duration(days: 1));
    final monthFrom = DateTime(now.year, now.month, 1);
    final monthTo = DateTime(now.year, now.month + 1, 1);

    final todayTx = await DBHelper.instance.getPersonalTransactions(from: todayFrom, to: todayTo);
    final monthTx = await DBHelper.instance.getPersonalTransactions(from: monthFrom, to: monthTo);
    final recent = await DBHelper.instance.getPersonalTransactions();

    setState(() {
      _todayNet = todayTx.fold(0, (s, t) => s + (t.isIncome ? t.amount : -t.amount));
      _monthIncome = monthTx.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
      _monthExpense = monthTx.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
      _recent = recent.take(10).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب‌داری شخصی'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const JalaliCalendarScreen()));
              _load();
            },
          ),
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PersonalChartsScreen()));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final changed = await Navigator.of(context)
              .push<bool>(MaterialPageRoute(builder: (_) => const AddEditPersonalTransactionScreen()));
          if (changed == true) _load();
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'خالص امروز',
                          value: formatToman(_todayNet),
                          icon: Icons.today,
                          color: _todayNet >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: 'خالص این ماه',
                          value: formatToman(_monthIncome - _monthExpense),
                          icon: Icons.calendar_view_month,
                          color: (_monthIncome - _monthExpense) >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'درآمد این ماه',
                          value: formatToman(_monthIncome),
                          icon: Icons.trending_up,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: 'هزینه این ماه',
                          value: formatToman(_monthExpense),
                          icon: Icons.trending_down,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('تراکنش‌های اخیر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (_recent.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('هنوز تراکنشی ثبت نکرده‌اید')),
                    )
                  else
                    ..._recent.map((t) => Card(
                          child: ListTile(
                            leading: Icon(
                              t.isIncome ? Icons.arrow_circle_up : Icons.arrow_circle_down,
                              color: t.isIncome ? Colors.green : Colors.red,
                            ),
                            title: Text(t.category),
                            subtitle: Text(formatJalaliShort(t.date)),
                            trailing: Text(
                              formatToman(t.amount),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: t.isIncome ? Colors.green.shade700 : Colors.red.shade700,
                              ),
                            ),
                            onTap: () async {
                              final changed = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(builder: (_) => AddEditPersonalTransactionScreen(existing: t)),
                              );
                              if (changed == true) _load();
                            },
                          ),
                        )),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}
