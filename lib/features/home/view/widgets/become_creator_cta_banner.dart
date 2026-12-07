import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/viewmodel/auth_view_model.dart';

/// Ajakan jadi kreator versi ramping. Kondisi tampil tidak berubah:
/// disembunyikan untuk akun yang sudah menjadi kreator.
class BecomeCreatorCtaBanner extends StatelessWidget {
  const BecomeCreatorCtaBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (auth.isAuthenticated && !auth.isBuyer) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Punya karya sendiri?', style: AppTextStyles.title),
          const SizedBox(height: 4),
          Text(
            'Titipkan karyamu di toko Kayutangan. Kami bantu kurasi, pajang, dan jualkan.',
            style: AppTextStyles.bodyMuted.copyWith(fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => context.push('/daftar-kreator'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              textStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Wrap(
              spacing: 4,
              children: [
                Text('Daftar jadi kreator'),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
