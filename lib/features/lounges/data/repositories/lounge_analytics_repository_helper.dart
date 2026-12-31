import 'package:dartz/dartz.dart';
import 'package:kazmo_dashboard/core/error/failures.dart';
import 'package:kazmo_dashboard/features/lounges/data/datasources/lounge_remote_data_source.dart';

class LoungeAnalyticsRepositoryHelper {
  final LoungeRemoteDataSource remoteDataSource;

  LoungeAnalyticsRepositoryHelper(this.remoteDataSource);

  Future<Either<Failure, Map<String, dynamic>>> getDashboardStats(
    String? loungeId,
  ) async {
    try {
      final stats = await remoteDataSource.getDashboardStats(loungeId);
      return Right(stats);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> getDashboardOverview() async {
    try {
      final overview = await remoteDataSource.getDashboardOverview();
      return Right(overview);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<Map<String, dynamic>>>> getRevenueOverTime(
    String period,
  ) async {
    try {
      final chart = await remoteDataSource.getRevenueOverTime(period);
      return Right(chart);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<Map<String, dynamic>>>> getTopLoungesByRevenue(
    int limitCount,
  ) async {
    try {
      final top = await remoteDataSource.getTopLoungesByRevenue(limitCount);
      return Right(top);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
