
enum TxType { saving, expense }

class TransactionModel {
  final int? id;
  final TxType type;
  final double amount;
  final String category;
  final String date;
  final String? note;

  TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type == TxType.saving ? 'saving' : 'expense',
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      type: (map['type'] as String) == 'saving' ? TxType.saving : TxType.expense,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      date: map['date'] as String,
      note: map['note'] as String?,
    );
  }
}
