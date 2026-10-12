import 'package:post_app/data/network/app_api.dart';
import 'package:post_app/data/response/responses.dart';

abstract class RemoteDataSource {
  Future<List<PostResponse>> getPost(int page);
  Future<PostResponse> getPostDetails(int postId);
}

class RemoteDataSourceImpl implements RemoteDataSource{
  final AppServiceClient _appServiceClient;

  RemoteDataSourceImpl(this._appServiceClient);

  @override
  Future<List<PostResponse>> getPost(int page) async {
    return await _appServiceClient.getPost(page: page);
  }

  @override
  Future<PostResponse> getPostDetails(int postId) async  {
    return await _appServiceClient.getPostDetails(postId);
  }
  
}