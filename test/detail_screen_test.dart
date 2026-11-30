import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:submission_dicoding/data/data_resep.dart';
import 'package:submission_dicoding/screens/detail_screen.dart';
import 'package:submission_dicoding/screens/home_screen.dart';
import 'package:submission_dicoding/utils/konstanta.dart';

void main() {
  setUp(() {
    DataResep.reset();
  });

  group('DetailScreen Tests (ISSUE-07)', () {
    testWidgets('Menampilkan data resep, bahan, langkah, dan toggle favorit',
        (WidgetTester tester) async {
      final resep = DataResep.daftar.first;

      await tester.pumpWidget(
        MaterialApp(
          home: DetailScreen(data: resep),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(resep.nama), findsOneWidget);
      expect(find.text(resep.kategori), findsOneWidget);
      expect(find.text('${resep.durasiMenit} mnt'), findsOneWidget);
      expect(find.text('${resep.porsi} porsi'), findsOneWidget);
      expect(find.text('Bahan-Bahan'), findsOneWidget);
      expect(find.text('Langkah Memasak'), findsOneWidget);
      expect(find.byType(ListView), findsNWidgets(2));
      expect(find.text(resep.bahan.first), findsOneWidget);
      expect(find.text(resep.langkah.first), findsOneWidget);

      // Toggle favorit di AppBar
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(resep.favorit, isTrue);
    });

    testWidgets('Tombol Mulai Masak berubah menjadi Sedang Dimasak',
        (WidgetTester tester) async {
      final resep = DataResep.daftar.first;

      await tester.pumpWidget(
        MaterialApp(
          home: DetailScreen(data: resep),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mulai Masak'), findsOneWidget);
      expect(find.text('Sedang Dimasak'), findsNothing);

      await tester.tap(find.text('Mulai Masak'));
      await tester.pumpAndSettle();

      expect(find.text('Sedang Dimasak'), findsOneWidget);
      expect(find.text('Mulai Masak'), findsNothing);
    });

    testWidgets('Tab Bahan dan Langkah menyaring bagian yang ditampilkan',
        (WidgetTester tester) async {
      final resep = DataResep.daftar.first;

      await tester.pumpWidget(
        MaterialApp(
          home: DetailScreen(data: resep),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bahan (${resep.jumlahBahan})'));
      await tester.pumpAndSettle();
      expect(find.text('Bahan-Bahan'), findsOneWidget);
      expect(find.text('Langkah Memasak'), findsNothing);

      await tester.tap(find.text('Langkah (${resep.jumlahLangkah})'));
      await tester.pumpAndSettle();
      expect(find.text('Bahan-Bahan'), findsNothing);
      expect(find.text('Langkah Memasak'), findsOneWidget);
    });

    testWidgets(
        'Alur hapus dari HomeScreen ke DetailScreen memunculkan AlertDialog dan SnackBar BATAL undo',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: temaAplikasi(),
          home: const HomeScreen(),
          routes: {
            Rute.detail: (context) => DetailScreen(
                  data: ModalRoute.of(context)?.settings.arguments,
                ),
          },
        ),
      );
      await tester.pumpAndSettle();

      final resepPertama = DataResep.daftar.first;
      expect(find.text(resepPertama.nama), findsWidgets);

      // Navigasi ke DetailScreen via tap pada KartuResep
      final kartuPertama = find.text(resepPertama.nama).first;
      await tester.ensureVisible(kartuPertama);
      await tester.tap(kartuPertama);
      await tester.pumpAndSettle();

      expect(find.byType(DetailScreen), findsOneWidget);

      // Tekan ikon hapus di AppBar
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Verifikasi AlertDialog muncul dengan teks yang sesuai
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Hapus Resep?'), findsOneWidget);
      expect(
        find.text('${resepPertama.nama} akan dihapus dari daftar resep.'),
        findsOneWidget,
      );

      // Uji tombol Batal menutup dialog tanpa menghapus
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(DetailScreen), findsOneWidget);

      // Buka dialog lagi dan pilih Hapus
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      // Kembali ke HomeScreen, resep terhapus, SnackBar BATAL muncul
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(resepPertama.nama), findsNothing);
      expect(find.text('${resepPertama.nama} berhasil dihapus'), findsOneWidget);
      expect(find.text('BATAL'), findsOneWidget);

      // Tekan BATAL untuk mengembalikan resep (undo delete)
      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();

      expect(find.text(resepPertama.nama), findsWidgets);
    });

    testWidgets('DetailScreen bebas overflow di mode landscape (844x390)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DetailScreen(data: DataResep.daftar.first),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
