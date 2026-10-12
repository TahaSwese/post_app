import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_app/app/di.dart';
import 'package:post_app/presentation/post_list/cubit/post_list_cubit.dart';
import 'package:post_app/presentation/resources/routes_manager.dart';
import 'package:post_app/presentation/resources/strings_manager.dart';

part 'components/post_list.dart';

class PostsListView extends StatelessWidget {
  const PostsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
    create: (context) => getIt<PostListCubit>(),
    child: Scaffold(
      appBar: AppBar(title: Text(AppStrings.title)),
      body: BlocBuilder<PostListCubit, PostListState>(
        builder: (context, state) {
          if (state is PostListLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is PostListEmpty) {
            return Center(child: Text(state.message));
          }
          else if (state is PostListError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  ElevatedButton(
                    onPressed: context.read<PostListCubit>().getPosts,
                     child: Text(AppStrings.refresh)
                     )
                ],
              ),
            );
          }
          else if (state is PostListSuccess) {
            return _Postlist(state);
          }
          return Container();
        },
      ),
      ),
    );
  }
}
