import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../models/customer.dart';
import '../../models/gold_transaction.dart';
import '../../utils/jalali_utils.dart';

class AddGoldTransactionScreen extends StatefulWidget {
  final Customer customer;
  final GoldTransaction? existing;

  const AddGoldTransactionScreen({super.key, required this.customer, this.existing});

  @override
  State<AddGoldTransactionScreen> createState() => _AddGoldTransactionScreenState();
}

class _AddGoldTransactionScreenState extends State<AddGoldTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late DateTime _date;
  final _weightController = TextEditingController();
  final _priceController = TextEditingController();
  final _paidController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? 'sell';
    _date = e?.date ?? DateTime.now();
    _weightController.text = e != null ? e.weightGrams.toString() : '';
    _priceController.text = e != null ? e.pricePerGram.toStringAsFixed(0) : '';
    _paidController.text = e != null ? e.paidAmount.toStringAsFixed(0) : '0';
    _noteController.text = e?.note ?? '';
  }

  double get _weight => double.tryParse(_weightController.text) ?? 0;
  double get _price => double.tryParse(_priceController.text) ?? 0;
  double get _total => _weight * _price;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.existing == null ? 'ثبت معامله جدید' : 'ویرایش معامله'} — ${widget.customer.name}'),
        actions: [
          if (widget.existing != null)
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'sell', label: Text('فروش طلا به مشتری'), icon: Icon(Icons.sell)),
                ButtonSegment(value: 'buy', label: Text('خرید طلا از مشتری'), icon: Icon(Icons.shopping_bag)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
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
              controller: _weightController,
              decoration: const InputDecoration(labelText: 'وزن طلا (گرم)', border: OutlineInputBorder()),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || double.tryParse(v) == null) ? 'وزن معتبر وارد کنید' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'قیمت هر گرم (تومان)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || double.tryParse(v) == null) ? 'قیمت معتبر وارد کنید' : null,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('مبلغ کل معامله:'),
                  Text(formatToman(_total), style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _paidController,
              decoration: InputDecoration(
                labelText: _type == 'sell' ? 'مبلغ نقدی دریافت‌شده (تومان)' : 'مبلغ نقدی پرداخت‌شده (تومان)',
                helperText: 'اگر معامله به‌صورت نسیه است، صفر یا مبلغ جزئی وارد کنید',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || double.tryParse(v) == null) ? 'عدد معتبر وارد کنید' : null,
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
                child: Text('ذخیره'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tx = GoldTransaction(
      id: widget.existing?.id,
      customerId: widget.customer.id!,
      date: _date,
      type: _type,
      weightGrams: _weight,
      pricePerGram: _price,
      paidAmount: double.parse(_paidController.text),
      note: _noteController.text.trim(),
    );
    if (widget.existing == null) {
      await DBHelper.instance.insertGoldTransaction(tx);
    } else {
      await DBHelper.instance.updateGoldTransaction(tx);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    await DBHelper.instance.deleteGoldTransaction(widget.existing!.id!);
    if (mounted) Navigator.of(context).pop(true);
  }
}
