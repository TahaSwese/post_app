import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/resources/l10n.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/post.dart';
import '../cubit/post_details_cubit.dart';

part 'components/post_details_card.dart';

@RoutePage()
class PostDetailsPage extends StatelessWidget implements AutoRouteWrapper {
  final int postId;

  const PostDetailsPage({super.key, required this.postId});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PostDetailsCubit>()..getPostDetails(postId),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.postDetailsTitle(postId)),
      ),
      body: BlocBuilder<PostDetailsCubit, PostDetailsState>(
        builder: (context, state) {
          switch (state.status) {
            case PostDetailsStatus.initial:
            case PostDetailsStatus.loading:
              return Center(
                child: CircularProgressIndicator.adaptive(
                  valueColor: AlwaysStoppedAnimation(AppColors.primary),
                ),
              );
            case PostDetailsStatus.failure:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.s16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        state.errorMessage.isEmpty
                            ? context.l10n.unknownError
                            : state.errorMessage,
                        style: TextStyle(color: AppColors.error),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSizes.s16),
                      ElevatedButton(
                        onPressed: () => context
                            .read<PostDetailsCubit>()
                            .getPostDetails(postId),
                        child: Text(context.l10n.refresh),
                      ),
                    ],
                  ),
                ),
              );
            case PostDetailsStatus.success:
              if (state.post == null) {
                return Center(
                  child: Text(
                    context.l10n.noPostsFound,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }
              return _PostDetailsCard(post: state.post!);
          }
        },
      ),
    );
  }
}
