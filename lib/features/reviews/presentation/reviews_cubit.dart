import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entities/lounge_review_entity.dart';
import '../domain/usecases/watch_lounge_reviews_usecase.dart';
import 'reviews_state.dart';

class ReviewsCubit extends Cubit<ReviewsState> {
  final WatchLoungeReviewsUseCase watchLoungeReviewsUseCase;
  StreamSubscription<List<LoungeReviewEntity>>? _subscription;
  String? _watchedLoungeId;
  int _generation = 0;

  void clearReviews() {
    if (isClosed) return;
    _generation++;
    _watchedLoungeId = null;
    _subscription?.cancel();
    _subscription = null;
    emit(const ReviewsState());
  }

  ReviewsCubit({required this.watchLoungeReviewsUseCase})
    : super(const ReviewsState());

  void startWatchingReviews({
    required String loungeId,
    bool forceRefresh = false,
  }) {
    final cleanLoungeId = loungeId.trim();
    if (isClosed) return;
    if (cleanLoungeId.isEmpty) {
      clearReviews();
      return;
    }

    if (!forceRefresh &&
        _subscription != null &&
        _watchedLoungeId == cleanLoungeId) {
      return;
    }

    final generation = ++_generation;
    final changed = _watchedLoungeId != cleanLoungeId;
    _watchedLoungeId = cleanLoungeId;
    _subscription?.cancel();
    emit(
      changed
          ? const ReviewsState(status: ReviewsStatus.loading)
          : state.copyWith(status: ReviewsStatus.loading),
    );

    _subscription = watchLoungeReviewsUseCase(loungeId: cleanLoungeId).listen(
      (reviews) {
        if (isClosed || generation != _generation) return;

        double totalRating = 0.0;
        for (final r in reviews) {
          totalRating += r.rating;
        }

        final double avgRating = reviews.isNotEmpty
            ? (totalRating / reviews.length)
            : 0.0;

        emit(
          ReviewsState(
            status: ReviewsStatus.success,
            reviews: reviews,
            averageRating: double.parse(avgRating.toStringAsFixed(1)),
          ),
        );
      },
      cancelOnError: true,
      onDone: () {
        if (generation == _generation) _subscription = null;
      },
      onError: (Object _) {
        if (isClosed || generation != _generation) return;
        _subscription = null;
        emit(state.copyWith(status: ReviewsStatus.failure));
      },
    );
  }

  Future<void> fetchReviewsPage({
    required String loungeId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final cleanLoungeId = loungeId.trim();
    if (isClosed) return;
    if (cleanLoungeId.isEmpty) {
      clearReviews();
      return;
    }

    final generation = ++_generation;
    _subscription?.cancel();
    _subscription = null;
    final changed = _watchedLoungeId != cleanLoungeId;
    _watchedLoungeId = cleanLoungeId;
    emit(
      changed
          ? const ReviewsState(status: ReviewsStatus.loading)
          : state.copyWith(status: ReviewsStatus.loading),
    );

    final result = await watchLoungeReviewsUseCase.repository
        .getLoungeReviewsPage(
          loungeId: cleanLoungeId,
          page: page,
          pageSize: pageSize,
        );

    if (isClosed || generation != _generation) return;

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ReviewsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (paginated) {
        double totalRating = 0.0;
        for (final r in paginated.items) {
          totalRating += r.rating;
        }

        final double avgRating = paginated.items.isNotEmpty
            ? (totalRating / paginated.items.length)
            : 0.0;

        emit(
          state.copyWith(
            status: ReviewsStatus.success,
            reviews: paginated.items,
            averageRating: double.parse(avgRating.toStringAsFixed(1)),
            page: paginated.page,
            pageSize: paginated.pageSize,
            totalCount: paginated.totalCount,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
