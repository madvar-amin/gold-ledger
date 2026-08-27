import 'package:flutter/material.dart';

import '../../db/db_helper.dart';
import '../../models/personal_transaction.dart';
import '../../utils/jalali_utils.dart';

class AddEditPersonalTransactionScreen extends StatefulWidget {
  final PersonalTransaction? existing;
  final DateTime? initialDate;

  const AddEditPersonalTransactionScreen({super.key, this.existing, this.initialDate});

  @override
  State<AddEditPersonalTransactionScreen> createState() =>
      _AddEditPersonalTransactionScreenState();
}

class _AddEditPersonalTransactionScreenState
    extends State<AddEditPersonalTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late DateTime _date;
  String? _category;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? 'expense';
    _date = e?.date ?? widget.initialDate ?? DateTime.now();
    _category = e?.category;
    _amountController.text = e != null ? e.amount.toStringAsFixed(0) : '';
    _noteController.text = e?.note ?? '';
  }

  List<String> get _categories => _type == 'income' ? kIncomeCategories : kExpenseCategories;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'ثبت تراکنش جدید' : 'ویرایش تراکنش'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'expense', label: Text('هزینه'), icon: Icon(Icons.south_west)),
                ButtonSegment(value: 'income', label: Text('درآمد'), icon: Icon(Icons.north_east)),
              ],
              selected: {_type},
              onSelectionChanged: (s) {
                setState(() {
                  _type = s.first;
                  _category = null;
                });
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ'),
              subtitle: Text(formatJalaliFull(_date)),
              trailing: const Icon(Icons.calendar_month),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'دسته‌بندی', border: OutlineInputBorder()),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'یک دسته‌بندی انتخاب کنید' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                  labelText: 'مبلغ (تومان)', border: OutlineInputBorder()),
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
                child: Text('ذخیره'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tx = PersonalTransaction(
      id: widget.existing?.id,
      date: _date,
      type: _type,
      category: _category!,
      amount: double.parse(_amountController.text),
      note: _noteController.text.trim(),
    );
    if (widget.existing == null) {
      await DBHelper.instance.insertPersonalTransaction(tx);
    } else {
      await DBHelper.instance.updatePersonalTransaction(tx);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    await DBHelper.instance.deletePersonalTransaction(widget.existing!.id!);
    if (mounted) Navigator.of(context).pop(true);
  }
}
