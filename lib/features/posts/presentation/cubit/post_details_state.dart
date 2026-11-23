part of 'post_details_cubit.dart';

enum PostDetailsStatus { initial, loading, success, failure }

class PostDetailsState extends Equatable {
  final PostDetailsStatus status;
  final Post? post;
  final String errorMessage;

  const PostDetailsState({
    this.status = PostDetailsStatus.initial,
    this.post,
    this.errorMessage = '',
  });

  PostDetailsState copyWith({
    PostDetailsStatus? status,
    Post? post,
    String? errorMessage,
  }) {
    return PostDetailsState(
      status: status ?? this.status,
      post: post ?? this.post,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, post, errorMessage];
}
