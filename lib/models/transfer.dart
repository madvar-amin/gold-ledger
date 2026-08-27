/// حواله بین دو مشتری: بخشی از بدهی/طلب یک نفر به نفر دیگر منتقل می‌شود.
class Transfer {
  final int? id;
  final DateTime date;
  final int fromCustomerId;
  final int toCustomerId;
  final double amount;
  final String note;

  Transfer({
    this.id,
    required this.date,
    required this.fromCustomerId,
    required this.toCustomerId,
    required this.amount,
    this.note = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'fromCustomerId': fromCustomerId,
      'toCustomerId': toCustomerId,
      'amount': amount,
      'note': note,
    };
  }

  factory Transfer.fromMap(Map<String, dynamic> map) {
    return Transfer(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      fromCustomerId: map['fromCustomerId'] as int,
      toCustomerId: map['toCustomerId'] as int,
      amount: (map['amount'] as num).toDouble(),
      note: (map['note'] as String?) ?? '',
    );
  }
}
