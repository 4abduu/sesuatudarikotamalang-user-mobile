import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sesuatu_darikota_malang/core/di/app_dependencies.dart';
import 'package:sesuatu_darikota_malang/data/models/category_model.dart';
import 'package:sesuatu_darikota_malang/data/repositories/catalog_repositories.dart';
import 'package:sesuatu_darikota_malang/features/catalog/viewmodel/app_config_view_model.dart';
import 'package:sesuatu_darikota_malang/features/home/view/widgets/category_chip_row.dart';

class _Config extends AppConfigViewModel {
  _Config(this.items)
      : super(
            categories: CategoryRepository(AppDependencies().api),
            settings: SettingsRepository(AppDependencies().api));
  final List<CategoryModel> items;
  @override
  List<CategoryModel> get categories => items;
}

void main() {
  for (final empty in [false, true]) {
    testWidgets('category chips scroll and navigate; empty $empty',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final config = _Config(empty
          ? []
          : const [
              CategoryModel(id: 'pin', name: 'Pin Enamel'),
              CategoryModel(id: 'wood', name: 'Kriya Kayu'),
              CategoryModel(id: 'postcard', name: 'Postcard'),
              CategoryModel(id: 'sticker', name: 'Stiker'),
            ]);
      addTearDown(config.dispose);
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(
                    body: MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
                  child: CategoryChipRow(),
                ))),
        GoRoute(
            path: '/katalog',
            builder: (_, state) => Scaffold(
                body:
                    Text('Kategori ${state.uri.queryParameters['kategori']}'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ChangeNotifierProvider<AppConfigViewModel>.value(
          value: config, child: MaterialApp.router(routerConfig: router)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (empty) {
        expect(find.byType(InkWell), findsNothing);
      } else {
        final chip = find
            .ancestor(
                of: find.text('Pin Enamel'), matching: find.byType(InkWell))
            .first;
        expect(tester.getSize(chip).height, greaterThanOrEqualTo(44));
        await tester.drag(
            find.byType(SingleChildScrollView), const Offset(-400, 0));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Stiker'));
        await tester.pumpAndSettle();
        expect(find.text('Kategori sticker'), findsOneWidget);
      }
    });
  }
}
