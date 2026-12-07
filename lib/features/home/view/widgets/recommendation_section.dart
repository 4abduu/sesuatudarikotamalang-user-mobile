import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../viewmodel/home_view_model.dart';
import 'product_rail_card.dart';

/// Rak geser "Paling banyak diburu". Mengatur padding horizontalnya sendiri
/// agar deretan kartu bisa digeser sampai tepi layar.
class RecommendationSection extends StatelessWidget {
  const RecommendationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final top = vm.recommendedProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Paling banyak diburu',
                  style: AppTextStyles.h2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/katalog'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Semua'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (top.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final product in top)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ProductRailCard(
                      product: product,
                      onTap: () => context.pushNamed(
                        'productDetail',
                        pathParameters: {'id': product.id},
                      ),
                    ),
                  ),
              ],
            ),
          )
        else if (vm.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          )
        else if (vm.errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Produk belum bisa dimuat. Periksa koneksimu, lalu coba lagi.',
                  style: AppTextStyles.bodyMuted,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => vm.refresh(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 44),
                  ),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('Belum ada produk rekomendasi')),
          ),
      ],
    );
  }
}
