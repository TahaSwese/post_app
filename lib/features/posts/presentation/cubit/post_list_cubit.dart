import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_posts_usecase.dart';

part 'post_list_state.dart';

class PostListCubit extends Cubit<PostListState> {
  final GetPostsUseCase _getPostsUseCase;
  int _page = 1;

  PostListCubit(this._getPostsUseCase) : super(const PostListState());

  Future<void> getPosts() async {
    _page = 1;
    emit(state.copyWith(
      status: PostListStatus.loading,
      hasReachedMax: false,
      posts: const [],
    ));

    final result = await _getPostsUseCase(GetPostsParams(page: _page));
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        status: PostListStatus.failure,
        errorMessage: failure.message,
      )),
      (posts) {
        if (posts.isEmpty) {
          emit(state.copyWith(
            status: PostListStatus.empty,
            posts: const [],
          ));
        } else {
          emit(state.copyWith(
            status: PostListStatus.success,
            posts: posts,
            hasReachedMax: false,
          ));
        }
      },
    );
  }

  Future<void> loadMorePosts() async {
    if (state.isLoadingMore || state.hasReachedMax) return;

    emit(state.copyWith(isLoadingMore: true));
    _page++;

    final result = await _getPostsUseCase(GetPostsParams(page: _page));
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: failure.message,
      )),
      (newPosts) {
        if (newPosts.isEmpty) {
          emit(state.copyWith(
            isLoadingMore: false,
            hasReachedMax: true,
          ));
        } else {
          final updated = List<Post>.from(state.posts)..addAll(newPosts);
          emit(state.copyWith(
            isLoadingMore: false,
            posts: updated,
            hasReachedMax: false,
          ));
        }
      },
    );
  }
}
