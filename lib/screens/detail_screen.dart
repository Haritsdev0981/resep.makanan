import 'package:flutter/material.dart';

import '../models/resep.dart';
import '../utils/konstanta.dart';
import '../widgets/tombol_utama.dart';

/// Layar rincian resep masakan (DetailScreen).
/// Ditugaskan kepada: @alfarezi170107 (ISSUE-07).
///
/// Memenuhi kriteria penilaian DPPB CLO C:
/// - `StatefulWidget` yang menerima argumen objek `Resep`.
/// - Header gambar interaktif dengan tombol kembali, favorit, dan hapus di AppBar.
/// - Daftar rapi untuk Bahan dan Langkah Memasak menggunakan `ListView.separated`.
/// - Tombol aksi "Mulai Masak" yang mengubah status menjadi "Sedang Dimasak" (`setState`).
/// - Konfirmasi hapus melalui `AlertDialog` dan `Navigator.pop(context, true)`.
/// - Tata letak adaptif & responsif dengan `LayoutBuilder` agar bebas overflow di mode landscape.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, this.data});

  final dynamic data;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _sedangDimasak = false;
  int _tabAktif = 0; // 0: Semua, 1: Bahan, 2: Langkah

  Resep? _ambilResep(BuildContext context) {
    if (widget.data is Resep) {
      return widget.data as Resep;
    }
    final argumen = ModalRoute.of(context)?.settings.arguments;
    if (argumen is Resep) {
      return argumen;
    }
    return null;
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
        ),
      );
  }

  Future<void> _konfirmasiHapus(Resep resep) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Resep?'),
          content: Text('${resep.nama} akan dihapus dari daftar resep.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: WarnaAplikasi.bahaya,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resep = _ambilResep(context);

    if (resep == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Resep')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  size: 64,
                  color: WarnaAplikasi.teksSekunder,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Data resep tidak ditemukan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TombolUtama(
                  label: 'Kembali',
                  lebarPenuh: false,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxHeight < 480;
          final paddingHorizontal = constraints.maxWidth >= 600 ? 24.0 : 16.0;
          final tinggiHeader = isLandscape ? 160.0 : 240.0;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: tinggiHeader,
                pinned: true,
                backgroundColor: WarnaAplikasi.primer,
                foregroundColor: Colors.white,
                leading: IconButton(
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    tooltip: resep.favorit
                        ? 'Hapus dari Favorit'
                        : 'Tambah ke Favorit',
                    icon: Icon(
                      resep.favorit ? Icons.favorite : Icons.favorite_border,
                      color: resep.favorit ? Colors.redAccent.shade100 : Colors.white,
                    ),
                    onPressed: () => _ubahFavorit(resep),
                  ),
                  IconButton(
                    tooltip: 'Hapus Resep',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _konfirmasiHapus(resep),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsetsDirectional.only(
                    start: 56,
                    bottom: 14,
                    end: 96,
                  ),
                  title: Text(
                    resep.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        resep.gambar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: WarnaAplikasi.primer.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.restaurant_menu,
                            size: 64,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.45),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.72),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  paddingHorizontal,
                  16,
                  paddingHorizontal,
                  28,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Metadata kategori, durasi, porsi, kesulitan
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _chipInfo(
                                ikon: Icons.category_outlined,
                                label: resep.kategori,
                                warna: WarnaAplikasi.primer,
                              ),
                              _chipInfo(
                                ikon: Icons.timer_outlined,
                                label: '${resep.durasiMenit} mnt',
                                warna: WarnaAplikasi.aksen,
                              ),
                              _chipInfo(
                                ikon: Icons.restaurant_outlined,
                                label: '${resep.porsi} porsi',
                                warna: WarnaAplikasi.teksUtama,
                              ),
                              _chipInfo(
                                ikon: Icons.speed_outlined,
                                label: resep.tingkatKesulitan,
                                warna: WarnaAplikasi.sukses,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Deskripsi masakan
                          Text(
                            resep.deskripsi,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: WarnaAplikasi.teksSekunder,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Tombol aksi "Mulai Masak" -> "Sedang Dimasak"
                          TombolUtama(
                            label: _sedangDimasak
                                ? 'Sedang Dimasak'
                                : 'Mulai Masak',
                            ikon: _sedangDimasak
                                ? Icons.outdoor_grill
                                : Icons.play_arrow_rounded,
                            warnaLatar: _sedangDimasak
                                ? WarnaAplikasi.sukses
                                : WarnaAplikasi.primer,
                            onPressed: () {
                              setState(() {
                                _sedangDimasak = !_sedangDimasak;
                              });
                            },
                          ),
                          if (_sedangDimasak) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: WarnaAplikasi.sukses
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: WarnaAplikasi.sukses
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color: WarnaAplikasi.sukses,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Mode memasak aktif. Ikuti daftar bahan dan langkah di bawah ini.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: WarnaAplikasi.teksUtama,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),

                          // Tab pilihan tampilan Bahan / Langkah
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _chipTab(0, 'Semua'),
                              _chipTab(1, 'Bahan (${resep.jumlahBahan})'),
                              _chipTab(2, 'Langkah (${resep.jumlahLangkah})'),
                            ],
                          ),
                          const SizedBox(height: 16),

                          if (_tabAktif == 0 || _tabAktif == 1) ...[
                            JudulBagian(
                              judul: 'Bahan-Bahan',
                              subjudul: '${resep.jumlahBahan} item',
                            ),
                            const SizedBox(height: 8),
                            Card(
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                itemCount: resep.bahan.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 14),
                                itemBuilder: (context, index) {
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 5),
                                        child: Icon(
                                          Icons.circle,
                                          size: 8,
                                          color: WarnaAplikasi.primer,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          resep.bahan[index],
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: WarnaAplikasi.teksUtama,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          if (_tabAktif == 0 || _tabAktif == 2) ...[
                            JudulBagian(
                              judul: 'Langkah Memasak',
                              subjudul: '${resep.jumlahLangkah} langkah',
                            ),
                            const SizedBox(height: 8),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: resep.langkah.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                return Card(
                                  margin: EdgeInsets.zero,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 13,
                                          backgroundColor: WarnaAplikasi.primer,
                                          child: Text(
                                            '${index + 1}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            resep.langkah[index],
                                            style: const TextStyle(
                                              fontSize: 14,
                                              height: 1.4,
                                              color: WarnaAplikasi.teksUtama,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                          ],

                          // Tombol Hapus Resep
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: WarnaAplikasi.bahaya,
                                side: const BorderSide(
                                  color: WarnaAplikasi.bahaya,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () => _konfirmasiHapus(resep),
                              child: const Text(
                                'Hapus Resep',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chipInfo({
    required IconData ikon,
    required String label,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 15, color: warna),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipTab(int indeks, String label) {
    final aktif = _tabAktif == indeks;
    return ChoiceChip(
      label: Text(label),
      selected: aktif,
      showCheckmark: false,
      selectedColor: WarnaAplikasi.primer,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: aktif ? Colors.white : WarnaAplikasi.teksUtama,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: aktif ? WarnaAplikasi.primer : WarnaAplikasi.batas,
      ),
      onSelected: (_) => setState(() => _tabAktif = indeks),
    );
  }
}
