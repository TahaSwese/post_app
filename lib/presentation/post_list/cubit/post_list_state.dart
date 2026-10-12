part of 'post_list_cubit.dart';

@immutable
sealed class PostListState {}

final class PostListInitial extends PostListState {}

final class PostListLoading extends PostListState {}

final class PostListSuccess extends PostListState {
  final List<Post> posts;
  final bool isLoadingMore;
  final bool hasReachedMax;
  
  PostListSuccess({required this.posts,  this.isLoadingMore=false,  this.hasReachedMax=false});
}

final class PostListEmpty extends PostListState {
  final String message;
  PostListEmpty(this.message);
}

final class PostListError extends PostListState {
  final String message;
  PostListError(this.message);
}
