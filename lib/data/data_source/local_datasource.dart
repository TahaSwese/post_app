
import 'dart:convert';
import 'package:post_app/app/app_prefs.dart';
import 'package:post_app/app/constants.dart';
import 'package:post_app/data/network/failure.dart';
import 'package:post_app/data/response/responses.dart';

abstract class LocalDataSource {
  Future<List<PostResponse>> getPosts(int page, {int limit = 10});
  Future<void> savePostsToCache(List<PostResponse> posts, int page);
}

class LocalDataSourceImpl implements LocalDataSource {
  final AppPrefs _appPreferences;

  LocalDataSourceImpl(this._appPreferences);

  List<PostResponse> _getAllCachedPosts() {
    if (_appPreferences.isPostsCacheAvailable()) {
      final jsonString = _appPreferences.getCachedPosts();
      final List<dynamic> decodedList = jsonDecode(jsonString);
      return decodedList.map((item) => PostResponse.fromJson(item)).toList();
    }
    return [];
  }

  @override
  Future<List<PostResponse>> getPosts(int page, {int limit = 10}) async {
    final allPosts = _getAllCachedPosts();
     if (allPosts.isEmpty) {
      throw Failure(-2, Constants.noCache);
     } 
     // Paginate offline: Calculate slice indexes
    final startIndex = (page - 1) * limit;
    if (startIndex >= allPosts.length) {
      // Out of bounds: return empty list to stop pagination
      return [];
    }
    final endIndex = (startIndex + limit > allPosts.length)
        ? allPosts.length
        : startIndex + limit;
    return allPosts.sublist(startIndex, endIndex);
  }

  @override
  Future<void> savePostsToCache(List<PostResponse> posts, int page) async {
     if (page == 1) {
      // Fresh start: replace cache with page 1
      final jsonString = jsonEncode(posts.map((p) => p.toJson()).toList());
      await _appPreferences.savePostsToCache(jsonString);
    } else {
      // Append subsequent pages while avoiding duplicates
      final allPosts = _getAllCachedPosts();
      final existingIds = allPosts.map((p) => p.id).toSet();
      final uniqueNewPosts = posts.where((p) => !existingIds.contains(p.id)).toList();
      allPosts.addAll(uniqueNewPosts);
      final jsonString = jsonEncode(allPosts.map((p) => p.toJson()).toList());
      await _appPreferences.savePostsToCache(jsonString);
    }
  }
}
