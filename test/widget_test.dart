import 'package:flutter_test/flutter_test.dart';
import 'package:post_app/features/posts/domain/entities/post.dart';

void main() {
  test('Post entity equality test', () {
    const post1 = Post(
      postId: 1,
      id: 1,
      name: 'Test',
      email: 'test@example.com',
      body: 'Body text',
    );
    const post2 = Post(
      postId: 1,
      id: 1,
      name: 'Test',
      email: 'test@example.com',
      body: 'Body text',
    );

    expect(post1, equals(post2));
  });
}
