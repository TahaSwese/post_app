import 'package:equatable/equatable.dart';

class Post extends Equatable {
  final int postId;
  final int id;
  final String name;
  final String email;
  final String body;

  const Post({
    required this.postId,
    required this.id,
    required this.name,
    required this.email,
    required this.body,
  });

  @override
  List<Object?> get props => [postId, id, name, email, body];
}
