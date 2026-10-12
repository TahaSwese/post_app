import 'package:flutter/material.dart';
import 'package:post_app/presentation/post_list/view/post_list_view.dart';
import '../../app/di.dart';
import '../post_details/view/post_details_view.dart';

class Routes {
  static const String postsListRoute = "/";
  static const String postDetailsRoute = "/postDetails";
}

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.postsListRoute:
        initPostsListModule();
        return MaterialPageRoute(builder: (_) => const PostsListView());

      case Routes.postDetailsRoute:
        initPostDetailsModule();
        final postId = settings.arguments as int;
        return MaterialPageRoute(builder: (_) => PostDetailsView(postId: postId),
        );

      default:
        return unDefinedRoute();
    }
  }

  static Route<dynamic> unDefinedRoute() {
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text("Route Not Found")),
      ),
    );
  }
}
