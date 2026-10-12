import 'package:dartz/dartz.dart';
import '../../data/network/failure.dart';
import '../model/models.dart';
import '../repository/repository.dart';
import 'baseusecase.dart';

class GetPostDetailsUseCase implements BaseUseCase<int, Post> {
  final Repository _repository;

  GetPostDetailsUseCase(this._repository);

  @override
  Future<Either<Failure, Post>> execute(int postId) async {
    return await _repository.getPostDetails(postId);
  }
}