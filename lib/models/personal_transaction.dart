/// یک تراکنش در حساب‌داری شخصی (درآمد یا هزینه روزانه)
class PersonalTransaction {
  final int? id;
  final DateTime date;
  final String type; // 'income' یا 'expense'
  final String category;
  final double amount;
  final String note;

  PersonalTransaction({
    this.id,
    required this.date,
    required this.type,
    required this.category,
    required this.amount,
    this.note = '',
  });

  bool get isIncome => type == 'income';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'type': type,
      'category': category,
      'amount': amount,
      'note': note,
    };
  }

  factory PersonalTransaction.fromMap(Map<String, dynamic> map) {
    return PersonalTransaction(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      type: map['type'] as String,
      category: map['category'] as String,
      amount: (map['amount'] as num).toDouble(),
      note: (map['note'] as String?) ?? '',
    );
  }

  PersonalTransaction copyWith({
    int? id,
    DateTime? date,
    String? type,
    String? category,
    double? amount,
    String? note,
  }) {
    return PersonalTransaction(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }
}

/// دسته‌بندی‌های پیش‌فرض برای درآمد و هزینه شخصی
const List<String> kIncomeCategories = [
  'حقوق',
  'سود کاری',
  'هدیه',
  'فروش وسیله',
  'سایر درآمدها',
];

const List<String> kExpenseCategories = [
  'خوراک',
  'حمل و نقل',
  'قبض و اجاره',
  'خرید',
  'درمان',
  'تفریح',
  'سایر هزینه‌ها',
];
