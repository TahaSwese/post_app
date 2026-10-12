import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_app/domain/model/models.dart';
import 'package:post_app/domain/usecase/get_post_details_usecase.dart';

part 'post_details_state.dart';

class PostDetailsCubit extends Cubit<PostDetailsState> {
  final GetPostDetailsUseCase _getPostDetailsUseCase;

  PostDetailsCubit(this._getPostDetailsUseCase) : super(PostDetailsInitial());

  void getPostDetails(int postId) async {
    emit(PostDetailsLoading());

    final result = await _getPostDetailsUseCase.execute(postId);

    result.fold(
      (failure) => emit(PostDetailsError(failure.message)),
       (post) => emit(PostDetailsSuccess(post))
    );
  }
}