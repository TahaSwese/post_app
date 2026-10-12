part of "../post_list_view.dart";

class _Postlist extends StatelessWidget {
  final PostListSuccess state;

  const _Postlist (this.state);

  @override
  Widget build(BuildContext context) {
   return RefreshIndicator(
     onRefresh: () async => context.read<PostListCubit>().getPosts(),
     child: NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent * 0.9) {
          context.read<PostListCubit>().loadMorePosts();
        }
        return false;
      },
                      child: ListView.separated(
                        padding: EdgeInsets.all(12),
                        itemBuilder: (context, index) {
                          if (index == state.posts.length) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(child: CircularProgressIndicator.adaptive(),),
                              );
                          }
                          final post = state.posts[index];
                          return ListTile(
                            leading: CircleAvatar(child: Text("${post.id}")),
                            title: Text(post.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text( post.email, maxLines: 1, overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Icon(Icons.arrow_forward_ios, size: 15),
                            onTap: () => Navigator.pushNamed(context, Routes.postDetailsRoute,arguments: post.id),
                          );
                        },
                        itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
                         separatorBuilder: (_, _) =>  Divider(),
                      ),
                    )
                  );
                }
              }