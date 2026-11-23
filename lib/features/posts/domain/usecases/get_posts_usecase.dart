import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/exceptions/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class GetPostsParams extends Equatable {
  final int page;

  const GetPostsParams({this.page = 1});

  @override
  List<Object?> get props => [page];
}

class GetPostsUseCase extends UseCase<List<Post>, GetPostsParams> {
  final PostRepository _repository;

  GetPostsUseCase(this._repository);

  @override
  Future<Either<Failure, List<Post>>> call(GetPostsParams params) {
    return _repository.getPosts(params.page);
  }
}
