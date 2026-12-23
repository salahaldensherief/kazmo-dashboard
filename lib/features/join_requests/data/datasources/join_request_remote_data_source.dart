import '../../domain/entities/join_request_review_result.dart';
import '../../domain/entities/join_request_status.dart';
import '../models/lounge_join_request_model.dart';

abstract class JoinRequestRemoteDataSource {
  Future<void> submitRequest({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  });

  Future<List<LoungeJoinRequestModel>> getRequests({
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
