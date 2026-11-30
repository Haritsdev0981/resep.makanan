import 'package:flutter/material.dart';

import '../data/data_resep.dart';
import '../models/resep.dart';
import '../utils/konstanta.dart';
import '../widgets/kartu_resep.dart';
import '../widgets/tombol_utama.dart';

/// Layar katalog kategori masakan (KategoriScreen).
/// Ditugaskan kepada: @alfarezi170107 (ISSUE-08).
///
/// Memenuhi kriteria penilaian DPPB CLO C:
/// - `StatefulWidget` yang menerima argumen non-linear `Map<String, List<Resep>>`.
/// - Chip filter kategori horizontal dan `showModalBottomSheet` filter cepat.
/// - `GridView.builder` vertikal dengan widget reusable `KartuResep`.
/// - Adaptive layout menggunakan `LayoutBuilder`:
///   * < 600px: 1 kolom
///   * 600px – 899px: 2 kolom
///   * >= 900px: 3 kolom
/// - Bebas RenderFlex overflow pada mode landscape dan tablet.
class KategoriScreen extends StatefulWidget {
  const KategoriScreen({super.key, this.data});

  final dynamic data;

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  late Map<String, List<Resep>> _petaResep;
  bool _sudahInisialisasi = false;
  String _kategoriAktif = 'Semua';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahInisialisasi) return;

    final argumen = widget.data ?? ModalRoute.of(context)?.settings.arguments;
    final Map<String, List<Resep>> sumber = argumen is Map<String, List<Resep>>
        ? argumen
        : DataResep.perKategori(DataResep.semua());

    _petaResep = {
      for (final entri in sumber.entries)
        entri.key: List<Resep>.from(entri.value),
    };
    _sudahInisialisasi = true;
  }

  /// Daftar nama kategori yang tersedia pada peta non-linear.
  List<String> get _daftarKategori => ['Semua', ..._petaResep.keys];

  /// Menggabungkan seluruh resep dari peta non-linear menjadi list linear.
  List<Resep> _semuaResepDariMap() {
    return _petaResep.values.expand((daftar) => daftar).toList();
  }

  /// Mengambil daftar resep sesuai kategori yang sedang dipilih.
  List<Resep> get _resepTerpilih {
    if (_kategoriAktif == 'Semua') {
      return _semuaResepDariMap();
    }
    return _petaResep[_kategoriAktif] ?? const [];
  }

  void _ubahFavorit(Resep resep) {
    setState(() {
      resep.favorit = !resep.favorit;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            resep.favorit
                ? '${resep.nama} ditambahkan ke favorit'
                : '${resep.nama} dihapus dari favorit',
          ),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'BATAL',
            textColor: WarnaAplikasi.aksen,
            onPressed: () {
              setState(() {
                resep.favorit = !resep.favorit;
              });
            },
          ),
        ),
      );
  }

  Future<void> _bukaDetail(Resep resep) async {
    final hasil = await Navigator.pushNamed(
      context,
      Rute.detail,
      arguments: resep,
    );

    if (hasil == true && mounted) {
      final daftarKategori = _petaResep[resep.kategori];
      final indeksLama = daftarKategori?.indexOf(resep) ?? -1;

      setState(() {
        daftarKategori?.remove(resep);
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${resep.nama} berhasil dihapus'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'BATAL',
              textColor: WarnaAplikasi.aksen,
              onPressed: () {
                setState(() {
                  final targetList = _petaResep.putIfAbsent(
                    resep.kategori,
                    () => <Resep>[],
                  );
                  final posisi = indeksLama >= 0 && indeksLama <= targetList.length
                      ? indeksLama
                      : targetList.length;
                  targetList.insert(posisi, resep);
                });
              },
            ),
          ),
        );
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> _bukaBottomSheetFilter() async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: _daftarKategori.map((kategori) {
              final aktif = kategori == _kategoriAktif;
              final jumlah = kategori == 'Semua'
                  ? _semuaResepDariMap().length
                  : (_petaResep[kategori]?.length ?? 0);
              return ListTile(
                title: Text(
                  kategori,
                  style: TextStyle(
                    fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
                    color: aktif ? WarnaAplikasi.primer : WarnaAplikasi.teksUtama,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$jumlah resep',
                      style: const TextStyle(
                        fontSize: 12,
                        color: WarnaAplikasi.teksSekunder,
                      ),
                    ),
                    if (aktif) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.check, color: WarnaAplikasi.primer),
                    ],
                  ],
                ),
                onTap: () => Navigator.pop(sheetContext, kategori),
              );
            }).toList(),
          ),
        );
      },
    );

    if (pilihan != null && mounted) {
      setState(() => _kategoriAktif = pilihan);
    }
  }

  int _hitungKolom(double lebar) {
    if (lebar >= 900) return 3;
    if (lebar >= 600) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final daftarTampil = _resepTerpilih;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori Masakan'),
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, _semuaResepDariMap()),
        ),
        actions: [
          IconButton(
            tooltip: 'Filter Kategori',
            icon: const Icon(Icons.tune),
            onPressed: _bukaBottomSheetFilter,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth;
          final jumlahKolom = _hitungKolom(lebar);
          final padding = lebar >= 600 ? 24.0 : 16.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(padding, 12, padding, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _daftarKategori.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final kategori = _daftarKategori[index];
                          final aktif = kategori == _kategoriAktif;

                          return ChoiceChip(
                            label: Text(kategori),
                            selected: aktif,
                            showCheckmark: false,
                            selectedColor: WarnaAplikasi.primer,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: aktif
                                  ? Colors.white
                                  : WarnaAplikasi.teksUtama,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: aktif
                                  ? WarnaAplikasi.primer
                                  : WarnaAplikasi.batas,
                            ),
                            onSelected: (_) =>
                                setState(() => _kategoriAktif = kategori),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    JudulBagian(
                      judul: _kategoriAktif == 'Semua'
                          ? 'Semua Kategori'
                          : 'Kategori $_kategoriAktif',
                      subjudul: '${daftarTampil.length} resep • $jumlahKolom kolom',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: daftarTampil.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.restaurant_menu,
                                size: 56,
                                color: Colors.black26,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada resep di kategori ini',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TombolUtama(
                                label: 'Tampilkan Semua',
                                ikon: Icons.refresh,
                                lebarPenuh: false,
                                onPressed: () =>
                                    setState(() => _kategoriAktif = 'Semua'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.fromLTRB(padding, 4, padding, 24),
                        itemCount: daftarTampil.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: jumlahKolom,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 250,
                        ),
                        itemBuilder: (context, index) {
                          final resep = daftarTampil[index];
                          return KartuResep(
                            resep: resep,
                            onTap: () => _bukaDetail(resep),
                            onToggleFavorit: () => _ubahFavorit(resep),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
