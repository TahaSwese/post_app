import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:post_app/app/app_prefs.dart';
import 'package:post_app/data/data_source/local_datasource.dart';
import 'package:post_app/data/data_source/remote_datasource.dart';
import 'package:post_app/data/network/app_api.dart';
import 'package:post_app/data/network/dio_factory.dart';
import 'package:post_app/data/network/network_info.dart';
import 'package:post_app/data/repository/repository_impl.dart';
import 'package:post_app/domain/repository/repository.dart';
import 'package:post_app/domain/usecase/get_post_details_usecase.dart';
import 'package:post_app/domain/usecase/get_post_usecase.dart';
import 'package:post_app/presentation/post_details/cubit/post_details_cubit.dart';
import 'package:post_app/presentation/post_list/cubit/post_list_cubit.dart';

final getIt = GetIt.instance;

Future<void> initAppModule() async {

  final box = await Hive.openBox(PREFS_BOX);
  getIt.registerLazySingleton<AppPrefs>(
    () => AppPrefs(box));

  // Network Info
  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(InternetConnectionChecker.createInstance()),
  );

  // Dio & AppServiceClient
  getIt.registerLazySingleton<DioFactory>(() => DioFactory());

  Dio dio = getIt<DioFactory>().getDio();

  getIt.registerLazySingleton<AppServiceClient>(() => AppServiceClient(dio));

  //  Data Sources
  getIt.registerLazySingleton<RemoteDataSource>(
    () => RemoteDataSourceImpl(getIt<AppServiceClient>()),
  );
  getIt.registerLazySingleton<LocalDataSource>(
    () => LocalDataSourceImpl(getIt<AppPrefs>()),
  );
  //  Repository
  getIt.registerLazySingleton<Repository>(
    () => RepositoryImpl(
      getIt<RemoteDataSource>(),
      getIt<LocalDataSource>(),
      getIt<NetworkInfo>(),
    ),
  );
  
}

void initPostsListModule() {
  if (!GetIt.I.isRegistered<GetPostsUseCase>()) {
    getIt.registerFactory<GetPostsUseCase>(
        () => GetPostsUseCase(getIt<Repository>()));
    getIt.registerFactory<PostListCubit>(
        () => PostListCubit(getIt<GetPostsUseCase>()));
  }
}

void initPostDetailsModule() {
  if (!GetIt.I.isRegistered<GetPostDetailsUseCase>()) {
    getIt.registerFactory<GetPostDetailsUseCase>(
        () => GetPostDetailsUseCase(getIt<Repository>()));
    getIt.registerFactory<PostDetailsCubit>(
        () => PostDetailsCubit(getIt<GetPostDetailsUseCase>()));
  }
}