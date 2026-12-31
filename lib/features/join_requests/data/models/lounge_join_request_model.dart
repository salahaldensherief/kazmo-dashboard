import '../../domain/entities/join_request_status.dart';
import '../../domain/entities/lounge_join_request.dart';

class LoungeJoinRequestModel extends LoungeJoinRequest {
  const LoungeJoinRequestModel({
    required super.id,
    required super.ownerName,
    required super.email,
    required super.phone,
    required super.loungeName,
    required super.city,
    super.address,
    super.notes,
    required super.status,
    super.rejectionReason,
    required super.emailStatus,
    required super.createdAt,
  });

  factory LoungeJoinRequestModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'pending').toString();
    final status = switch (rawStatus) {
      'approved' => JoinRequestStatus.approved,
      'rejected' => JoinRequestStatus.rejected,
      _ => JoinRequestStatus.pending,
    };

    return LoungeJoinRequestModel(
      id: (json['id'] ?? '').toString(),
      ownerName: (json['owner_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      loungeName: (json['lounge_name'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      status: status,
      rejectionReason: json['rejection_reason'] as String?,
      emailStatus: (json['email_status'] ?? 'pending').toString(),
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
