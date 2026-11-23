import 'package:json_annotation/json_annotation.dart';
import '../../../../core/resources/json_readers.dart';
import '../../domain/entities/post.dart';

part 'post_model.g.dart';

Object? _readPostId(Map json, String key) =>
    readInt(json.cast<String, dynamic>(), 'postId');

Object? _readId(Map json, String key) =>
    readInt(json.cast<String, dynamic>(), 'id');

Object? _readName(Map json, String key) =>
    readText(json.cast<String, dynamic>(), 'name');

Object? _readEmail(Map json, String key) =>
    readText(json.cast<String, dynamic>(), 'email');

Object? _readBody(Map json, String key) =>
    readText(json.cast<String, dynamic>(), 'body');

@JsonSerializable(createToJson: true)
class PostModel extends Post {
  const PostModel({
    @JsonKey(readValue: _readPostId) required super.postId,
    @JsonKey(readValue: _readId) required super.id,
    @JsonKey(readValue: _readName) required super.name,
    @JsonKey(readValue: _readEmail) required super.email,
    @JsonKey(readValue: _readBody) required super.body,
  });

  factory PostModel.fromMap(RepositoryMap json) => _$PostModelFromJson(json);

  Map<String, dynamic> toMap() => _$PostModelToJson(this);
}
