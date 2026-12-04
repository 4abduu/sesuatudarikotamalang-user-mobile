import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sesuatu_darikota_malang/core/di/app_dependencies.dart';
import 'package:sesuatu_darikota_malang/core/utils/product_grid.dart';
import 'package:sesuatu_darikota_malang/core/widgets/product_card.dart';
import 'package:sesuatu_darikota_malang/data/models/product_model.dart';
import 'package:sesuatu_darikota_malang/data/repositories/catalog_repositories.dart';
import 'package:sesuatu_darikota_malang/features/catalog/viewmodel/app_config_view_model.dart';
import 'package:sesuatu_darikota_malang/data/models/category_model.dart';
import 'package:sesuatu_darikota_malang/features/home/view/widgets/category_grid.dart';
import 'package:sesuatu_darikota_malang/features/catalog/view/widgets/category_filter_chips.dart';
import 'package:sesuatu_darikota_malang/core/widgets/feature_tour.dart';
import 'package:sesuatu_darikota_malang/core/widgets/review_card.dart';
import 'package:sesuatu_darikota_malang/data/models/review_model.dart';
import 'package:sesuatu_darikota_malang/features/reservation/view/widgets/pickup_location_card.dart';

class _Config extends AppConfigViewModel {
  _Config() : super(categories: CategoryRepository(AppDependencies().api), settings: SettingsRepository(AppDependencies().api));
  @override
  List<CategoryModel> get categories => const [
    CategoryModel(id: 'pin', name: 'Pin Enamel'),
    CategoryModel(id: 'wood', name: 'Kriya Kayu'),
    CategoryModel(id: 'postcard', name: 'Postcard'),
    CategoryModel(id: 'sticker', name: 'Stiker'),
  ];
}

void main() {
  testWidgets('tour scrolls to target, keeps action visible and closes safely', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final target = GlobalKey();
    FeatureTourHandle? handle;
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(size: Size(360, 640), padding: EdgeInsets.only(top: 24, bottom: 24), textScaler: TextScaler.linear(1.15)),
      child: Builder(builder: (context) => Scaffold(body: SingleChildScrollView(child: Column(children: [
        TextButton(onPressed: () {
          handle = showFeatureTour(context, [FeatureTourStep(target: target, title: 'Stok ada di sini', description: List.filled(30, 'Keterangan varian yang panjang.').join(' '))]);
        }, child: const Text('Buka tur')),
        const SizedBox(height: 1000),
        SizedBox(key: target, height: 48, child: const Text('Target stok')),
        const SizedBox(height: 600),
      ])))),
    )));
    await tester.tap(find.text('Buka tur'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byKey(target)).top, inExclusiveRange(0, 640));
    final action = tester.getRect(find.widgetWithText(TextButton, 'Selesai'));
    expect(action.bottom, lessThanOrEqualTo(624));
    expect(action.top, greaterThanOrEqualTo(24));
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Stok ada di sini'), findsNothing);
    handle!.close();
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 360.0, 411.0]) {
    for (final scale in [0.9, 1.0, 1.15]) {
      testWidgets('product grid width $width scale $scale', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = AppDependencies().api;
        final config = AppConfigViewModel(
          categories: CategoryRepository(api),
          settings: SettingsRepository(api),
        );
        addTearDown(config.dispose);
        final product = ProductModel.fromJson({
          'id': 'layout',
          'name': 'Mug Lukis Tangan Pasar Besar Malang',
          'shortDescription': 'Kerajinan tangan dengan deskripsi panjang',
          'price': 999999999,
          'isOfficial': true,
          'soldCount': 99999,
        });
        await tester.pumpWidget(ChangeNotifierProvider.value(
          value: config,
          child: MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: Size(width, 900), textScaler: TextScaler.linear(scale)),
              child: Scaffold(body: Builder(builder: (context) => GridView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: productGridDelegate(context),
                children: [ProductCard(product: product)],
              ))),
            ),
          ),
        ));
        expect(tester.takeException(), isNull);
        expect(find.text('Baru'), findsOneWidget);
        final image = find.descendant(of: find.byType(ProductCard), matching: find.byType(Stack)).first;
        final cardSize = tester.getSize(find.byType(ProductCard));
        expect(tester.getSize(image).height, greaterThanOrEqualTo(cardSize.width * 0.8));
      });
      testWidgets('categories width $width scale $scale', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final config = _Config();
        addTearDown(config.dispose);
        await tester.pumpWidget(ChangeNotifierProvider<AppConfigViewModel>.value(
          value: config,
          child: MaterialApp(home: MediaQuery(
            data: MediaQueryData(size: Size(width, 900), textScaler: TextScaler.linear(scale)),
            child: Scaffold(body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [const CategoryGrid(), CategoryFilterChips(onSelected: (_) {})]),
            )),
          )),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
      testWidgets('long review and pickup text width $width scale $scale', (tester) async {
        tester.view.physicalSize = Size(width, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(MaterialApp(home: MediaQuery(
          data: MediaQueryData(size: Size(width, 1200), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
            ReviewCard(review: ReviewModel.fromJson({'author': 'Nama Pembeli Sangat Panjang Sekali', 'city': 'Kota Malang dan Sekitarnya', 'rating': 5, 'comment': 'Produk bagus', 'date': '2026-12-03'})),
            const PickupLocationCard(),
          ]))),
        )));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
