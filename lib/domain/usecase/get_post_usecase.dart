import 'package:dartz/dartz.dart';
import '../../data/network/failure.dart';
import '../model/models.dart';
import '../repository/repository.dart';
import 'baseusecase.dart';

class GetPostsUseCase implements BaseUseCase<int, List<Post>> {
  final Repository _repository;

  GetPostsUseCase(this._repository);

  @override
  Future<Either<Failure, List<Post>>> execute(int page) async {
    return await _repository.getPost(page);
  }
}
