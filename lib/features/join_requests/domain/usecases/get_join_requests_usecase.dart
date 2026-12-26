import '../entities/join_request_status.dart';
import '../entities/lounge_join_request.dart';
import '../repositories/join_request_repository.dart';

class GetJoinRequestsUseCase {
  final JoinRequestRepository _repository;

  const GetJoinRequestsUseCase(this._repository);

  Future<List<LoungeJoinRequest>> call({
    JoinRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) {
    return _repository.getRequests(
      status: status,
      limit: limit,
      offset: offset,
    );
  }
}
