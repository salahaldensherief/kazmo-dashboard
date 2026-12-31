import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/join_request_review_result.dart';
import '../../domain/entities/join_request_status.dart';
import '../models/lounge_join_request_model.dart';
import 'join_request_remote_data_source.dart';

class JoinRequestRemoteDataSourceImpl implements JoinRequestRemoteDataSource {
  final SupabaseClient _client;

  const JoinRequestRemoteDataSourceImpl(this._client);

  @override
  Future<void> submitRequest({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  }) async {
    await _client.from('lounge_join_requests').insert({
      'owner_name': ownerName.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'lounge_name': loungeName.trim(),
      'city': city.trim(),
      if (address != null && address.trim().isNotEmpty)
        'address': address.trim(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
  }

  @override
  Future<List<LoungeJoinRequestModel>> getRequests({
    JoinRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) async {
    final safeLimit = limit.clamp(1, 100);
    final safeOffset = offset < 0 ? 0 : offset;
    var query = _client.from('lounge_join_requests').select();
    if (status != null) {
      query = query.eq('status', status.name);
    }
    final response = await query
        .order('created_at', ascending: false)
        .range(safeOffset, safeOffset + safeLimit - 1);
    return (response as List<dynamic>)
        .map(
          (row) => LoungeJoinRequestModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  @override
  Future<JoinRequestReviewResult> approveRequest({
    required String requestId,
    required String defaultPassword,
    required String dashboardUrl,
  }) async {
    final res = await _client.functions.invoke(
      'review-lounge-join-request',
      body: {
        'request_id': requestId,
        'action': 'approve',
        'default_password': defaultPassword,
        'dashboard_url': dashboardUrl,
      },
    );
    final data = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    if (res.status >= 400 || data['ok'] != true) {
      return JoinRequestReviewResult(
        success: false,
        emailStatus: 'failed',
        errorCode: (data['error'] ?? 'approve_failed').toString(),
      );
    }
    return JoinRequestReviewResult(
      success: true,
      emailStatus: (data['email_status'] ?? 'not_configured').toString(),
    );
  }

  @override
  Future<JoinRequestReviewResult> rejectRequest({
    required String requestId,
    required String rejectionReason,
  }) async {
    final res = await _client.functions.invoke(
      'review-lounge-join-request',
      body: {
        'request_id': requestId,
        'action': 'reject',
        'rejection_reason': rejectionReason.trim(),
      },
    );
    final data = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    if (res.status >= 400 || data['ok'] != true) {
      return JoinRequestReviewResult(
        success: false,
        emailStatus: 'failed',
        errorCode: (data['error'] ?? 'reject_failed').toString(),
      );
    }
    return JoinRequestReviewResult(
      success: true,
      emailStatus: (data['email_status'] ?? 'not_configured').toString(),
    );
  }
}
