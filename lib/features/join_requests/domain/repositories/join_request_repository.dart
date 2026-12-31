import '../entities/join_request_review_result.dart';
import '../entities/join_request_status.dart';
import '../entities/lounge_join_request.dart';

abstract class JoinRequestRepository {
  Future<void> submitRequest({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  });

  Future<List<LoungeJoinRequest>> getRequests({
    JoinRequestStatus? status,
    int limit = 50,
    int offset = 0,
  });

  Future<JoinRequestReviewResult> approveRequest({
    required String requestId,
    required String defaultPassword,
    required String dashboardUrl,
  });

  Future<JoinRequestReviewResult> rejectRequest({
    required String requestId,
    required String rejectionReason,
  });
}
