part of 'post_details_cubit.dart';

@immutable
sealed class PostDetailsState {}

final class PostDetailsInitial extends PostDetailsState {}

final class PostDetailsLoading extends PostDetailsState {}

final class PostDetailsSuccess extends PostDetailsState {
  final Post post;
  PostDetailsSuccess(this.post);
}
final class PostDetailsError extends PostDetailsState {
  final String message;
  PostDetailsError(this.message);
}
