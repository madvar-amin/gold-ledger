/// یک معامله طلا با یک مشتری. نوع 'sell' یعنی فروش طلا از طرف من به مشتری
/// (طلای من کم می‌شود، پول نقدم زیاد می‌شود) و 'buy' یعنی خرید طلا از مشتری
/// (طلای من زیاد می‌شود، پول نقدم کم می‌شود).
class GoldTransaction {
  final int? id;
  final int customerId;
  final DateTime date;
  final String type; // 'buy' یا 'sell'
  final double weightGrams;
  final double pricePerGram;
  final double paidAmount; // مبلغ نقدی که همان لحظه رد و بدل شده
  final String note;

  GoldTransaction({
    this.id,
    required this.customerId,
    required this.date,
    required this.type,
    required this.weightGrams,
    required this.pricePerGram,
    this.paidAmount = 0,
    this.note = '',
  });

  bool get isSell => type == 'sell';
  bool get isBuy => type == 'buy';

  double get totalPrice => weightGrams * pricePerGram;

  /// مبلغی که هنوز تسویه نشده از این معامله (مثبت یعنی طلب/بدهی باقی مانده)
  double get remaining => totalPrice - paidAmount;

  /// اثر این معامله روی «مانده حساب مشتری» — مثبت یعنی مشتری بدهکار من است.
  double get balanceEffect => isSell ? remaining : -remaining;

  /// اثر این معامله روی موجودی گرمی طلای من — فروش کم می‌کند، خرید زیاد می‌کند.
  double get goldStockEffect => isBuy ? weightGrams : -weightGrams;

  /// اثر این معامله روی نقدینگی من — فروش نقد وارد می‌کند، خرید نقد خارج می‌کند.
  double get cashEffect => isSell ? paidAmount : -paidAmount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'date': date.toIso8601String(),
      'type': type,
      'weightGrams': weightGrams,
      'pricePerGram': pricePerGram,
      'paidAmount': paidAmount,
      'note': note,
    };
  }

  factory GoldTransaction.fromMap(Map<String, dynamic> map) {
    return GoldTransaction(
      id: map['id'] as int?,
      customerId: map['customerId'] as int,
      date: DateTime.parse(map['date'] as String),
      type: map['type'] as String,
      weightGrams: (map['weightGrams'] as num).toDouble(),
      pricePerGram: (map['pricePerGram'] as num).toDouble(),
      paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0,
      note: (map['note'] as String?) ?? '',
    );
  }
}
