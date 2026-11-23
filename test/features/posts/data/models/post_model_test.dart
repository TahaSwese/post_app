import 'package:flutter_test/flutter_test.dart';
import 'package:post_app/features/posts/data/models/post_model.dart';
import 'package:post_app/features/posts/domain/entities/post.dart';

void main() {
  const tPostModel = PostModel(
    postId: 1,
    id: 101,
    name: 'Sample Name',
    email: 'sample@mail.com',
    body: 'Sample description body',
  );

  test('should be a subclass of Post entity', () {
    expect(tPostModel, isA<Post>());
  });

  test('should deserialize from json Map correctly', () {
    final Map<String, dynamic> jsonMap = {
      'postId': 1,
      'id': 101,
      'name': 'Sample Name',
      'email': 'sample@mail.com',
      'body': 'Sample description body',
    };

    final result = PostModel.fromMap(jsonMap);

    expect(result, equals(tPostModel));
  });

  test('should serialize to Map correctly', () {
    final result = tPostModel.toMap();

    expect(result['postId'], 1);
    expect(result['id'], 101);
    expect(result['name'], 'Sample Name');
    expect(result['email'], 'sample@mail.com');
    expect(result['body'], 'Sample description body');
  });
}
