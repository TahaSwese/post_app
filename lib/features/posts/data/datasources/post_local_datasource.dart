import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/post_model.dart';

abstract class PostLocalDataSource {
  Future<List<PostModel>> getCachedPosts(int page, {int limit = 10});
  Future<void> savePostsToCache(List<PostModel> posts, int page);
}

class PostLocalDataSourceImpl implements PostLocalDataSource {
  static const String _postsCacheKey = 'cached_posts_key';
  final FlutterSecureStorage _storage;

  PostLocalDataSourceImpl(this._storage);

  Future<List<PostModel>> _getAllCachedPosts() async {
    final raw = await _storage.read(key: _postsCacheKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => PostModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<PostModel>> getCachedPosts(int page, {int limit = 10}) async {
    final allPosts = await _getAllCachedPosts();
    if (allPosts.isEmpty) {
      throw const CacheException('No cached posts found');
    }

    final startIndex = (page - 1) * limit;
    if (startIndex >= allPosts.length) {
      return [];
    }

    final endIndex = (startIndex + limit > allPosts.length)
        ? allPosts.length
        : startIndex + limit;
    return allPosts.sublist(startIndex, endIndex);
  }

  @override
  Future<void> savePostsToCache(List<PostModel> posts, int page) async {
    try {
      if (page == 1) {
        final jsonString = jsonEncode(posts.map((p) => p.toMap()).toList());
        await _storage.write(key: _postsCacheKey, value: jsonString);
      } else {
        final allPosts = await _getAllCachedPosts();
        final existingIds = allPosts.map((p) => p.id).toSet();
        final uniqueNewPosts =
            posts.where((p) => !existingIds.contains(p.id)).toList();
        allPosts.addAll(uniqueNewPosts);
        final jsonString = jsonEncode(allPosts.map((p) => p.toMap()).toList());
        await _storage.write(key: _postsCacheKey, value: jsonString);
      }
    } catch (e) {
      throw CacheException(e.toString());
    }
  }
}
