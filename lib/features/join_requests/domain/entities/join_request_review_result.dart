import 'package:equatable/equatable.dart';

class JoinRequestReviewResult extends Equatable {
  final bool success;
  final String emailStatus;
  final String? errorCode;

  const JoinRequestReviewResult({
    required this.success,
    required this.emailStatus,
    this.errorCode,
  });

  @override
  List<Object?> get props => [success, emailStatus, errorCode];
}
