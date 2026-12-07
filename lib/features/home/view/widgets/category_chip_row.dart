import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../catalog/viewmodel/app_config_view_model.dart';

/// Satu baris kategori yang bisa digeser. Mengetuk chip membuka katalog
/// dengan kategori itu (sama seperti grid kategori sebelumnya).
class CategoryChipRow extends StatelessWidget {
  const CategoryChipRow({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<AppConfigViewModel>().categories;
    if (categories.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Material(
                color: AppColors.surface,
                shape: const StadiumBorder(
                  side: BorderSide(color: AppColors.border),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => context.push('/katalog?kategori=${category.id}'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Center(
                      widthFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          category.name,
                          maxLines: 1,
                          style: AppTextStyles.label,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
