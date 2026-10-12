import 'package:dio/dio.dart';
import 'package:post_app/data/response/responses.dart';
import 'package:retrofit/retrofit.dart';
import '../../app/constants.dart';

part 'app_api.g.dart';

@RestApi(baseUrl: Constants.baseUrl)
abstract class AppServiceClient {
  factory AppServiceClient(Dio dio, {String baseUrl}) = _AppServiceClient;

  @GET(Constants.baseUrl)
  Future<List<PostResponse>> getPost({
    @Query('_page') int page = 1,
    @Query('_limit') int limit = 10
  });

  @GET("${Constants.baseUrl}/{id}")
  Future<PostResponse> getPostDetails(@Path("id") int postId);
}
