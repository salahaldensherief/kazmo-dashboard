import 'package:equatable/equatable.dart';
import 'join_request_status.dart';

class LoungeJoinRequest extends Equatable {
  final String id;
  final String ownerName;
  final String email;
  final String phone;
  final String loungeName;
  final String city;
  final String? address;
  final String? notes;
  final JoinRequestStatus status;
  final String? rejectionReason;
  final String emailStatus;
  final DateTime createdAt;

  const LoungeJoinRequest({
    required this.id,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.loungeName,
    required this.city,
    this.address,
    this.notes,
    required this.status,
    this.rejectionReason,
    required this.emailStatus,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    ownerName,
    email,
    phone,
    loungeName,
    city,
    address,
    notes,
    status,
    rejectionReason,
    emailStatus,
    createdAt,
  ];
}
