import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../models/customer.dart';
import '../../models/gold_transaction.dart';
import '../../models/transfer.dart';
import '../../utils/jalali_utils.dart';
import '../../widgets/summary_card.dart';
import 'add_gold_transaction_screen.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Customer customer;

  const CustomerDetailScreen({super.key, required this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  bool _loading = true;
  List<GoldTransaction> _txs = [];
  List<Transfer> _transfers = [];
  Map<int, String> _customerNames = {};
  double _balance = 0;
  double _goldNet = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final txs = await DBHelper.instance.getGoldTransactions(customerId: widget.customer.id);
    final transfers = await DBHelper.instance.getTransfers(customerId: widget.customer.id);
    final customers = await DBHelper.instance.getCustomers();

    double balance = 0;
    double goldNet = 0;
    for (final t in txs) {
      balance += t.balanceEffect;
      goldNet += t.isSell ? -t.weightGrams : t.weightGrams;
    }
    for (final tr in transfers) {
      if (tr.fromCustomerId == widget.customer.id) balance -= tr.amount;
      if (tr.toCustomerId == widget.customer.id) balance += tr.amount;
    }

    setState(() {
      _txs = txs;
      _transfers = transfers;
      _customerNames = {for (final c in customers) c.id!: c.name};
      _balance = balance;
      _goldNet = goldNet;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.customer.name)),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final changed = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => AddGoldTransactionScreen(customer: widget.customer)),
          );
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
                          title: _balance >= 0 ? 'بدهکار به من' : 'بستانکار از من',
                          value: formatToman(_balance.abs()),
                          icon: Icons.account_balance_wallet,
                          color: _balance >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: _goldNet >= 0 ? 'طلای طلبکار از او' : 'طلای بدهکار به او',
                          value: formatGrams(_goldNet.abs()),
                          icon: Icons.circle,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('تاریخچه معاملات و حواله‌ها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (_combinedHistory().isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('هنوز معامله‌ای ثبت نشده است')),
                    )
                  else
                    ..._combinedHistory(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  List<Widget> _combinedHistory() {
    final items = <_HistoryItem>[
      ..._txs.map((t) => _HistoryItem(t.date, _txTile(t))),
      ..._transfers.map((t) => _HistoryItem(t.date, _transferTile(t))),
    ];
    items.sort((a, b) => b.date.compareTo(a.date));
    return items.map((i) => i.widget).toList();
  }

  Widget _txTile(GoldTransaction t) {
    return Card(
      child: ListTile(
        leading: Icon(
          t.isSell ? Icons.sell : Icons.shopping_bag,
          color: t.isSell ? Colors.blue : Colors.orange,
        ),
        title: Text('${t.isSell ? 'فروش' : 'خرید'} ${formatGrams(t.weightGrams)} طلا'),
        subtitle: Text(
            '${formatJalaliShort(t.date)}  •  قیمت هر گرم: ${formatToman(t.pricePerGram)}\nدریافتی/پرداختی نقد: ${formatToman(t.paidAmount)}'),
        isThreeLine: true,
        trailing: Text(
          formatToman(t.totalPrice),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onTap: () async {
          final changed = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => AddGoldTransactionScreen(customer: widget.customer, existing: t),
            ),
          );
          if (changed == true) _load();
        },
      ),
    );
  }

  Widget _transferTile(Transfer t) {
    final isOutgoing = t.fromCustomerId == widget.customer.id;
    final otherId = isOutgoing ? t.toCustomerId : t.fromCustomerId;
    final otherName = _customerNames[otherId] ?? '؟';
    return Card(
      color: Colors.purple.withOpacity(0.06),
      child: ListTile(
        leading: Icon(Icons.compare_arrows, color: Colors.purple.shade400),
        title: Text(isOutgoing ? 'حواله به $otherName' : 'حواله از $otherName'),
        subtitle: Text(formatJalaliShort(t.date)),
        trailing: Text(formatToman(t.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _HistoryItem {
  final DateTime date;
  final Widget widget;
  _HistoryItem(this.date, this.widget);
}
