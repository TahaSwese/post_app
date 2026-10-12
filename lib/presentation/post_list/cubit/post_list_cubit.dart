import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_app/domain/model/models.dart';
import 'package:post_app/domain/usecase/get_post_usecase.dart';
import 'package:post_app/presentation/resources/strings_manager.dart';

part 'post_list_state.dart';

class PostListCubit extends Cubit<PostListState> {
  final GetPostsUseCase _getPostsUseCase;

// initiall states <<<>>>
  int _page = 1;
  bool _isLoadingMore = false;
  bool _hasReachedMax = false;
  List<Post> _allPosts = [];

  PostListCubit(this._getPostsUseCase) : super(PostListInitial()){
    getPosts();
  }

  void getPosts() async {
    _page = 1;
    _hasReachedMax = false;
    _allPosts = [];
    emit(PostListLoading());

    final result = await _getPostsUseCase.execute(_page);

    result.fold(
      (failure) => emit(PostListError(failure.message)),
       (posts) {
      if (posts.isEmpty) {
        emit(PostListEmpty(AppStrings.nopostfound));
      } else {
        _allPosts = posts;
        emit(PostListSuccess(posts: _allPosts, hasReachedMax: _hasReachedMax));
      }
    });
  }

  void loadMorePosts() async {
    if (_isLoadingMore || _hasReachedMax) return;

    _isLoadingMore = true;
    emit(PostListSuccess(posts: _allPosts, isLoadingMore: _isLoadingMore, hasReachedMax: _hasReachedMax));

    _page++;

    final result = await _getPostsUseCase.execute(_page);

    result.fold(
      (failure) {
        _isLoadingMore = false;
        emit(PostListSuccess(posts: _allPosts, isLoadingMore: _isLoadingMore));
      },
       (newPosts){
        _isLoadingMore = false;
        if(newPosts.isEmpty) {
          _hasReachedMax = true;
        } else {
            _allPosts.addAll(newPosts);
          }
          emit(PostListSuccess(posts: _allPosts, isLoadingMore: _isLoadingMore, hasReachedMax: _hasReachedMax));
       }
    ); 
  }
}
