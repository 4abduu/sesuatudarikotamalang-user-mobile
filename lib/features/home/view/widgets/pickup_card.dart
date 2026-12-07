import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../viewmodel/home_view_model.dart';

/// Baris status pickup di puncak beranda. Isinya mengikuti jadwal libur dan
/// slot hari ini; bila jadwal belum termuat, tampil teks umum. Mengetuknya
/// membuka katalog.
class PickupCard extends StatelessWidget {
  const PickupCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final state = vm.pickupState;
    final nextDate = vm.nextPickupDate;
    final slots = vm.pickupSlotsLabel;
    final nextText =
        nextDate != null ? 'Pickup berikutnya ${_formatDay(nextDate)}.' : null;

    final String title;
    final String detail;
    switch (state) {
      case PickupOpenState.open:
        title = 'Ada pickup hari ini';
        detail = slots != null
            ? 'Slot $slots, ambil di toko Kayutangan.'
            : 'Pesan dari HP, ambil di toko Kayutangan.';
      case PickupOpenState.closed:
        title = 'Toko libur hari ini';
        detail = [
          _sentence(vm.pickupClosedInfo?.reason ?? ''),
          if (nextText != null) nextText,
        ].where((part) => part.isNotEmpty).join(' ');
      case PickupOpenState.ended:
        title = 'Pickup hari ini sudah selesai';
        detail = nextText ?? 'Kamu tetap bisa memesan untuk hari lain.';
      case PickupOpenState.full:
        title = 'Slot hari ini penuh';
        detail = nextText ?? 'Kamu tetap bisa memesan untuk hari lain.';
      case PickupOpenState.unknown:
        title = 'Pesan dari HP, ambil di Kayutangan';
        detail = 'Pilih karya, reservasi, lalu ambil di toko.';
    }

    return Semantics(
      button: true,
      label: detail.isEmpty ? title : '$title. $detail',
      hint: 'Buka katalog',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onTap: () => context.push('/katalog'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 22,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            if (state != PickupOpenState.unknown) ...[
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: state == PickupOpenState.open
                                      ? AppColors.moss
                                      : AppColors.mustard,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (detail.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              height: 1.35,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDay(DateTime date) {
    try {
      return DateFormat('EEEE, d MMMM', 'id_ID').format(date);
    } catch (_) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Alasan libur dari admin bisa tanpa titik di akhir.
  static String _sentence(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    final last = trimmed[trimmed.length - 1];
    return (last == '.' || last == '!' || last == '?') ? trimmed : '$trimmed.';
  }
}
