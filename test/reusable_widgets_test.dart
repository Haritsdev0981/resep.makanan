import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:submission_dicoding/models/resep.dart';
import 'package:submission_dicoding/widgets/kartu_resep.dart';
import 'package:submission_dicoding/widgets/tombol_utama.dart';

void main() {
  Resep buatResepContoh({bool favorit = false}) {
    return Resep(
      id: 'test_1',
      nama: 'Rendang Daging Padang',
      kategori: 'Tradisional',
      deskripsi: 'Daging sapi dimasak dengan santan dan rempah pilihan',
      gambar: 'assets/IMG/sate.png',
      durasiMenit: 120,
      porsi: 6,
      tingkatKesulitan: 'Sulit',
      bahan: const ['500 gr daging sapi', '500 ml santan'],
      langkah: const ['Tumis bumbu', 'Masak hingga mengental'],
      favorit: favorit,
    );
  }

  group('KartuResep Widget Tests (ISSUE-04)', () {
    testWidgets('Menampilkan informasi resep, badge kategori, durasi, dan Stack',
        (WidgetTester tester) async {
      final resep = buatResepContoh();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                height: 260,
                child: KartuResep(
                  resep: resep,
                  onTap: () {},
                  onToggleFavorit: () {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Stack), findsAtLeastNWidgets(1));
      expect(find.text('Rendang Daging Padang'), findsOneWidget);
      expect(find.text('Tradisional'), findsOneWidget);
      expect(find.text('120 mnt'), findsOneWidget);
      expect(find.text('6 porsi'), findsOneWidget);
      expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('Menampilkan ikon favorit penuh dan memicu callback onTap & onToggleFavorit',
        (WidgetTester tester) async {
      final resep = buatResepContoh(favorit: true);
      var tapped = false;
      var toggledFavorit = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                height: 260,
                child: KartuResep(
                  resep: resep,
                  onTap: () => tapped = true,
                  onToggleFavorit: () => toggledFavorit = true,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pump();
      expect(toggledFavorit, isTrue);
      expect(tapped, isFalse);

      await tester.tap(find.text('Rendang Daging Padang'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  group('TombolUtama & JudulBagian Widget Tests (ISSUE-04)', () {
    testWidgets('TombolUtama aktif memicu onPressed dan menampilkan ikon opsional',
        (WidgetTester tester) async {
      var ditekan = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TombolUtama(
              label: 'Simpan Resep',
              ikon: Icons.save_outlined,
              onPressed: () => ditekan = true,
            ),
          ),
        ),
      );

      expect(find.widgetWithText(ElevatedButton, 'Simpan Resep'), findsOneWidget);
      expect(find.byIcon(Icons.save_outlined), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Resep'));
      await tester.pump();
      expect(ditekan, isTrue);
    });

    testWidgets('TombolUtama dalam state disable tidak memicu onPressed',
        (WidgetTester tester) async {
      var ditekan = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TombolUtama(
              label: 'Kirim',
              aktif: false,
              onPressed: () => ditekan = true,
            ),
          ),
        ),
      );

      final tombol = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Kirim'),
      );
      expect(tombol.onPressed, isNull);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim'));
      await tester.pump();
      expect(ditekan, isFalse);
    });

    testWidgets('JudulBagian menampilkan judul, subjudul, dan tombol Lihat Semua',
        (WidgetTester tester) async {
      var lihatSemuaDitekan = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const JudulBagian(
                  judul: 'Rekomendasi Populer',
                  subjudul: '9 masakan',
                ),
                JudulBagian(
                  judul: 'Jelajahi Semua Resep',
                  onAksi: () => lihatSemuaDitekan = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Rekomendasi Populer'), findsOneWidget);
      expect(find.text('9 masakan'), findsOneWidget);
      expect(find.text('Jelajahi Semua Resep'), findsOneWidget);
      expect(find.text('Lihat Semua'), findsOneWidget);

      await tester.tap(find.text('Lihat Semua'));
      await tester.pump();
      expect(lihatSemuaDitekan, isTrue);
    });
  });
}
