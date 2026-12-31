import 'package:dartz/dartz.dart';
import 'package:kazmo_dashboard/core/error/failures.dart';
import 'package:kazmo_dashboard/core/services/local_cache_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_source/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalCacheService localCacheService;

  AuthRepositoryImpl(this.remoteDataSource, this.localCacheService);

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(
        email: email,
        password: password,
      );
      return Right(user);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      try {
        await remoteDataSource.logout();
      } finally {
        await localCacheService.clearAll();
      }
      return const Right(null);
    } on Object catch (e) {
      if (e is StateError && e.message == 'cache.remove_failed') {
        return const Left(CacheFailure('cache.remove_failed'));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      return Right(user);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> checkSetupStatus(String loungeId) async {
    try {
      final status = await remoteDataSource.checkSetupStatus(loungeId);
      return Right(status);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateUserLocation({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final user = await remoteDataSource.updateUserLocation(
        latitude: latitude,
        longitude: longitude,
      );
      return Right(user);
    } on Object catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
