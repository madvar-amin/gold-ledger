import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../models/customer.dart';
import '../../utils/jalali_utils.dart';
import 'customer_detail_screen.dart';
import 'inventory_screen.dart';
import 'transfer_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  bool _loading = true;
  List<Customer> _customers = [];
  Map<int, double> _balances = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final customers = await DBHelper.instance.getCustomers();
    final allTx = await DBHelper.instance.getAllGoldTransactions();
    final allTransfers = await DBHelper.instance.getTransfers();

    final balances = <int, double>{};
    for (final c in customers) {
      balances[c.id!] = 0;
    }
    for (final t in allTx) {
      balances[t.customerId] = (balances[t.customerId] ?? 0) + t.balanceEffect;
    }
    for (final tr in allTransfers) {
      balances[tr.fromCustomerId] = (balances[tr.fromCustomerId] ?? 0) - tr.amount;
      balances[tr.toCustomerId] = (balances[tr.toCustomerId] ?? 0) + tr.amount;
    }

    setState(() {
      _customers = customers;
      _balances = balances;
      _loading = false;
    });
  }

  Future<void> _addCustomerDialog() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن مشتری جدید'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'نام مشتری'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'شماره تماس (اختیاری)'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('ذخیره')),
        ],
      ),
    );
    if (result == true && nameController.text.trim().isNotEmpty) {
      await DBHelper.instance
          .insertCustomer(Customer(name: nameController.text.trim(), phone: phoneController.text.trim()));
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalReceivable = _balances.values.where((b) => b > 0).fold<double>(0, (s, b) => s + b);
    final totalPayable = _balances.values.where((b) => b < 0).fold<double>(0, (s, b) => s - b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب‌داری کاری (طلا)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const InventoryScreen()))
                .then((_) => _load()),
            tooltip: 'موجودی و خلاصه کاری',
          ),
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            onPressed: () async {
              final changed = await Navigator.of(context)
                  .push<bool>(MaterialPageRoute(builder: (_) => const TransferScreen()));
              if (changed == true) _load();
            },
            tooltip: 'ثبت حواله بین دو نفر',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCustomerDialog,
        child: const Icon(Icons.person_add),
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
                        child: _totalCard('جمع طلب از مشتری‌ها', totalReceivable, Colors.green),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _totalCard('جمع بدهی به مشتری‌ها', totalPayable, Colors.red),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('مشتری‌ها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (_customers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('هنوز مشتری‌ای اضافه نکرده‌اید')),
                    )
                  else
                    ..._customers.map((c) {
                      final balance = _balances[c.id] ?? 0;
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0] : '?')),
                          title: Text(c.name),
                          subtitle: c.phone.isNotEmpty ? Text(c.phone) : null,
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                balance == 0
                                    ? 'تسویه'
                                    : (balance > 0 ? 'بدهکار' : 'بستانکار'),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: balance == 0
                                      ? Colors.grey
                                      : (balance > 0 ? Colors.green.shade700 : Colors.red.shade700),
                                ),
                              ),
                              Text(
                                formatToman(balance.abs()),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: balance == 0
                                      ? Colors.grey
                                      : (balance > 0 ? Colors.green.shade700 : Colors.red.shade700),
                                ),
                              ),
                            ],
                          ),
                          onTap: () async {
                            await Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => CustomerDetailScreen(customer: c),
                            ));
                            _load();
                          },
                        ),
                      );
                    }),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _totalCard(String title, double value, Color color) {
    return Card(
      color: color.withOpacity(0.12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 12, color: color)),
            const SizedBox(height: 6),
            Text(formatToman(value), style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
