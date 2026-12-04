import 'package:flutter/material.dart';

/// Sisakan tinggi gambar hampir persegi, termasuk saat teks diperbesar.
SliverGridDelegate productGridDelegate(
  BuildContext context, {
  double horizontalPadding = 32,
}) {
  final cardWidth =
      (MediaQuery.sizeOf(context).width - horizontalPadding - 8) / 2;
  final infoHeight = 20 + MediaQuery.textScalerOf(context).scale(120);
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    mainAxisExtent: cardWidth * 0.95 + infoHeight,
  );
}
