import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../models/customer.dart';
import '../../models/transfer.dart';
import '../../utils/jalali_utils.dart';

/// ثبت حواله: انتقال بخشی از بدهی/طلب یک مشتری به مشتری دیگر.
class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  List<Customer> _customers = [];
  Customer? _from;
  Customer? _to;
  DateTime _date = DateTime.now();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final customers = await DBHelper.instance.getCustomers();
    setState(() {
      _customers = customers;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ثبت حواله بین دو نفر')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _customers.length < 2
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'برای ثبت حواله حداقل به دو مشتری نیاز است. ابتدا مشتری‌های بیشتری اضافه کنید.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'مبلغ مشخص‌شده از بدهی/طلبِ «فرستنده» کم و به «گیرنده» اضافه می‌شود.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<Customer>(
                        value: _from,
                        decoration: const InputDecoration(labelText: 'از طرف (فرستنده)', border: OutlineInputBorder()),
                        items: _customers
                            .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _from = v),
                        validator: (v) => v == null ? 'فرستنده را انتخاب کنید' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<Customer>(
                        value: _to,
                        decoration: const InputDecoration(labelText: 'به طرف (گیرنده)', border: OutlineInputBorder()),
                        items: _customers
                            .where((c) => c.id != _from?.id)
                            .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _to = v),
                        validator: (v) => v == null ? 'گیرنده را انتخاب کنید' : null,
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('تاریخ'),
                        subtitle: Text(formatJalaliFull(_date)),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _date = picked);
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountController,
                        decoration: const InputDecoration(labelText: 'مبلغ حواله (تومان)', border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'مبلغ را وارد کنید';
                          if (double.tryParse(v) == null) return 'عدد معتبر نیست';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(labelText: 'توضیحات (اختیاری)', border: OutlineInputBorder()),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _save,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('ثبت حواله'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_from!.id == _to!.id) return;
    final transfer = Transfer(
      date: _date,
      fromCustomerId: _from!.id!,
      toCustomerId: _to!.id!,
      amount: double.parse(_amountController.text),
      note: _noteController.text.trim(),
    );
    await DBHelper.instance.insertTransfer(transfer);
    if (mounted) Navigator.of(context).pop(true);
  }
}
