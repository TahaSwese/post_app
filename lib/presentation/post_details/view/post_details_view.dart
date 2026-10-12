import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_app/app/di.dart';
import 'package:post_app/domain/model/models.dart';
import 'package:post_app/presentation/post_details/cubit/post_details_cubit.dart';
import 'package:post_app/presentation/resources/strings_manager.dart';

part "components/post_details.dart";

class PostDetailsView extends StatelessWidget {
  final int postId;
  const PostDetailsView({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<PostDetailsCubit>()..getPostDetails(postId),
      child: Scaffold(
        appBar: AppBar(title: Text("Post #$postId")),
        body: BlocBuilder<PostDetailsCubit, PostDetailsState>(
          builder: (context, state) {
            if (state is PostDetailsLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is PostDetailsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message, style: TextStyle(color: Colors.red)),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<PostDetailsCubit>().getPostDetails(postId),
                       child: Text(AppStrings.refresh)
                      )
                  ],
                ),
              );
            } else if (state is PostDetailsSuccess) {
                return _buildPostContent(state.post);
            }
            return SizedBox.shrink();
            }
          ),
        ),
      );
    }
  }