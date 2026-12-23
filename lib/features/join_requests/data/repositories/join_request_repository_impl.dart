import '../../domain/entities/join_request_review_result.dart';
import '../../domain/entities/join_request_status.dart';
import '../../domain/entities/lounge_join_request.dart';
import '../../domain/repositories/join_request_repository.dart';
import '../datasources/join_request_remote_data_source.dart';

class JoinRequestRepositoryImpl implements JoinRequestRepository {
  final JoinRequestRemoteDataSource _remoteDataSource;

  const JoinRequestRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> submitRequest({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  }) {
    return _remoteDataSource.submitRequest(
      ownerName: ownerName,
      email: email,
      phone: phone,
      loungeName: loungeName,
      city: city,
      address: address,
      notes: notes,
    );
  }

  @override
  Future<List<LoungeJoinRequest>> getRequests({
    JoinRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) {
    return _remoteDataSource.getRequests(
      status: status,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<JoinRequestReviewResult> approveRequest({
    required String requestId,
    required String defaultPassword,
    required String dashboardUrl,
  }) {
    return _remoteDataSource.approveRequest(
      requestId: requestId,
      defaultPassword: defaultPassword,
      dashboardUrl: dashboardUrl,
    );
  }

  @override
  Future<JoinRequestReviewResult> rejectRequest({
    required String requestId,
    required String rejectionReason,
  }) {
    return _remoteDataSource.rejectRequest(
      requestId: requestId,
      rejectionReason: rejectionReason,
    );
  }
}
