import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sesuatu_darikota_malang/core/di/app_dependencies.dart';
import 'package:sesuatu_darikota_malang/data/models/user_model.dart';
import 'package:sesuatu_darikota_malang/data/repositories/auth_repository.dart';
import 'package:sesuatu_darikota_malang/data/services/session_store.dart';
import 'package:sesuatu_darikota_malang/features/auth/viewmodel/auth_view_model.dart';
import 'package:sesuatu_darikota_malang/features/home/view/widgets/become_creator_cta_banner.dart';

class _Auth extends AuthViewModel {
  _Auth(AppDependencies d, this.role)
      : super(
            repository: AuthRepository(d.api, d.tokenStorage, SessionStore()));
  final Role? role;
  @override
  bool get isAuthenticated => role != null;
  @override
  bool get isBuyer => role == Role.buyer;
}

void main() {
  for (final role in [null, Role.buyer, Role.creator]) {
    testWidgets('creator CTA visibility and navigation $role', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = _Auth(AppDependencies(), role);
      addTearDown(auth.dispose);
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(
                body: MediaQuery(
                    data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
                    child: BecomeCreatorCtaBanner()))),
        GoRoute(
            path: '/daftar-kreator',
            builder: (_, __) =>
                const Scaffold(body: Text('Tujuan pendaftaran'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ChangeNotifierProvider<AuthViewModel>.value(
          value: auth, child: MaterialApp.router(routerConfig: router)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (role == Role.creator) {
        expect(find.byType(TextButton), findsNothing);
      } else {
        expect(tester.getSize(find.byType(TextButton)).height,
            greaterThanOrEqualTo(44));
        await tester.tap(find.text('Daftar jadi kreator'));
        await tester.pumpAndSettle();
        expect(find.text('Tujuan pendaftaran'), findsOneWidget);
      }
    });
  }
}
