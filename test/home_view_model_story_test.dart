import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sesuatu_darikota_malang/core/network/api_service.dart';
import 'package:sesuatu_darikota_malang/core/network/token_storage.dart';
import 'package:sesuatu_darikota_malang/data/repositories/catalog_repositories.dart';
import 'package:sesuatu_darikota_malang/features/home/viewmodel/home_view_model.dart';
import 'package:sesuatu_darikota_malang/features/home/view/widgets/story_highlight_section.dart';

class _Tokens implements TokenStorage {
  @override
  Future<String?> getToken() async => null;
  @override
  Future<void> saveToken(String token) async {}
  @override
  Future<void> removeToken() async {}
}

Future<HomeViewModel> loadHome(List<Map<String, dynamic>> products) async {
  final api = ApiService(
      baseUrl: 'http://home.test/api',
      tokenStorage: _Tokens(),
      client: MockClient((request) async => http.Response(
          jsonEncode(
            request.url.path.endsWith('/products')
                ? {'products': products}
                : {},
          ),
          200)));
  final vm = HomeViewModel(
      products: ProductRepository(api),
      artisans: ArtisanRepository(api),
      reviews: ReviewRepository(api));
  await vm.init();
  return vm;
}

Map<String, dynamic> product(int index, {bool story = true}) => {
      'id': 'p$index',
      'name': 'Karya $index',
      'soldCount': 100 - index,
      'artisanName': 'Kreator dengan nama panjang untuk pengujian',
      if (story)
        'story': {
          'title': 'Cerita karya dari Kayutangan dengan judul panjang',
          'body': List.filled(30, 'Cerita panjang karya ini.').join(' ')
        },
    };

void main() {
  test(
      'story prefers highest scored product outside recommendations without mutating order',
      () async {
    final vm = await loadHome(List.generate(10, product));
    addTearDown(vm.dispose);
    expect(vm.storyHighlight?.id, 'p8');
    expect(vm.recommendedProducts.map((p) => p.id),
        ['p0', 'p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7']);
    expect(vm.products.map((p) => p.id),
        ['p0', 'p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7', 'p8', 'p9']);
  });
  test('story falls back to recommendation', () async {
    final vm = await loadHome([product(0), product(1)]);
    addTearDown(vm.dispose);
    expect(vm.storyHighlight?.id, 'p0');
  });
  test('no story returns null', () async {
    final vm = await loadHome([product(0, story: false)]);
    addTearDown(vm.dispose);
    expect(vm.storyHighlight, isNull);
  });
  for (final size in [const Size(360, 640), const Size(411, 891)]) {
    for (final scale in [1.0, 1.15, 1.3, 2.0]) {
      for (final hasStory in [true, false]) {
        testWidgets('story layout $size scale $scale; story $hasStory',
            (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final vm = await loadHome([product(0, story: hasStory)]);
          addTearDown(vm.dispose);
          final router = GoRouter(routes: [
            GoRoute(
                path: '/',
                builder: (_, __) => Scaffold(
                    body: MediaQuery(
                        data: MediaQueryData(
                            textScaler: TextScaler.linear(scale)),
                        child: const SingleChildScrollView(
                            child: StoryHighlightSection())))),
            GoRoute(
                path: '/produk/:id',
                name: 'productDetail',
                builder: (_, state) => Scaffold(
                    body: Text('Produk ${state.pathParameters['id']}'))),
          ]);
          addTearDown(router.dispose);
          await tester.pumpWidget(ChangeNotifierProvider.value(
              value: vm, child: MaterialApp.router(routerConfig: router)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (hasStory) {
            await tester.ensureVisible(find.text('Lihat'));
            await tester.tap(find.text('Lihat'));
            await tester.pumpAndSettle();
            expect(find.text('Produk p0'), findsOneWidget);
          } else {
            expect(find.text('Karya bercerita'), findsNothing);
          }
        });
      }
    }
  }
}
