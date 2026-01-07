import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/database.dart';
import '../gamification/audit_engine.dart';
import '../gamification/user_stats_provider.dart';

// The AsyncNotifier for our expenses
class ExpenseNotifier extends AsyncNotifier<List<Expense>> {
  late AppDatabase _db;

  @override
  Future<List<Expense>> build() async {
    _db = AppDatabase();
    return _db.select(_db.expenses).get();
  }

  // Add a new expense
  Future<void> addExpense(double amount, String category, bool isWant) async {
    final newExpense = ExpensesCompanion.insert(
      id: const Uuid().v4(),
      amount: amount,
      category: category,
      isWant: isWant,
      timestamp: DateTime.now(),
    );

    // Update the state to loading
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      // 1. Save to local DB
      await _db.into(_db.expenses).insert(newExpense);

      // 2. Update user stats
      // final auditEngine = AuditEngine();
      // final currentStats = ref.read(userStatsProvider);
      // final newStats = auditEngine.processExpenses([newExpense], currentStats);
      // ref.read(userStatsProvider.notifier).updateUserStats(newStats);

      // 3. Fire-and-forget background sync
      _syncWithSupabase();

      // 4. Return the updated list of expenses
      return _db.select(_db.expenses).get();
    });
  }

  // Sync unsynced expenses with Supabase
  Future<void> _syncWithSupabase() async {
    // This will need to be updated to work with the new Drift data classes
  }
}

// The provider for the ExpenseNotifier
final expenseProvider = AsyncNotifierProvider<ExpenseNotifier, List<Expense>>(() {
  return ExpenseNotifier();
});
