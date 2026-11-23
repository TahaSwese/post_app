import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'core/config/network/dio_service.dart';
import 'core/config/network/interceptors/auth_interceptor.dart';
import 'core/config/network/interceptors/locale_interceptor.dart';
import 'core/config/network/interceptors/logger_interceptor.dart';
import 'core/config/routes/app_router.dart';
import 'core/resources/connection_checker.dart';
import 'core/utils/secure_store.dart';
import 'features/posts/data/datasources/post_local_datasource.dart';
import 'features/posts/data/datasources/post_remote_datasource.dart';
import 'features/posts/data/repositories/post_repository_impl.dart';
import 'features/posts/domain/repositories/post_repository.dart';
import 'features/posts/domain/usecases/get_post_details_usecase.dart';
import 'features/posts/domain/usecases/get_posts_usecase.dart';
import 'features/posts/presentation/cubit/post_details_cubit.dart';
import 'features/posts/presentation/cubit/post_list_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton<AppRouter>(() => AppRouter());

  sl.registerLazySingleton<InternetConnectionChecker>(
    () => InternetConnectionChecker.createInstance(),
  );
  sl.registerLazySingleton<ConnectionChecker>(
    () => ConnectionCheckerImpl(sl<InternetConnectionChecker>()),
  );
  sl.registerLazySingleton<DioService>(
  () => DioService(
    interceptors: [
      LocaleInterceptor(),
      AuthInterceptor(),
      buildLoggerInterceptor(),
    ],
  ),
);

  // Features
  sl.registerLazySingleton<PostRemoteDataSource>(
    () => PostRemoteDataSourceImpl(sl<DioService>()),
  );
  sl.registerLazySingleton<PostLocalDataSource>(
    () => PostLocalDataSourceImpl(appSecureStorage),
  );
  sl.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(
      sl<PostRemoteDataSource>(),
      sl<PostLocalDataSource>(),
      sl<ConnectionChecker>(),
    ),
  );
  sl.registerLazySingleton<GetPostsUseCase>(
    () => GetPostsUseCase(sl<PostRepository>()),
  );
  sl.registerLazySingleton<GetPostDetailsUseCase>(
    () => GetPostDetailsUseCase(sl<PostRepository>()),
  );
  sl.registerFactory<PostListCubit>(() => PostListCubit(sl<GetPostsUseCase>()));
  sl.registerFactory<PostDetailsCubit>(
    () => PostDetailsCubit(sl<GetPostDetailsUseCase>()),
  );
}
