import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sesuatu_darikota_malang/app.dart';
import 'package:sesuatu_darikota_malang/core/di/app_dependencies.dart';
import 'package:sesuatu_darikota_malang/core/network/api_service.dart';
import 'package:sesuatu_darikota_malang/core/network/token_storage.dart';
import 'package:sesuatu_darikota_malang/data/models/user_model.dart';
import 'package:sesuatu_darikota_malang/data/repositories/auth_repository.dart';
import 'package:sesuatu_darikota_malang/data/repositories/cart_repository.dart';
import 'package:sesuatu_darikota_malang/data/repositories/catalog_repositories.dart';
import 'package:sesuatu_darikota_malang/data/repositories/notification_repository.dart';
import 'package:sesuatu_darikota_malang/data/services/session_store.dart';
import 'package:sesuatu_darikota_malang/features/auth/viewmodel/auth_view_model.dart';
import 'package:sesuatu_darikota_malang/features/catalog/viewmodel/app_config_view_model.dart';
import 'package:sesuatu_darikota_malang/features/notifications/viewmodel/notifications_view_model.dart';

class _Auth extends AuthViewModel {
  _Auth(AppDependencies d, this.role) : super(repository: AuthRepository(d.api, d.tokenStorage, SessionStore()));
  final Role? role;
  @override
  UserModel? get user => role == null ? null : UserModel(id: 'u1', name: 'Nama Pengguna dan Brand yang Sangat Panjang', email: 'pengguna@example.test', role: role!, creatorId: 'own');
  @override
  bool get isAuthenticated => role != null;
  @override
  bool get isCreator => role == Role.creator;
  @override
  bool get isBuyer => role == Role.buyer;
  @override
  bool get hydrated => true;
  @override
  Future<void> init() async {}
}

final _product = <String, dynamic>{
  'id': 'p1', 'name': 'Mug Lukis Tangan Pasar Besar Malang',
  'shortDescription': 'Kerajinan tangan dari Kota Malang', 'description': 'Deskripsi produk untuk uji layout.',
  'price': 999999, 'artisanId': 'a1', 'categoryId': 'pin', 'isOfficial': true,
  'reviewCount': 39, 'rating': 4.8, 'soldCount': 1234,
  'variantOptions': [{'name': 'Motif dengan nama panjang', 'values': ['Kayutangan Heritage', 'Pasar Besar']}],
  'variants': [{'id': 'v1', 'combination': ['Kayutangan Heritage'], 'stock': 999, 'effectiveStock': 999}],
};
final _artisan = {'id': 'a1', 'brandName': 'Kreator dengan Nama Brand Panjang', 'name': 'Kreator Malang', 'bio': 'Karya asli buatan tangan.', 'status': 'aktif', 'rating': 4.8, 'productCount': 1234};
final _review = {'id': 'r1', 'author': 'Pembeli dengan Nama Sangat Panjang', 'comment': 'Karya bagus dengan detail yang menarik.', 'rating': 5, 'date': '2026-12-03'};

Future<http.Response> _response(http.Request request) async {
  final path = request.url.path;
  Object body = {};
  if (path.endsWith('/settings/public')) {
    body = {'settings': {'appUpdate': {'minimumVersion': '1.0.0'}}};
  } else if (path.endsWith('/categories')) {
    body = {'categories': [{'id': 'pin', 'name': 'Pin Enamel'}, {'id': 'wood', 'name': 'Kriya Kayu'}]};
  } else if (path.endsWith('/products/p1')) {
    body = {'product': _product};
  } else if (path.endsWith('/products') || path.endsWith('/products/mine')) {
    body = {'products': [_product], 'pagination': {'total': 1, 'totalPages': 1}};
  } else if (path.endsWith('/artisans/a1') || path.endsWith('/artisans/mine')) {
    body = {'artisan': _artisan, 'products': [_product]};
  } else if (path.endsWith('/artisans')) {
    body = {'artisans': [_artisan]};
  } else if (path.contains('/reviews')) {
    body = {'reviews': [_review], 'avgRating': 4.8, 'totalReviews': 39, 'summary': {'avgRating': 4.8, 'reviewCount': 39, 'breakdown': {'5': 39}}, 'pagination': {'total': 1, 'totalPages': 1}};
  } else if (path.endsWith('/notifications')) {
    body = {'notifications': [{'id': 'n1', 'title': 'Notifikasi dengan judul panjang untuk pengguna', 'body': 'Informasi pesanan terbaru.', 'read': false, 'createdAt': '2026-12-03'}], 'unreadCount': 1};
  } else if (path.endsWith('/search')) {
    body = {'products': [_product], 'creators': [_artisan]};
  }
  return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  for (final size in [(360.0, 0.85), (360.0, 1.0), (411.0, 1.0), (360.0, 1.5)]) {
    for (final role in [null, Role.creator]) {
      testWidgets('screens ${size.$1} font ${size.$2} role $role', (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = Size(size.$1, 800);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = size.$2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final tokens = SharedPrefsTokenStorage();
        final d = AppDependencies(tokenStorage: tokens, api: ApiService(baseUrl: 'http://layout.test/api', tokenStorage: tokens, client: MockClient(_response)));
        final auth = _Auth(d, role);
        final config = AppConfigViewModel(categories: CategoryRepository(d.api), settings: SettingsRepository(d.api));
        final notifications = NotificationsViewModel(repository: NotificationRepositoryImpl(d.api));
        await tester.pumpWidget(MultiProvider(providers: [
          ChangeNotifierProvider<AuthViewModel>.value(value: auth),
          ChangeNotifierProvider.value(value: config),
          ChangeNotifierProvider<CartRepository>.value(value: d.cart),
          ChangeNotifierProvider.value(value: notifications),
        ], child: SesuatuApp(dependencies: d)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Beranda');
        final router = tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig! as GoRouter;
        final routes = ['/', '/katalog', '/kreator', '/kreator/a1', '/produk/p1', '/produk/p1/ulasan', '/akun', '/panduan', '/tentang', '/pencarian',
          if (role == null) ...['/login', '/register', '/lupa-password', '/daftar-kreator'],
          if (role != null) ...['/notifikasi', '/keranjang', '/akun/pesanan', '/akun/ulasan', '/akun/pengajuan', '/akun/pengaturan', '/dashboard-kreator', '/dashboard-kreator/my-products', '/dashboard-kreator/my-stories', '/dashboard-kreator/product-form', '/dashboard-kreator/product-form?id=p1', '/dashboard-kreator/story-form?productId=p1', '/dashboard-kreator/profil-toko', '/dashboard-kreator/laporan', '/reservasi/p1'],
        ];
        for (final route in routes) {
          router.go(route);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: route);
          // Render konten di bawah lipatan layar juga.
          final scrolls = find.byType(Scrollable).hitTestable();
          if (scrolls.evaluate().isNotEmpty) {
            await tester.drag(scrolls.first, const Offset(0, -500));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$route setelah scroll');
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        router.dispose();
        auth.dispose();
        config.dispose();
        notifications.dispose();
        d.cart.dispose();
      });
    }
  }
}
