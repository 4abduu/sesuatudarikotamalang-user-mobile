import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sesuatu_darikota_malang/core/di/app_dependencies.dart';
import 'package:sesuatu_darikota_malang/features/home/viewmodel/home_view_model.dart';
import 'package:sesuatu_darikota_malang/data/repositories/catalog_repositories.dart';
import 'package:sesuatu_darikota_malang/features/home/view/widgets/pickup_card.dart';

void main() {
  for (final size in [const Size(360, 640), const Size(411, 891)]) {
    for (final scale in [1.0, 1.15, 1.3, 2.0]) {
      testWidgets('pickup layout and navigation $size scale $scale',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final router = GoRouter(routes: [
          GoRoute(
              path: '/',
              builder: (_, __) => Scaffold(
                      body: MediaQuery(
                    data: MediaQueryData(
                        size: size, textScaler: TextScaler.linear(scale)),
                    child: const SingleChildScrollView(
                        padding: EdgeInsets.all(16), child: PickupCard()),
                  ))),
          GoRoute(
              path: '/katalog',
              builder: (_, __) => const Scaffold(body: Text('Tujuan katalog'))),
        ]);
        addTearDown(router.dispose);
        final dependencies = AppDependencies();
        final vm = HomeViewModel(
          products: dependencies.products,
          artisans: ArtisanRepository(dependencies.api),
          reviews: ReviewRepository(dependencies.api),
        );
        addTearDown(vm.dispose);
        await tester.pumpWidget(ChangeNotifierProvider<HomeViewModel>.value(
          value: vm,
          child: MaterialApp.router(routerConfig: router),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final card = find.byType(PickupCard);
        expect(tester.getSize(card).height, greaterThanOrEqualTo(56));
        expect(find.text('Pesan dari HP, ambil di Kayutangan'), findsOneWidget);
        await tester.tap(find.byType(InkWell).first);
        await tester.pumpAndSettle();
        expect(find.text('Tujuan katalog'), findsOneWidget);
      });
    }
  }
}
