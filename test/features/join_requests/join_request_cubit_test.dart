import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/entities/join_request_review_result.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/entities/join_request_status.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/entities/lounge_join_request.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/repositories/join_request_repository.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/usecases/get_join_requests_usecase.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/usecases/review_join_request_usecase.dart';
import 'package:kazmo_dashboard/features/join_requests/domain/usecases/submit_join_request_usecase.dart';
import 'package:kazmo_dashboard/features/join_requests/presentation/join_request_cubit.dart';
import 'package:kazmo_dashboard/features/join_requests/presentation/join_request_op_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeJoinRequestRepository implements JoinRequestRepository {
  Object? submitError;
  List<LoungeJoinRequest> items = [];
  JoinRequestReviewResult approveResult = const JoinRequestReviewResult(
    success: true,
    emailStatus: 'sent',
  );
  JoinRequestReviewResult rejectResult = const JoinRequestReviewResult(
    success: true,
    emailStatus: 'not_configured',
  );
  int lastLimit = 0;
  int lastOffset = 0;

  @override
  Future<void> submitRequest({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  }) async {
    if (submitError != null) throw submitError!;
  }

  @override
  Future<List<LoungeJoinRequest>> getRequests({
    JoinRequestStatus? status,
    int limit = 50,
    int offset = 0,
  }) async {
    lastLimit = limit;
    lastOffset = offset;
    return items;
  }

  @override
  Future<JoinRequestReviewResult> approveRequest({
    required String requestId,
    required String defaultPassword,
    required String dashboardUrl,
  }) async {
    return approveResult;
  }

  @override
  Future<JoinRequestReviewResult> rejectRequest({
    required String requestId,
    required String rejectionReason,
  }) async {
    return rejectResult;
  }
}

void main() {
  late _FakeJoinRequestRepository repo;
  late JoinRequestCubit cubit;

  setUp(() {
    repo = _FakeJoinRequestRepository();
    cubit = JoinRequestCubit(
      submitUseCase: SubmitJoinRequestUseCase(repo),
      getRequestsUseCase: GetJoinRequestsUseCase(repo),
      reviewUseCase: ReviewJoinRequestUseCase(repo),
    );
  });

  tearDown(() => cubit.close());

  test('submit emits success on valid submission', () async {
    await cubit.submit(
      ownerName: 'Ahmed Ali',
      email: 'ahmed@example.com',
      phone: '01012345678',
      loungeName: 'Arena Lounge',
      city: 'Cairo',
    );
    expect(cubit.state.submitStatus, JoinRequestOpStatus.success);
    expect(cubit.state.errorKey, isNull);
  });

  test('submit maps duplicate Postgrest 23505 to duplicate error key', () async {
    repo.submitError = const PostgrestException(message: 'dup', code: '23505');
    await cubit.submit(
      ownerName: 'Ahmed Ali',
      email: 'ahmed@example.com',
      phone: '01012345678',
      loungeName: 'Arena Lounge',
      city: 'Cairo',
    );
    expect(cubit.state.submitStatus, JoinRequestOpStatus.failure);
    expect(cubit.state.errorKey, 'join_request_duplicate_error');
  });

  test('loadRequests uses bounded pagination and stores items', () async {
    repo.items = [
      LoungeJoinRequest(
        id: 'req-1',
        ownerName: 'Owner',
        email: 'owner@example.com',
        phone: '01000000000',
        loungeName: 'Kazmo Club',
        city: 'Giza',
        status: JoinRequestStatus.pending,
        emailStatus: 'pending',
        createdAt: DateTime(2026, 12, 23),
      ),
    ];
    await cubit.loadRequests(status: JoinRequestStatus.pending);
    expect(cubit.state.listStatus, JoinRequestOpStatus.success);
    expect(cubit.state.requests.length, 1);
    expect(repo.lastLimit, JoinRequestCubit.pageSize);
    expect(repo.lastOffset, 0);
  });

  test('approve propagates emailStatus and refreshes list', () async {
    await cubit.approve(
      requestId: 'req-1',
      defaultPassword: 'TempPassword123!',
      dashboardUrl: 'https://kazmo.app/login',
    );
    expect(cubit.state.reviewStatus, JoinRequestOpStatus.success);
    expect(cubit.state.lastEmailStatus, 'sent');
    expect(cubit.state.listStatus, JoinRequestOpStatus.success);
  });

  test('reject propagates not_configured emailStatus cleanly', () async {
    await cubit.reject(
      requestId: 'req-1',
      rejectionReason: 'Incomplete venue details',
    );
    expect(cubit.state.reviewStatus, JoinRequestOpStatus.success);
    expect(cubit.state.lastEmailStatus, 'not_configured');
  });
}
