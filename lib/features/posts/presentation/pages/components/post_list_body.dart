part of '../post_list_page.dart';

class _PostListBody extends StatelessWidget {
  final PostListState state;

  const _PostListBody({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<PostListCubit>().getPosts(),
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (scrollInfo.metrics.pixels >=
              scrollInfo.metrics.maxScrollExtent * 0.9) {
            context.read<PostListCubit>().loadMorePosts();
          }
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSizes.s12),
          itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
          separatorBuilder: (_, _) => Divider(color: AppColors.divider),
          itemBuilder: (context, index) {
            if (index == state.posts.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSizes.s16),
                child: Center(child: CircularProgressIndicator.adaptive()),
              );
            }
            final post = state.posts[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Text(
                  '${post.id}',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                post.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                post.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.textSecondary,
              ),
              onTap: () {
                context.router.push(PostDetailsRoute(postId: post.id));
              },
            );
          },
        ),
      ),
    );
  }
}
