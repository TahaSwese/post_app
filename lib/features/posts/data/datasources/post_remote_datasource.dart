import 'package:dio/dio.dart';
import 'package:post_app/core/exceptions/api_error.dart';
import 'package:post_app/core/resources/type_def.dart';

import '../../../../core/config/network/dio_service.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/post_model.dart';

abstract class PostRemoteDataSource {
  Future<List<PostModel>> getPosts(int page);
  Future<PostModel> getPostDetails(int postId);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final DioService dio;

  PostRemoteDataSourceImpl(this.dio);

  static const String commentsPath = '/comments';

  @override
  Future<List<PostModel>> getPosts(int page) async {
    try {
      final res = await dio.get<List<dynamic>>(
        commentsPath,
        queryParams: {'_page': page, "_limit": 10}
      );
      return [
        for(final item in res.data ?? const[])
        PostModel.fromMap(item as RepositoryMap),
      ];
    } on DioException catch (e) {
      throw apiError(e);
    }
  }
    
  @override
  Future<PostModel> getPostDetails(int postId) async {
    try {
      final res = await dio.get<RepositoryMap>('$commentsPath/$postId');
      return PostModel.fromMap(res.data ?? const{});
     
    } catch (e) {
      throw apiError(e);
    }
  }
}
