import 'package:equatable/equatable.dart';
import '../domain/entities/join_request_status.dart';
import '../domain/entities/lounge_join_request.dart';
import 'join_request_op_status.dart';

class JoinRequestState extends Equatable {
  final JoinRequestOpStatus submitStatus;
  final JoinRequestOpStatus listStatus;
  final JoinRequestOpStatus reviewStatus;
  final List<LoungeJoinRequest> requests;
  final JoinRequestStatus? activeFilter;
  final bool hasMore;
  final String? errorKey;
  final String? lastEmailStatus;

  const JoinRequestState({
    this.submitStatus = JoinRequestOpStatus.initial,
    this.listStatus = JoinRequestOpStatus.initial,
    this.reviewStatus = JoinRequestOpStatus.initial,
    this.requests = const [],
    this.activeFilter = JoinRequestStatus.pending,
    this.hasMore = false,
    this.errorKey,
    this.lastEmailStatus,
  });

  JoinRequestState copyWith({
    JoinRequestOpStatus? submitStatus,
    JoinRequestOpStatus? listStatus,
    JoinRequestOpStatus? reviewStatus,
    List<LoungeJoinRequest>? requests,
    JoinRequestStatus? activeFilter,
    bool clearFilter = false,
    bool? hasMore,
    String? errorKey,
    bool clearError = false,
    String? lastEmailStatus,
  }) {
    return JoinRequestState(
      submitStatus: submitStatus ?? this.submitStatus,
      listStatus: listStatus ?? this.listStatus,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      requests: requests ?? this.requests,
      activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
      hasMore: hasMore ?? this.hasMore,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      lastEmailStatus: lastEmailStatus ?? this.lastEmailStatus,
    );
  }

  @override
  List<Object?> get props => [
    submitStatus,
    listStatus,
    reviewStatus,
    requests,
    activeFilter,
    hasMore,
    errorKey,
    lastEmailStatus,
  ];
}
