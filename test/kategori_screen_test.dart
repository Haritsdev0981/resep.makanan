import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:submission_dicoding/data/data_resep.dart';
import 'package:submission_dicoding/screens/home_screen.dart';
import 'package:submission_dicoding/screens/kategori_screen.dart';
import 'package:submission_dicoding/utils/konstanta.dart';
import 'package:submission_dicoding/widgets/kartu_resep.dart';

void main() {
  setUp(() {
    DataResep.reset();
  });

  group('KategoriScreen & Adaptive Layout Tests (ISSUE-08)', () {
    testWidgets('Menerima Map<String, List<Resep>> dan menyaring via chip kategori',
        (WidgetTester tester) async {
      final petaResep = DataResep.perKategori(DataResep.daftar);

      await tester.pumpWidget(
        MaterialApp(
          theme: temaAplikasi(),
          home: KategoriScreen(data: petaResep),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kategori Masakan'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(KartuResep), findsWidgets);

      // Pilih chip Seafood
      await tester.tap(find.widgetWithText(ChoiceChip, 'Seafood'));
      await tester.pumpAndSettle();

      expect(find.text('Kategori Seafood'), findsOneWidget);
      expect(find.text('Udang Saus Padang'), findsOneWidget);
      expect(find.text('Sate Kambing'), findsNothing);
    });

    testWidgets('LayoutBuilder mengatur 1, 2, dan 3 kolom sesuai lebar layar',
        (WidgetTester tester) async {
      final petaResep = DataResep.perKategori(DataResep.daftar);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      // 1. Layar ponsel sempit (< 600px) -> 1 kolom
      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        MaterialApp(home: KategoriScreen(data: petaResep)),
      );
      await tester.pumpAndSettle();

      var grid = tester.widget<GridView>(find.byType(GridView));
      var delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 1);

      // 2. Layar tablet/sedang (600px - 899px) -> 2 kolom
      tester.view.physicalSize = const Size(700, 1000);
      await tester.pumpAndSettle();

      grid = tester.widget<GridView>(find.byType(GridView));
      delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);

      // 3. Layar lebar (>= 900px) -> 3 kolom
      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();

      grid = tester.widget<GridView>(find.byType(GridView));
      delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
    });

    testWidgets('BottomSheet filter di KategoriScreen memilih kategori',
        (WidgetTester tester) async {
      final petaResep = DataResep.perKategori(DataResep.daftar);

      await tester.pumpWidget(
        MaterialApp(home: KategoriScreen(data: petaResep)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);

      final minumanTile = find.widgetWithText(ListTile, 'Minuman');
      await tester.ensureVisible(minumanTile);
      await tester.tap(minumanTile);
      await tester.pumpAndSettle();

      expect(find.text('Kategori Minuman'), findsOneWidget);
      expect(find.text('Es Teh Lemon'), findsOneWidget);
    });

    testWidgets('BottomSheet filter di HomeScreen memilih kategori',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: temaAplikasi(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);

      await tester.tap(find.widgetWithText(ListTile, 'Seafood'));
      await tester.pumpAndSettle();

      expect(find.text('Udang Saus Padang'), findsWidgets);
      expect(find.text('Sate Kambing'), findsNothing);
    });

    testWidgets('KategoriScreen bebas overflow di mode landscape (844x390)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: KategoriScreen(data: DataResep.perKategori(DataResep.daftar)),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
