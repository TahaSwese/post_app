// ignore_for_file: constant_identifier_names
import 'package:hive_flutter/hive_flutter.dart';

    const String PREFS_BOX = "app_prefs_box";
    const String PREFS_KEY_POSTS = "PREFS_KEY_POSTS";

   class AppPrefs {
    final Box _box;

    AppPrefs(this._box);

    bool isPostsCacheAvailable() {
      return _box.containsKey(PREFS_KEY_POSTS);
    }

    String getCachedPosts() {
      return _box.get(PREFS_KEY_POSTS, defaultValue: "");
    }

    Future<void> savePostsToCache(String jsonString) async {
      await _box.put(PREFS_KEY_POSTS, jsonString);
    }

    Future<void> clearCache() async {
      await _box.delete(PREFS_KEY_POSTS);
    }
   }