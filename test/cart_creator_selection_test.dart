import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sesuatu_darikota_malang/core/di/app_dependencies.dart';
import 'package:sesuatu_darikota_malang/data/models/cart_item_model.dart';
import 'package:sesuatu_darikota_malang/data/repositories/auth_repository.dart';
import 'package:sesuatu_darikota_malang/data/repositories/cart_repository.dart';
import 'package:sesuatu_darikota_malang/data/services/session_store.dart';
import 'package:sesuatu_darikota_malang/features/auth/viewmodel/auth_view_model.dart';
import 'package:sesuatu_darikota_malang/features/cart/view/cart_selection_screen.dart';
import 'package:sesuatu_darikota_malang/features/cart/viewmodel/cart_view_model.dart';

class _Cart extends CartViewModel {
  _Cart(super.repository);
  @override
  Future<void> refresh() async {}
}

void main() {
  testWidgets(
      'creator selects available items only and reflects partial selection',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final d = AppDependencies();
    final repository = CartRepository(d.api);
    final vm = _Cart(repository);
    final auth = AuthViewModel(
        repository: AuthRepository(d.api, d.tokenStorage, SessionStore()));
    vm.items = List.generate(
        4,
        (index) => CartItemModel.fromJson({
              'id': 'i$index',
              'productId': 'p$index',
              'quantity': 1,
              'status': index == 2 ? 'out_of_stock' : 'ok',
              'unitPrice': 10000,
              'lineTotal': index == 2 ? 0 : 10000,
              'product': {
                'name': 'Produk $index',
                'artisan': {
                  'id': index == 3 ? 'b' : 'a',
                  'brandName': index == 3 ? 'Kreator B' : 'Kreator A'
                }
              },
            }));
    final router = GoRouter(initialLocation: '/keranjang', routes: [
      GoRoute(path: '/keranjang', builder: (_, __) => const CartScreen()),
    ]);
    addTearDown(router.dispose);
    addTearDown(vm.dispose);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider<CartViewModel>.value(value: vm),
      ChangeNotifierProvider<AuthViewModel>.value(value: auth),
    ], child: MaterialApp.router(routerConfig: router)));
    await tester.pumpAndSettle();
    final header = find.byKey(const ValueKey('creator-selection:a'));
    expect(tester.widget<CheckboxListTile>(header).value, isFalse);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.text('Checkout (2)'), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(header).value, isTrue);
    final firstItem = find.descendant(
        of: find.byKey(const ValueKey('i0')), matching: find.byType(Checkbox));
    await tester.tap(firstItem);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(header).value, isNull);
    expect(find.text('Checkout (1)'), findsOneWidget);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.text('Checkout (2)'), findsOneWidget);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.text('Checkout (0)'), findsOneWidget);
    vm.items = vm.items
        .where((item) => item.artisanId == 'a' && item.status != 'ok')
        .toList();
    vm.items.add(CartItemModel.fromJson({
      'id': 'unavailable',
      'status': 'product_unavailable',
      'product': {
        'name': 'Produk tidak tersedia',
        'artisan': {'id': 'a', 'brandName': 'Kreator A'}
      },
    }));
    vm.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('creator-selection:a')), findsNothing);
    expect(find.text('Keranjang masih kosong.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
