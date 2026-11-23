import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_post_details_usecase.dart';

part 'post_details_state.dart';

class PostDetailsCubit extends Cubit<PostDetailsState> {
  final GetPostDetailsUseCase _getPostDetailsUseCase;

  PostDetailsCubit(this._getPostDetailsUseCase)
      : super(const PostDetailsState());

  Future<void> getPostDetails(int postId) async {
    emit(state.copyWith(status: PostDetailsStatus.loading));

    final result =
        await _getPostDetailsUseCase(GetPostDetailsParams(postId: postId));
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        status: PostDetailsStatus.failure,
        errorMessage: failure.message,
      )),
      (post) => emit(state.copyWith(
        status: PostDetailsStatus.success,
        post: post,
      )),
    );
  }
}
