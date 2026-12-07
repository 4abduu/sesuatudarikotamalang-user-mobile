import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../data/models/product_model.dart';

/// Kartu produk ringkas untuk rak geser di beranda: foto persegi, nama, harga,
/// rating, dan jumlah terjual.
class ProductRailCard extends StatelessWidget {
  const ProductRailCard(
      {super.key, required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  static const double width = 140;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: 'Produk ${product.name}',
        hint: 'Buka detail produk',
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: AppImage(
                    url: product.images.firstOrNull,
                    kind: AppImageKind.product,
                    seed: product.id,
                    label: product.name,
                    categoryId: product.categoryId,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(product.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.baloo2(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (product.reviewCount == 0)
                    Text(
                      'Baru',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    )
                  else ...[
                    const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: AppColors.mustard,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${product.soldCount} terjual',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
