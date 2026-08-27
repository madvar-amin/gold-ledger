/// یک شخص (مشتری) که با او معامله طلا انجام می‌شود
class Customer {
  final int? id;
  final String name;
  final String phone;
  final String note;

  Customer({
    this.id,
    required this.name,
    this.phone = '',
    this.note = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'note': note,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: (map['phone'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
    );
  }

  Customer copyWith({int? id, String? name, String? phone, String? note}) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      note: note ?? this.note,
    );
  }
}
