import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'art_image.dart';

enum AppImageKind { product, profile, photo }

class AppImage extends StatelessWidget {
  const AppImage(
      {super.key,
      this.url,
      this.provider,
      this.kind = AppImageKind.photo,
      this.seed = '',
      this.label = '',
      this.categoryId,
      this.width,
      this.height,
      this.fit = BoxFit.cover});

  final String? url;
  final ImageProvider? provider;
  final AppImageKind kind;
  final String seed, label;
  final String? categoryId;
  final double? width, height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final source = provider ??
        ((url?.trim().isNotEmpty ?? false) ? NetworkImage(url!.trim()) : null);
    Widget fallback() => AppImageFallback(
        kind: kind, seed: seed, label: label, categoryId: categoryId);
    return SizedBox(
        width: width,
        height: height,
        child: source == null
            ? fallback()
            : Image(
                image: source,
                width: width,
                height: height,
                fit: fit,
                semanticLabel: label.isEmpty ? 'Foto' : label,
                errorBuilder: (_, __, ___) => fallback(),
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const ColoredBox(
                        color: AppColors.surfaceAlt,
                        child: Center(
                            child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                    semanticsLabel: 'Memuat foto'))),
                      )));
  }
}

class AppImageFallback extends StatelessWidget {
  const AppImageFallback(
      {super.key,
      this.kind = AppImageKind.photo,
      this.seed = '',
      this.label = '',
      this.categoryId});
  final AppImageKind kind;
  final String seed, label;
  final String? categoryId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 100 || constraints.maxHeight < 100;
      if (kind == AppImageKind.product) {
        return Semantics(
            label: 'Foto produk belum tersedia',
            child: ArtImage(
                seed: seed,
                categoryId: categoryId,
                label: compact ? '' : label,
                compact: compact));
      }
      final initials = label
          .trim()
          .split(RegExp(r'\s+'))
          .where((part) => part.isNotEmpty)
          .take(2)
          .map((part) => part.characters.first)
          .join()
          .toUpperCase();
      return Semantics(
          image: true,
          label: kind == AppImageKind.profile
              ? 'Foto profil belum tersedia'
              : 'Foto belum tersedia',
          child: ColoredBox(
              color: kind == AppImageKind.profile
                  ? AppColors.primary
                  : AppColors.surfaceAlt,
              child: Center(
                  child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: kind == AppImageKind.profile
                            ? Text(initials.isEmpty ? '?' : initials,
                                style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onPrimary))
                            : const Text('Foto belum tersedia',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.foreground)),
                      )))));
    });
  }
}
