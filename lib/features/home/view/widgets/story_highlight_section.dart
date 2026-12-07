import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_image.dart';
import '../../viewmodel/home_view_model.dart';

/// Kartu ringkas satu karya beserta ceritanya. Disembunyikan sepenuhnya
/// (termasuk jaraknya) bila tidak ada produk yang punya cerita.
class StoryHighlightSection extends StatelessWidget {
  const StoryHighlightSection({super.key});

  @override
  Widget build(BuildContext context) {
    final product = context.watch<HomeViewModel>().storyHighlight;
    final story = product?.story;
    if (product == null || story == null) return const SizedBox.shrink();

    final title =
        story.title.trim().isNotEmpty ? story.title.trim() : product.name;
    final maker = product.artisanName.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.soft,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.pushNamed(
              'productDetail',
              pathParameters: {'id': product.id},
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 96,
                      height: 96,
                      child: AppImage(
                        url: (story.coverImageUrl?.trim().isNotEmpty ?? false)
                            ? story.coverImageUrl
                            : product.images.firstOrNull,
                        kind: AppImageKind.product,
                        seed: product.id,
                        label: product.name,
                        categoryId: product.categoryId,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 16,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.mustard,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Cerita di balik karya',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.eyebrow
                                    .copyWith(color: AppColors.muted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.h3
                              .copyWith(fontSize: 15, height: 1.25),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                maker.isNotEmpty ? 'Oleh $maker' : product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.label,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Lihat',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
