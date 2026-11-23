import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_app/app/cubits/locale_cubit.dart';
import '../../../../app/cubits/theme_cubit.dart';
import '../../../../core/config/routes/app_router.gr.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/resources/l10n.dart';
import '../../../../injection_container.dart';
import '../cubit/post_list_cubit.dart';

part 'components/post_list_body.dart';

@RoutePage()
class PostListPage extends StatelessWidget implements AutoRouteWrapper {
  const PostListPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PostListCubit>()..getPosts(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.postsTitle),
        actions: [
          IconButton(
            onPressed: context.read<LocaleCubit>().toggleLocale,
            icon: const Icon(Icons.language),
          ),
          IconButton(
            onPressed: context.read<ThemeCubit>().toggleTheme,
            icon: Icon(
              context.watch<ThemeCubit>().state.isDark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: BlocBuilder<PostListCubit, PostListState>(
        builder: (context, state) {
          switch (state.status) {
            case PostListStatus.initial:
            case PostListStatus.loading:
              return Center(
                child: CircularProgressIndicator.adaptive(
                  valueColor: AlwaysStoppedAnimation(AppColors.primary),
                ),
              );
            case PostListStatus.empty:
              return Center(
                child: Text(
                  context.l10n.noPostsFound,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            case PostListStatus.failure:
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
                        onPressed: () =>
                            context.read<PostListCubit>().getPosts(),
                        child: Text(context.l10n.refresh),
                      ),
                    ],
                  ),
                ),
              );
            case PostListStatus.success:
              return _PostListBody(state: state);
          }
        },
      ),
    );
  }
}
