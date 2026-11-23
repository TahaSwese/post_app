import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/exceptions/failure.dart';
import '../../../../core/resources/connection_checker.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_local_datasource.dart';
import '../datasources/post_remote_datasource.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource _remoteDataSource;
  final PostLocalDataSource _localDataSource;
  final ConnectionChecker _connectionChecker;

  PostRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._connectionChecker,
  );

  Future<Either<Failure, List<Post>>> _fallbackToCache(
    int page,
    Failure originalFailure,
  ) async {
    try {
      final cached = await _localDataSource.getCachedPosts(page);
      return Right(cached);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return Left(originalFailure);
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getPosts(int page) async {
    if (await _connectionChecker.isConnected) {
      try {
        final remotePosts = await _remoteDataSource.getPosts(page);
        await _localDataSource.savePostsToCache(remotePosts, page);
        return Right(remotePosts);
      } on AppException catch (e) {
        return _fallbackToCache(page, ServerFailure(e.message, e.statusCode));
      } catch (e) {
        return _fallbackToCache(page, UnknownFailure(e.toString()));
      }
    } else {
      return _fallbackToCache(
        page,
        const NetworkFailure('No internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, Post>> getPostDetails(int postId) async {
    if (await _connectionChecker.isConnected) {
      try {
        final post = await _remoteDataSource.getPostDetails(postId);
        return Right(post);
      } on AppException catch (e) {
        return Left(ServerFailure(e.message, e.statusCode));
      } catch (e) {
        return Left(UnknownFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
