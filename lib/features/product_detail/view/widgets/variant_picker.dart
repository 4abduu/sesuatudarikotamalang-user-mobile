import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/product_model.dart';
import '../../viewmodel/variant_selection_view_model.dart';

class VariantPicker extends StatelessWidget {
  final ProductModel product;
  final VariantSelectionViewModel provider;

  /// Sembunyikan baris judul "Pilih Varian" + label stok (mis. di langkah
  /// Jadwal reservasi, yang punya kartu varian tanpa judul di TSX).
  final bool showHeader;
  const VariantPicker({super.key, required this.product, required this.provider, this.showHeader = true});

  @override
  Widget build(BuildContext context) {
    if (!product.hasVariants) {
      return Text('Stok tersedia: ${product.totalStock}', style: AppTextStyles.bodyMuted);
    }

    final matched = provider.matchedVariant;
    final int stockToShow = matched != null ? matched.effectiveStock : product.totalStock;
    final isZero = stockToShow <= 0;
    final isLimited = stockToShow <= 10 && stockToShow > 0;
    final stockLabel = isZero
        ? 'Stok habis'
        : stockToShow > 10
            ? 'Stok 10+ tersedia'
            : 'Stok terbatas · $stockToShow tersedia';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text('Pilih Varian', style: AppTextStyles.h3)),
            Flexible(child: Text(
              stockLabel,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isZero
                    ? AppColors.destructive
                    : (isLimited ? AppColors.mustard : AppColors.muted),
              ),
            )),
          ],
        ),
        if (showHeader) const SizedBox(height: 12),
        ...product.variantOptions.asMap().entries.map((entry) {
          final i = entry.key;
          final opt = entry.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(opt.name, style: AppTextStyles.label)),
                  const SizedBox(width: 8),
                  Flexible(child: Text(provider.selected[i] ?? 'Pilih dulu', style: AppTextStyles.caption, textAlign: TextAlign.end)),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: opt.values.map((v) {
                  final active = provider.selected[i] == v;
                  final available = provider.isValueAvailable(i, v);

                  // Cek apakah varian ini stoknya habis
                  final matchingVariants = product.variants.where((vr) {
                    if (vr.options.length <= i || vr.options[i] != v) return false;
                    return provider.selected.asMap().entries.every(
                        (e) => e.key == i || e.value == null || vr.options[e.key] == e.value);
                  });
                  final isOutOfStock = matchingVariants.isNotEmpty &&
                      matchingVariants.every((vr) => vr.effectiveStock <= 0);

                  final chipBg = active
                      ? (isOutOfStock ? AppColors.destructive.withValues(alpha: 0.85) : AppColors.primary)
                      : (isOutOfStock ? AppColors.surfaceAlt : (available ? AppColors.surface : AppColors.surfaceAlt));
                  final chipBorder = active
                      ? (isOutOfStock ? AppColors.destructive : AppColors.primary)
                      : (isOutOfStock ? AppColors.border : (available ? AppColors.border : AppColors.border));
                  final chipText = isOutOfStock ? '$v (Habis)' : v;

                  return GestureDetector(
                    onTap: () => provider.selectOption(i, v),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: chipBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: chipBorder),
                      ),
                      child: Text(
                        chipText,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? AppColors.onPrimary
                              : (isOutOfStock
                                  ? AppColors.muted
                                  : (available ? AppColors.foreground : AppColors.muted)),
                          decoration: available && !isOutOfStock ? TextDecoration.none : TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
          );
        }),
        Text(
          provider.matchedVariant == null
              ? 'Belum memilih varian'
              : 'Varian terpilih: ${provider.variantLabel}',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
