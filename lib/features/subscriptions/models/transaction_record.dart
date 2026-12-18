enum TransactionSource { manual, notification, ocr }

class TransactionRecord {
  const TransactionRecord({
    this.id,
    this.subscriptionId,
    required this.amount,
    required this.transactionDate,
    required this.source,
    this.merchantName,
  });

  final int? id;
  final int? subscriptionId;
  final int amount;
  final DateTime transactionDate;
  final TransactionSource source;
  final String? merchantName;

  factory TransactionRecord.fromMap(Map<String, Object?> map) =>
      TransactionRecord(
        id: map['id'] as int?,
        subscriptionId: map['subscription_id'] as int?,
        amount: map['amount'] as int,
        transactionDate:
            DateTime.parse(map['transaction_date'] as String).toLocal(),
        source: TransactionSource.values.byName(map['source'] as String),
        merchantName: map['merchant_name'] as String?,
      );

  Map<String, Object?> toMap({required int userId}) => {
        'id': id,
        'subscription_id': subscriptionId,
        'amount': amount,
        'transaction_date': transactionDate.toUtc().toIso8601String(),
        'source': source.name,
        'merchant_name': merchantName,
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'user_id': userId,
      };
}
