import '../entities/join_request_review_result.dart';
import '../repositories/join_request_repository.dart';

class ReviewJoinRequestUseCase {
  final JoinRequestRepository _repository;

  const ReviewJoinRequestUseCase(this._repository);

  Future<JoinRequestReviewResult> approve({
    required String requestId,
    required String defaultPassword,
    required String dashboardUrl,
  }) {
    return _repository.approveRequest(
      requestId: requestId,
      defaultPassword: defaultPassword,
      dashboardUrl: dashboardUrl,
    );
  }

  Future<JoinRequestReviewResult> reject({
    required String requestId,
    required String rejectionReason,
  }) {
    return _repository.rejectRequest(
      requestId: requestId,
      rejectionReason: rejectionReason,
    );
  }
}
