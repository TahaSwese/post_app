import 'package:post_app/app/constants.dart';
import 'package:post_app/app/extensions.dart';
import 'package:post_app/data/response/responses.dart';
import 'package:post_app/domain/model/models.dart';

extension  PostResponseMapper on PostResponse?{
  Post toEntity() {
    return Post(
      postId: this?.postId.orZero() ?? Constants.zero,
      id: this?.id.orZero() ?? Constants.zero,
      name: this?.name.orEmpty() ?? Constants.empty,
      email: this?.email.orEmpty() ?? Constants.empty,
      body: this?.body.orEmpty() ?? Constants.empty,
    );
  }
}