import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/exceptions/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class GetPostDetailsParams extends Equatable {
  final int postId;

  const GetPostDetailsParams({required this.postId});

  @override
  List<Object?> get props => [postId];
}

class GetPostDetailsUseCase extends UseCase<Post, GetPostDetailsParams> {
  final PostRepository _repository;

  GetPostDetailsUseCase(this._repository);

  @override
  Future<Either<Failure, Post>> call(GetPostDetailsParams params) {
    return _repository.getPostDetails(params.postId);
  }
}
