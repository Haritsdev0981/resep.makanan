import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:submission_dicoding/data/data_resep.dart';
import 'package:submission_dicoding/screens/detail_screen.dart';
import 'package:submission_dicoding/screens/form_screen.dart';
import 'package:submission_dicoding/screens/home_screen.dart';
import 'package:submission_dicoding/screens/kategori_screen.dart';
import 'package:submission_dicoding/screens/login_screen.dart';
import 'package:submission_dicoding/screens/splash_screen.dart';
import 'package:submission_dicoding/utils/konstanta.dart';

void main() {
  setUp(() {
    DataResep.reset();
  });

  /// Helper untuk menguji rendering layar pada ukuran layar tertentu
  /// dan memverifikasi tidak adanya exception layout overflow.
  Future<void> testScreenSize(
    WidgetTester tester, {
    required Widget widget,
    required Size size,
    required String description,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: widget,
        routes: {
          Rute.login: (_) => const Scaffold(body: Text('Login Screen Mock')),
        },
      ),
    );
    await tester.pump();

    // Memastikan tidak ada exception overflow / RenderFlex overflowed
    expect(tester.takeException(), isNull,
        reason: 'Terjadi exception saat render $description pada ukuran $size');
  }

  group('Pencegahan Overflow pada Layar Landscape & Tablet (ISSUE-09)', () {
    // Ukuran Landscape ponsel modern (844 x 390 px)
    const landscapePhone = Size(844, 390);
    // Ukuran Tablet / Desktop sempit (800 x 1280 px)
    const tabletPortrait = Size(800, 1280);
    // Ukuran Tablet Landscape (1280 x 800 px)
    const tabletLandscape = Size(1280, 800);
    // Ukuran Ponsel Sempit (320 x 568 px - iPhone SE 1st Gen)
    const narrowPhone = Size(320, 568);

    final resepUji = DataResep.daftar.first;

    testWidgets('SplashScreen bebas overflow pada orientasi landscape',
        (tester) async {
      await testScreenSize(
        tester,
        widget: const SplashScreen(),
        size: landscapePhone,
        description: 'SplashScreen Landscape',
      );
      expect(find.byType(SplashScreen), findsOneWidget);
    });

    testWidgets('LoginScreen bebas overflow pada landscape & tablet',
        (tester) async {
      await testScreenSize(
        tester,
        widget: const LoginScreen(),
        size: landscapePhone,
        description: 'LoginScreen Landscape',
      );
      expect(find.byType(LoginScreen), findsOneWidget);

      await testScreenSize(
        tester,
        widget: const LoginScreen(),
        size: tabletPortrait,
        description: 'LoginScreen Tablet',
      );
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('HomeScreen bebas overflow pada landscape dan tablet',
        (tester) async {
      await testScreenSize(
        tester,
        widget: const HomeScreen(username: 'ares'),
        size: landscapePhone,
        description: 'HomeScreen Landscape',
      );
      expect(find.byType(HomeScreen), findsOneWidget);

      await testScreenSize(
        tester,
        widget: const HomeScreen(username: 'ares'),
        size: tabletPortrait,
        description: 'HomeScreen Tablet',
      );
      expect(find.byType(HomeScreen), findsOneWidget);

      await testScreenSize(
        tester,
        widget: const HomeScreen(username: 'ares'),
        size: narrowPhone,
        description: 'HomeScreen Ponsel Sempit',
      );
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('DetailScreen bebas overflow pada landscape dan tablet',
        (tester) async {
      await testScreenSize(
        tester,
        widget: DetailScreen(data: resepUji),
        size: landscapePhone,
        description: 'DetailScreen Landscape',
      );
      expect(find.byType(DetailScreen), findsOneWidget);

      await testScreenSize(
        tester,
        widget: DetailScreen(data: resepUji),
        size: tabletPortrait,
        description: 'DetailScreen Tablet',
      );
      expect(find.byType(DetailScreen), findsOneWidget);
    });

    testWidgets('FormScreen bebas overflow saat scroll & landscape',
        (tester) async {
      await testScreenSize(
        tester,
        widget: const FormScreen(),
        size: landscapePhone,
        description: 'FormScreen Landscape',
      );
      expect(find.byType(FormScreen), findsOneWidget);

      await testScreenSize(
        tester,
        widget: const FormScreen(),
        size: tabletPortrait,
        description: 'FormScreen Tablet',
      );
      expect(find.byType(FormScreen), findsOneWidget);
    });

    testWidgets('KategoriScreen bebas overflow pada landscape dan multi-kolom',
        (tester) async {
      final mapKategori = DataResep.perKategori(DataResep.daftar);

      await testScreenSize(
        tester,
        widget: KategoriScreen(data: mapKategori),
        size: landscapePhone,
        description: 'KategoriScreen Landscape',
      );
      expect(find.byType(KategoriScreen), findsOneWidget);

      await testScreenSize(
        tester,
        widget: KategoriScreen(data: mapKategori),
        size: tabletLandscape,
        description: 'KategoriScreen Tablet Landscape',
      );
      expect(find.byType(KategoriScreen), findsOneWidget);
    });
  });
}
