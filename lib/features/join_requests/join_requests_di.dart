import 'package:get_it/get_it.dart';
import 'data/datasources/join_request_remote_data_source.dart';
import 'data/datasources/join_request_remote_data_source_impl.dart';
import 'data/repositories/join_request_repository_impl.dart';
import 'domain/repositories/join_request_repository.dart';
import 'domain/usecases/get_join_requests_usecase.dart';
import 'domain/usecases/review_join_request_usecase.dart';
import 'domain/usecases/submit_join_request_usecase.dart';
import 'presentation/join_request_cubit.dart';

void initJoinRequestsDI(GetIt sl) {
  sl.registerLazySingleton<JoinRequestRemoteDataSource>(
    () => JoinRequestRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<JoinRequestRepository>(
    () => JoinRequestRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SubmitJoinRequestUseCase(sl()));
  sl.registerLazySingleton(() => GetJoinRequestsUseCase(sl()));
  sl.registerLazySingleton(() => ReviewJoinRequestUseCase(sl()));
  sl.registerFactory(
    () => JoinRequestCubit(
      submitUseCase: sl(),
      getRequestsUseCase: sl(),
      reviewUseCase: sl(),
    ),
  );
}
