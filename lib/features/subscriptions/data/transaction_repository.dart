import 'package:flutter/foundation.dart';

import '../../../core/database/local_database.dart';
import '../../../core/services/auth_service.dart';
import '../models/transaction_record.dart';

class TransactionRepository {
  TransactionRepository({LocalDatabase? database})
      : _database = database ?? LocalDatabase.instance;

  final LocalDatabase _database;
  static final List<TransactionRecord> _webRecords = [];
  int get _userId => AuthService.currentUser?.id ?? 1;

  Future<void> insert(TransactionRecord record) async {
    if (kIsWeb) {
      _webRecords.add(record);
      return;
    }
    final database = await _database.database;
    await database.insert('transaction_records', record.toMap(userId: _userId)..remove('id'));
  }

  Future<List<TransactionRecord>> getForMonth(DateTime month) async {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    if (kIsWeb) {
      return _webRecords.where((record) =>
          !record.transactionDate.isBefore(start) && record.transactionDate.isBefore(end)).toList();
    }
    final database = await _database.database;
    final rows = await database.query(
      'transaction_records',
      where: 'user_id = ? AND transaction_date >= ? AND transaction_date < ?',
      whereArgs: [
        _userId,
        start.toUtc().toIso8601String(),
        end.toUtc().toIso8601String(),
      ],
      orderBy: 'transaction_date DESC',
    );
    return rows.map(TransactionRecord.fromMap).toList();
  }
}
