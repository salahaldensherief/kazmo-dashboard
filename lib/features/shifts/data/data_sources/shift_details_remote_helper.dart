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

  Future<List<ShiftExpenseModel>> fetchShiftExpenses(String shiftId) async {
    debugPrint(
      '🔵 [ShiftDetailsRemoteHelper] Fetching shift expenses for shiftId: $shiftId',
    );
    final response = await _supabase
        .from('shift_expenses')
        .select('*, profiles:created_by(full_name)')
        .eq('shift_id', shiftId)
        .order('created_at', ascending: false);

    return (response as List)
        .map(
          (json) => ShiftExpenseModel.fromJson(
            Map<String, dynamic>.from(json as Map),
          ),
        )
        .toList();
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
          .select(
            '*, profiles:user_id(full_name, phone_number), rooms:room_id(name)',
          )
          .eq('shift_id', shiftId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Map<String, dynamic>.from(json as Map))
          .toList();
    } catch (e) {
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
          .select('*, profiles:actor_user_id(full_name)')
          .eq('shift_id', shiftId)
          .order('created_at', ascending: false);

      return (response as List)
          .map(
            (json) => ShiftAuditLogModel.fromJson(
              Map<String, dynamic>.from(json as Map),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('⚠️ [ShiftDetailsRemoteHelper] fetchShiftAuditLogs error: $e');
      return [];
    }
  }
}
