import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:submission_dicoding/data/data_resep.dart';
import 'package:submission_dicoding/main.dart';
import 'package:submission_dicoding/screens/home_screen.dart';
import 'package:submission_dicoding/screens/login_screen.dart';
import 'package:submission_dicoding/utils/konstanta.dart';

void main() {
  setUp(() {
    DataResep.reset();
  });

  group('Named Routes & Setup Architecture Test', () {
    testWidgets('Aplikasi boots ke SplashScreen pada rute awal default',
        (WidgetTester tester) async {
      await tester.pumpWidget(const AplikasiResep());

      expect(find.text('Resep Masakan Nusantara'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Aplikasi dapat dibuka langsung ke rute login',
        (WidgetTester tester) async {
      await tester.pumpWidget(const AplikasiResep(ruteAwal: Rute.login));

      expect(find.text('Resep Masakan'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
    });

    testWidgets(
        'Aplikasi dapat dibuka langsung ke rute home dengan argument username',
        (WidgetTester tester) async {
      await tester.pumpWidget(const AplikasiResep(ruteAwal: Rute.home));
      await tester.pumpAndSettle();

      expect(find.text('Halo, ares 👋'), findsOneWidget);
      expect(find.text('Tambah Resep'), findsOneWidget);
    });

    test('Konstanta rute terdefinisi dengan benar', () {
      expect(Rute.splash, '/');
      expect(Rute.login, '/login');
      expect(Rute.home, '/home');
      expect(Rute.detail, '/detail');
      expect(Rute.form, '/form');
      expect(Rute.kategori, '/kategori');
    });

    test('Kredensial akun demo terdefinisi', () {
      expect(AkunDemo.username, 'ares');
      expect(AkunDemo.password, 'ares123');
    });

    test('Warna tema aplikasi terdefinisi', () {
      expect(WarnaAplikasi.primer, const Color(0xFFD35400));
      expect(WarnaAplikasi.aksen, const Color(0xFFF39C12));
    });
  });

  group('End-to-End Workflow & User Flow Tests (ISSUE-09)', () {
    testWidgets(
        'Alur lengkap: Login Screen -> Input Kredensial -> Masuk ke Home Screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const AplikasiResep(ruteAwal: Rute.login));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), AkunDemo.username);
      await tester.enterText(textFields.at(1), AkunDemo.password);

      // Tekan tombol Masuk
      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pumpAndSettle();

      // Memastikan berhasil masuk ke HomeScreen
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Halo, ${AkunDemo.username} 👋'), findsOneWidget);
    });

    testWidgets(
        'Alur Pencarian Resep: Mengetik di kolom pencarian menyaring state list secara dinamis',
        (WidgetTester tester) async {
      await tester.pumpWidget(const AplikasiResep(ruteAwal: Rute.home));
      await tester.pumpAndSettle();

      // Verifikasi seluruh resep awal muncul
      expect(find.text('Sate Kambing'), findsOneWidget);
      expect(find.text('Soto Betawi'), findsOneWidget);

      // Ketik kata kunci pada TextField pencarian
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'soto');
      await tester.pumpAndSettle();

      // Resep yang cocok tetap ada, yang tidak cocok terfilter
      expect(find.text('Soto Betawi'), findsOneWidget);
      expect(find.text('Sate Kambing'), findsNothing);

      // Bersihkan pencarian menggunakan tombol close
      final clearButton = find.byIcon(Icons.close);
      expect(clearButton, findsOneWidget);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // Semua resep kembali muncul
      expect(find.text('Sate Kambing'), findsOneWidget);
      expect(find.text('Soto Betawi'), findsOneWidget);
    });
  });
}
