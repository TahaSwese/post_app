import 'package:dartz/dartz.dart';
import 'package:post_app/data/network/failure.dart';
import 'package:post_app/domain/model/models.dart';

abstract class Repository {
Future<Either<Failure, List<Post>>> getPost(int page);

Future<Either<Failure, Post>> getPostDetails(int postId);
}