import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../utils/jalali_utils.dart';
import '../../widgets/summary_card.dart';

/// خلاصه‌ی وضعیت کاری: موجودی طلا (گرم)، نقدینگی حاصل از معاملات،
/// و مجموع طلب/بدهی از همه مشتری‌ها.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  bool _loading = true;
  double _goldStock = 0;
  double _cashNet = 0;
  double _totalReceivable = 0;
  double _totalPayable = 0;
  int _buyCount = 0;
  int _sellCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final all = await DBHelper.instance.getAllGoldTransactions();
    double goldStock = 0;
    double cashNet = 0;
    double totalReceivable = 0;
    double totalPayable = 0;
    int buyCount = 0;
    int sellCount = 0;
    for (final t in all) {
      goldStock += t.goldStockEffect;
      cashNet += t.cashEffect;
      if (t.balanceEffect > 0) {
        totalReceivable += t.balanceEffect;
      } else {
        totalPayable += -t.balanceEffect;
      }
      if (t.isBuy) buyCount++;
      if (t.isSell) sellCount++;
    }
    setState(() {
      _goldStock = goldStock;
      _cashNet = cashNet;
      _totalReceivable = totalReceivable;
      _totalPayable = totalPayable;
      _buyCount = buyCount;
      _sellCount = sellCount;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('موجودی و خلاصه کاری')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SummaryCard(
                    title: 'موجودی فعلی طلا',
                    value: formatGrams(_goldStock),
                    icon: Icons.circle,
                    color: Colors.amber.shade800,
                  ),
                  const SizedBox(height: 12),
                  SummaryCard(
                    title: 'نقدینگی خالص حاصل از معاملات طلا',
                    value: formatToman(_cashNet),
                    icon: Icons.payments,
                    color: _cashNet >= 0 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'جمع طلب از مشتری‌ها',
                          value: formatToman(_totalReceivable),
                          icon: Icons.arrow_downward,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: 'جمع بدهی به مشتری‌ها',
                          value: formatToman(_totalPayable),
                          icon: Icons.arrow_upward,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'تعداد معاملات خرید',
                          value: '$_buyCount',
                          icon: Icons.shopping_bag,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: 'تعداد معاملات فروش',
                          value: '$_sellCount',
                          icon: Icons.sell,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.grey.shade100,
                    elevation: 0,
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'توضیح: هر بار که طلا می‌فروشید، موجودی طلا کم و نقدینگی شما زیاد می‌شود؛ '
                        'هر بار که طلا می‌خرید، موجودی طلا زیاد و نقدینگی شما کم می‌شود.',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
