import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/failure.dart';
import '../entities/post.dart';

abstract class PostRepository {
  Future<Either<Failure, List<Post>>> getPosts(int page);
  Future<Either<Failure, Post>> getPostDetails(int postId);
}
