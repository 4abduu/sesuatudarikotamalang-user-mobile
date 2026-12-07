import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/creator_avatar.dart';
import '../../../../data/models/creator_model.dart';
import '../../viewmodel/home_view_model.dart';

/// Rak geser avatar kreator. Mengatur padding horizontalnya sendiri agar bisa
/// digeser sampai tepi layar.
class CreatorsPreviewSection extends StatelessWidget {
  const CreatorsPreviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final top = context.watch<HomeViewModel>().featuredCreators;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Kenal para kreator',
                  style: AppTextStyles.h2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/kreator'),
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
        if (top.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Text('Belum ada data kreator'),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final creator in top)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _CreatorItem(
                      creator: creator,
                      onTap: () => context.pushNamed(
                        'creatorProfile',
                        pathParameters: {'id': creator.id},
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CreatorItem extends StatelessWidget {
  const _CreatorItem({required this.creator, required this.onTap});

  final CreatorModel creator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      child: Semantics(
        button: true,
        label: 'Kreator ${creator.name}',
        hint: 'Buka profil kreator',
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                CreatorAvatar(
                  avatarUrl: creator.avatarUrl,
                  name: creator.name,
                  size: 64,
                  isOfficial: creator.isOfficial,
                ),
                const SizedBox(height: 6),
                Text(
                  creator.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                    color: AppColors.foreground,
                  ),
                ),
                if (creator.rating > 0) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: AppColors.mustard,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        creator.rating.toStringAsFixed(1),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
