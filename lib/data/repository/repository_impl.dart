import 'package:dartz/dartz.dart';
import 'package:post_app/app/constants.dart';
import 'package:post_app/data/data_source/local_datasource.dart';
import 'package:post_app/data/data_source/remote_datasource.dart';
import 'package:post_app/data/mapper/mapper.dart';
import 'package:post_app/data/network/error_handler.dart';
import 'package:post_app/data/network/failure.dart';
import 'package:post_app/data/network/network_info.dart';
import 'package:post_app/domain/model/models.dart';
import 'package:post_app/domain/repository/repository.dart';

class RepositoryImpl implements Repository {
final RemoteDataSource _remoteDataSource;
final LocalDataSource _localDataSource;
final NetworkInfo _networkInfo;

RepositoryImpl(this._remoteDataSource, this._localDataSource, this._networkInfo);

  Future<Either<Failure, List<Post>>> _getCachedPostsOrError(int page, dynamic originalError) async {
    try {
      final cachedPosts = await _localDataSource.getPosts(page);
      return Right(cachedPosts.map((post) => post.toEntity()).toList());
    } catch (_) {
      // If there is no cache either, return the original network or cache failure
      return Left(ErrorHandler.handle(originalError).failure);
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getPost(int page) async {
   if (await _networkInfo.isConnected) {
      try {
        final response = await _remoteDataSource.getPost(page);
        // Save and append to cache
        await _localDataSource.savePostsToCache(response, page);
        return Right(response.map((post) => post.toEntity()).toList());
      } catch (error) {
        return await _getCachedPostsOrError(page, error);
      }
    } else {
      return await _getCachedPostsOrError(
          page, Failure(-1, Constants.noInternetConnection));
    }
  }

  @override
  Future<Either<Failure, Post>> getPostDetails(int postId) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _remoteDataSource.getPostDetails(postId);
        return Right(response.toEntity());
      } catch (error) {
        return Left(ErrorHandler.handle(error).failure);
      }
    } else {
      return Left(Failure(-1, Constants.noInternetConnection));
      }
    }
  }