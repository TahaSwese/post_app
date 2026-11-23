part of 'post_list_cubit.dart';

enum PostListStatus { initial, loading, success, failure, empty }

class PostListState extends Equatable {
  final PostListStatus status;
  final List<Post> posts;
  final bool isLoadingMore;
  final bool hasReachedMax;
  final String errorMessage;

  const PostListState({
    this.status = PostListStatus.initial,
    this.posts = const [],
    this.isLoadingMore = false,
    this.hasReachedMax = false,
    this.errorMessage = '',
  });

  PostListState copyWith({
    PostListStatus? status,
    List<Post>? posts,
    bool? isLoadingMore,
    bool? hasReachedMax,
    String? errorMessage,
  }) {
    return PostListState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        posts,
        isLoadingMore,
        hasReachedMax,
        errorMessage,
      ];
}
