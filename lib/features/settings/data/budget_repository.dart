import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../../core/database/local_database.dart';
import '../../../core/services/auth_service.dart';

class BudgetRepository {
  BudgetRepository({LocalDatabase? database})
      : _database = database ?? LocalDatabase.instance;

  final LocalDatabase _database;
  static const _legacyBudgetKey = 'subcut_monthly_budget';
  static const _secureStorage = FlutterSecureStorage();
  static final Map<String, int> _webBudgets = {};
  int get _userId => AuthService.currentUser?.id ?? 1;

  String _monthKey([DateTime? month]) {
    final date = month ?? DateTime.now();
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
  }

  Future<int?> getMonthlyBudget() async {
    final key = _monthKey();
    if (kIsWeb) return _webBudgets['$_userId:$key'];
    final database = await _database.database;
    final rows = await database.query('monthly_budgets',
        where: 'month_key = ? AND user_id = ?',
        whereArgs: [key, _userId],
        limit: 1);
    if (rows.isNotEmpty) return rows.first['amount'] as int;
    final legacy =
        int.tryParse(await _secureStorage.read(key: _legacyBudgetKey) ?? '');
    if (legacy != null && legacy > 0) {
      await saveMonthlyBudget(legacy);
    }
    return legacy;
  }

  Future<int?> getBudgetForMonth(DateTime month) async {
    final key = _monthKey(month);
    if (kIsWeb) return _webBudgets['$_userId:$key'];
    final database = await _database.database;
    final rows = await database.query('monthly_budgets',
        where: 'month_key = ? AND user_id = ?',
        whereArgs: [key, _userId],
        limit: 1);
    return rows.isEmpty ? null : rows.first['amount'] as int;
  }

  Future<void> saveMonthlyBudget(int amount) async {
    final key = _monthKey();
    if (kIsWeb) {
      _webBudgets['$_userId:$key'] = amount;
      return;
    }
    final database = await _database.database;
    await database.insert(
        'monthly_budgets',
        {
          'month_key': key,
          'amount': amount,
          'user_id': _userId,
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> clearMonthlyBudget() async {
    final key = _monthKey();
    if (kIsWeb) {
      _webBudgets.remove('$_userId:$key');
      return;
    }
    final database = await _database.database;
    await database.delete('monthly_budgets',
        where: 'month_key = ? AND user_id = ?', whereArgs: [key, _userId]);
  }
}
