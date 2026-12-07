import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesuatu_darikota_malang/core/widgets/app_image.dart';
import 'package:sesuatu_darikota_malang/core/widgets/art_image.dart';

void main() {
  for (final url in <String?>[null, '', '   ']) {
    for (final kind in AppImageKind.values) {
      testWidgets('empty URL $url uses $kind fallback at thumbnail size',
          (tester) async {
        await tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: AppImage(
          url: url,
          kind: kind,
          seed: 'product-1',
          label: 'Dini Draws',
          width: 52,
          height: 52,
        ))));
        expect(find.byType(AppImageFallback), findsOneWidget);
        expect(find.byType(Image), findsNothing);
        if (kind == AppImageKind.product) {
          expect(find.byType(ArtImage), findsOneWidget);
        }
        if (kind == AppImageKind.profile) {
          expect(find.text('DD'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('failed image decoding uses the same fallback', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: AppImage(
      provider: MemoryImage(Uint8List.fromList([0, 1, 2])),
      kind: AppImageKind.product,
      seed: 'product-1',
      width: 64,
      height: 64,
    ))));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.byType(ArtImage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
