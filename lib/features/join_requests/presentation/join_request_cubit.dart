import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/entities/join_request_status.dart';
import '../domain/usecases/get_join_requests_usecase.dart';
import '../domain/usecases/review_join_request_usecase.dart';
import '../domain/usecases/submit_join_request_usecase.dart';
import 'join_request_op_status.dart';
import 'join_request_state.dart';

class JoinRequestCubit extends Cubit<JoinRequestState> {
  static const int pageSize = 50;

  final SubmitJoinRequestUseCase _submitUseCase;
  final GetJoinRequestsUseCase _getRequestsUseCase;
  final ReviewJoinRequestUseCase _reviewUseCase;

  JoinRequestCubit({
    required SubmitJoinRequestUseCase submitUseCase,
    required GetJoinRequestsUseCase getRequestsUseCase,
    required ReviewJoinRequestUseCase reviewUseCase,
  }) : _submitUseCase = submitUseCase,
       _getRequestsUseCase = getRequestsUseCase,
       _reviewUseCase = reviewUseCase,
       super(const JoinRequestState());

  Future<void> submit({
    required String ownerName,
    required String email,
    required String phone,
    required String loungeName,
    required String city,
    String? address,
    String? notes,
  }) async {
    emit(
      state.copyWith(
        submitStatus: JoinRequestOpStatus.loading,
        clearError: true,
      ),
    );
    try {
      await _submitUseCase(
        ownerName: ownerName,
        email: email,
        phone: phone,
        loungeName: loungeName,
        city: city,
        address: address,
        notes: notes,
      );
      emit(state.copyWith(submitStatus: JoinRequestOpStatus.success));
    } on PostgrestException catch (e) {
      final isDuplicate = e.code == '23505';
      emit(
        state.copyWith(
          submitStatus: JoinRequestOpStatus.failure,
          errorKey: isDuplicate
              ? 'join_request_duplicate_error'
              : 'join_request_submit_error',
        ),
      );
    } on Object catch (_) {
      emit(
        state.copyWith(
          submitStatus: JoinRequestOpStatus.failure,
          errorKey: 'join_request_submit_error',
        ),
      );
    }
  }

  Future<void> loadRequests({
    JoinRequestStatus? status,
    bool forceRefresh = false,
  }) async {
    emit(
      state.copyWith(
        listStatus: JoinRequestOpStatus.loading,
        activeFilter: status,
        clearFilter: status == null,
        clearError: true,
      ),
    );
    try {
      final items = await _getRequestsUseCase(
        status: status,
        limit: pageSize,
        offset: 0,
      );
      emit(
        state.copyWith(
          listStatus: JoinRequestOpStatus.success,
          requests: items,
          hasMore: items.length >= pageSize,
        ),
      );
    } on Object catch (_) {
      emit(
        state.copyWith(
          listStatus: JoinRequestOpStatus.failure,
          errorKey: 'join_request_load_error',
        ),
      );
    }
  }

  Future<void> approve({
    required String requestId,
    required String defaultPassword,
    required String dashboardUrl,
  }) async {
    emit(
      state.copyWith(
        reviewStatus: JoinRequestOpStatus.loading,
        clearError: true,
      ),
    );
    try {
      final result = await _reviewUseCase.approve(
        requestId: requestId,
        defaultPassword: defaultPassword,
        dashboardUrl: dashboardUrl,
      );
      if (!result.success) {
        emit(
          state.copyWith(
            reviewStatus: JoinRequestOpStatus.failure,
            errorKey: 'join_request_review_error',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          reviewStatus: JoinRequestOpStatus.success,
          lastEmailStatus: result.emailStatus,
        ),
      );
      await loadRequests(status: state.activeFilter, forceRefresh: true);
    } on Object catch (_) {
      emit(
        state.copyWith(
          reviewStatus: JoinRequestOpStatus.failure,
          errorKey: 'join_request_review_error',
        ),
      );
    }
  }

  Future<void> reject({
    required String requestId,
    required String rejectionReason,
  }) async {
    emit(
      state.copyWith(
        reviewStatus: JoinRequestOpStatus.loading,
        clearError: true,
      ),
    );
    try {
      final result = await _reviewUseCase.reject(
        requestId: requestId,
        rejectionReason: rejectionReason,
      );
      if (!result.success) {
        emit(
          state.copyWith(
            reviewStatus: JoinRequestOpStatus.failure,
            errorKey: 'join_request_review_error',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          reviewStatus: JoinRequestOpStatus.success,
          lastEmailStatus: result.emailStatus,
        ),
      );
      await loadRequests(status: state.activeFilter, forceRefresh: true);
    } on Object catch (_) {
      emit(
        state.copyWith(
          reviewStatus: JoinRequestOpStatus.failure,
          errorKey: 'join_request_review_error',
        ),
      );
    }
  }
}
