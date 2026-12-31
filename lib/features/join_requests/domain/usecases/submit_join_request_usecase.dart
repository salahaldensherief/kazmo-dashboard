import '../repositories/join_request_repository.dart';

class SubmitJoinRequestUseCase {
  final JoinRequestRepository _repository;

  const SubmitJoinRequestUseCase(this._repository);

  Future<void> call({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  }) {
    return _repository.submitRequest(
      ownerName: ownerName,
      email: email,
      phone: phone,
      loungeName: loungeName,
      city: city,
      address: address,
      notes: notes,
    );
  }
}
