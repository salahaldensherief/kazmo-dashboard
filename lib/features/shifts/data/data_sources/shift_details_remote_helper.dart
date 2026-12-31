import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/shift_audit_log_model.dart';
import '../models/shift_expense_model.dart';
import '../models/shift_payment_model.dart';

class ShiftDetailsRemoteHelper {
  final SupabaseClient _supabase;

  ShiftDetailsRemoteHelper(this._supabase);

  Future<void> addShiftExpense(ShiftExpenseModel expense) async {
    debugPrint(
      '🔵 [ShiftDetailsRemoteHelper] Adding shift expense through RPC: shiftId=${expense.shiftId}',
    );

    await _supabase.rpc(
      'add_shift_expense',
      params: {
        'p_shift_id': expense.shiftId,
        'p_amount': expense.amount,
        'p_reason': expense.reason,
        'p_type': expense.type,
      },
    );

    debugPrint(
      '🟢 [ShiftDetailsRemoteHelper] Added shift expense successfully',
    );
  }

  Future<Map<String, String>> _loadProfileNames(
    Iterable<String?> rawIds,
  ) async {
    final ids = rawIds
        .whereType<String>()
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (ids.isEmpty) return const {};
    try {
      final rows = await _supabase
          .from('profiles')
          .select('id, full_name')
          .inFilter('id', ids);
      final map = <String, String>{};
      for (final raw in (rows as List)) {
        final row = Map<String, dynamic>.from(raw as Map);
        final id = row['id']?.toString() ?? '';
        final name = row['full_name']?.toString().trim() ?? '';
        if (id.isNotEmpty && name.isNotEmpty) {
          map[id] = name;
        }
      }
      return map;
    } on Object catch (e) {
      debugPrint('⚠️ [ShiftDetailsRemoteHelper] _loadProfileNames error: $e');
      return const {};
    }
  }

  Future<List<ShiftExpenseModel>> fetchShiftExpenses(String shiftId) async {
    debugPrint(
      '🔵 [ShiftDetailsRemoteHelper] Fetching shift expenses for shiftId: $shiftId',
    );
    final response = await _supabase
        .from('shift_expenses')
        .select('*')
        .eq('shift_id', shiftId)
        .order('created_at', ascending: false);

    final rows = (response as List)
        .map((json) => Map<String, dynamic>.from(json as Map))
        .toList();
    final names = await _loadProfileNames(
      rows.map((r) => r['created_by']?.toString()),
    );

    return rows.map((json) {
      final createdBy = json['created_by']?.toString();
      if (createdBy != null && names.containsKey(createdBy)) {
        json['created_by_name'] = names[createdBy];
      }
      return ShiftExpenseModel.fromJson(json);
    }).toList();
  }

  Future<List<ShiftPaymentModel>> fetchShiftPayments(String shiftId) async {
    // A booking price is not a receipt. Surface ledger errors to the caller.
    final response = await _supabase
        .from('shift_payments')
        .select('*')
        .eq('shift_id', shiftId)
        .order('created_at', ascending: false);
    return response.map(ShiftPaymentModel.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> fetchShiftBookings(String shiftId) async {
    try {
      debugPrint(
        '🔵 [ShiftDetailsRemoteHelper] Fetching shift bookings for shiftId: $shiftId',
      );
      final response = await _supabase
          .from('bookings')
          .select('*, rooms:room_id(name, name_ar, name_en)')
          .eq('shift_id', shiftId)
          .order('created_at', ascending: false);

      final rows = (response as List)
          .map((json) => Map<String, dynamic>.from(json as Map))
          .toList();
      final names = await _loadProfileNames(
        rows.map((r) => r['user_id']?.toString()),
      );
      for (final row in rows) {
        final userId = row['user_id']?.toString();
        final fullName = userId != null ? names[userId] : null;
        if (fullName != null && fullName.isNotEmpty) {
          row['profiles'] = {'full_name': fullName};
        }
      }
      return rows;
    } on Object catch (e) {
      debugPrint('⚠️ [ShiftDetailsRemoteHelper] fetchShiftBookings error: $e');
      return [];
    }
  }

  Future<List<ShiftAuditLogModel>> fetchShiftAuditLogs(String shiftId) async {
    try {
      debugPrint(
        '🔵 [ShiftDetailsRemoteHelper] Fetching shift audit logs for shiftId: $shiftId',
      );
      final response = await _supabase
          .from('shift_audit_logs')
          .select('*')
          .eq('shift_id', shiftId)
          .order('created_at', ascending: false);

      final rows = (response as List)
          .map((json) => Map<String, dynamic>.from(json as Map))
          .toList();
      final names = await _loadProfileNames(
        rows.map((r) => r['actor_user_id']?.toString()),
      );

      return rows.map((json) {
        final actorId = json['actor_user_id']?.toString();
        if (actorId != null && names.containsKey(actorId)) {
          json['actor_name'] = names[actorId];
        }
        return ShiftAuditLogModel.fromJson(json);
      }).toList();
    } on Object catch (e) {
      debugPrint('⚠️ [ShiftDetailsRemoteHelper] fetchShiftAuditLogs error: $e');
      return [];
    }
  }
}
