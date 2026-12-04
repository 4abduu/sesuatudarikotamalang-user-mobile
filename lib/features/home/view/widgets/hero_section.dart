import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/widgets/badge_chip.dart';
import '../../../../data/models/product_model.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../viewmodel/home_view_model.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primaryLight, AppColors.background])),
      child: Stack(children: [
        // Ornamen swirl besar samar di kanan atas (-right-4 top-8, 112px, 20%).

        SafeArea(
            child: Padding(
                // px-5 pt-10 pb-5
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        BadgeChip(badge: BadgeType.story),
                        Spacer(),
                      ]),
                      const SizedBox(height: 12),
                      Text('Sesuatu dari\nKota Malang',
                          style: GoogleFonts.baloo2(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onPrimary,
                              height: 1.1)),
                      const SizedBox(height: 12),
                      Text(
                          'Oleh-oleh artisan & creative market dari kawasan Kayutangan Heritage. Setiap karya dibuat tangan, punya cerita.',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              height: 1.375,
                              color:
                                  AppColors.onPrimary.withValues(alpha: 0.85))),
                      const SizedBox(height: 16),
                      // CTA card-like row with sticker shadow.
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.onPrimary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppShadows.sticker,
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          Expanded(
                              child: ElevatedButton(
                                  onPressed: () => context.push('/katalog'),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: AppColors.onPrimary,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      textStyle: GoogleFonts.baloo2(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                  child: const Text('Lihat Katalog'),
                              ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                              child: OutlinedButton(
                                  onPressed: () => context.push('/kreator'),
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      side: const BorderSide(
                                          color: AppColors.primary, width: 1),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      textStyle: GoogleFonts.baloo2(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                  child: const Text('Artisans'),
                              ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      Consumer<HomeViewModel>(
                        builder: (context, reviewsProv, _) {
                          final rating = reviewsProv.storeRating > 0 ? reviewsProv.storeRating : 4.4;
                          final total = reviewsProv.storeReviewTotal > 0 ? reviewsProv.storeReviewTotal : 191;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      RatingStars(value: rating, size: 12),
                                      const SizedBox(width: 6),
                                      Text(
                                        rating.toStringAsFixed(1),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '($total ulasan)',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppColors.primary.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 16, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Kayutangan',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.primary.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ]))),
      ]),
    );
  }
}
