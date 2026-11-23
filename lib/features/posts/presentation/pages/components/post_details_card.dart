part of '../post_details_page.dart';

class _PostDetailsCard extends StatelessWidget {
  final Post post;

  const _PostDetailsCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Card(
        color: AppColors.cardBackground,
        elevation: AppSizes.e4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(
                      context.l10n.postId(post.postId),
                      style: TextStyle(color: AppColors.primary),
                    ),
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  ),
                  const Spacer(),
                  Chip(
                    label: Text(
                      context.l10n.idNumber(post.id),
                      style: TextStyle(color: AppColors.success),
                    ),
                    backgroundColor: AppColors.success.withValues(alpha: 0.1),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s16),
              Text(
                post.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Divider(height: AppSizes.s32, color: AppColors.divider),
              Text(
                post.email,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              Divider(height: AppSizes.s32, color: AppColors.divider),
              Text(
                post.body,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.8,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
