import 'package:flutter/material.dart';

import '../models/resep.dart';
import '../utils/konstanta.dart';

/// Kartu resep masakan yang dapat digunakan ulang di berbagai layar.
///
/// Memenuhi kriteria penilaian DPPB CLO C:
/// - `StatelessWidget` buatan sendiri yang dipakai ulang di `HomeScreen` dan `KategoriScreen`.
/// - Menggunakan `Stack` untuk menumpuk gambar resep, badge kategori, dan ikon tombol favorit.
/// - Menggunakan `Expanded` untuk menjaga proporsi tata letak dan mencegah overflow.
class KartuResep extends StatelessWidget {
  const KartuResep({
    super.key,
    required this.resep,
    required this.onTap,
    required this.onToggleFavorit,
  });

  /// Objek resep masakan yang ditampilkan.
  final Resep resep;

  /// Callback ketika kartu ditekan untuk membuka rincian resep.
  final VoidCallback onTap;

  /// Callback ketika ikon favorit di pojok kanan atas ditekan.
  final VoidCallback onToggleFavorit;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    resep.gambar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: WarnaAplikasi.primer.withValues(alpha: 0.1),
                      child: const Icon(
                        Icons.restaurant,
                        size: 40,
                        color: WarnaAplikasi.primer,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        resep.kategori,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onToggleFavorit,
                        child: Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Icon(
                            resep.favorit
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 18,
                            color: resep.favorit
                                ? WarnaAplikasi.primer
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          resep.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: WarnaAplikasi.teksUtama,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          resep.deskripsi,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: WarnaAplikasi.teksSekunder,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: WarnaAplikasi.aksen,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${resep.durasiMenit} mnt',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: WarnaAplikasi.teksSekunder,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.restaurant_outlined,
                          size: 14,
                          color: WarnaAplikasi.aksen,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${resep.porsi} porsi',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: WarnaAplikasi.teksSekunder,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
