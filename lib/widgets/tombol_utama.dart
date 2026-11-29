import 'package:flutter/material.dart';

import '../utils/konstanta.dart';

/// Tombol aksi utama yang konsisten di seluruh aplikasi.
///
/// Mendukung ikon opsional, pengaturan lebar penuh atau sesuai konten,
/// kustomisasi warna, serta status nonaktif (disable).
class TombolUtama extends StatelessWidget {
  const TombolUtama({
    super.key,
    required this.label,
    required this.onPressed,
    this.ikon,
    this.lebarPenuh = true,
    this.aktif = true,
    this.warnaLatar,
    this.warnaTeks,
    this.padding,
  });

  /// Teks label tombol.
  final String label;

  /// Aksi saat tombol ditekan. Jika bernilai null atau [aktif] false, tombol nonaktif.
  final VoidCallback? onPressed;

  /// Ikon opsional di sisi kiri label.
  final IconData? ikon;

  /// Menentukan apakah tombol melebar penuh sesuai induknya.
  final bool lebarPenuh;

  /// Menentukan apakah tombol dapat ditekan atau dalam status nonaktif.
  final bool aktif;

  /// Warna latar tombol opsional (default: [WarnaAplikasi.primer]).
  final Color? warnaLatar;

  /// Warna teks dan ikon tombol opsional (default: [Colors.white]).
  final Color? warnaTeks;

  /// Padding internal opsional untuk tombol.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final aksiEfektif = aktif ? onPressed : null;
    final gaya = ElevatedButton.styleFrom(
      backgroundColor: warnaLatar ?? WarnaAplikasi.primer,
      foregroundColor: warnaTeks ?? Colors.white,
      disabledBackgroundColor: WarnaAplikasi.batas,
      disabledForegroundColor: WarnaAplikasi.teksSekunder,
      padding: padding,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );

    final Widget tombol = ikon != null
        ? ElevatedButton.icon(
            onPressed: aksiEfektif,
            style: gaya,
            icon: Icon(ikon, size: 18),
            label: Text(label),
          )
        : ElevatedButton(
            onPressed: aksiEfektif,
            style: gaya,
            child: Text(label),
          );

    if (lebarPenuh) {
      return SizedBox(
        width: double.infinity,
        child: tombol,
      );
    }

    return tombol;
  }
}

/// Header judul bagian yang elegan dengan opsi tombol aksi "Lihat Semua"
/// atau teks keterangan tambahan di sisi kanan.
class JudulBagian extends StatelessWidget {
  const JudulBagian({
    super.key,
    required this.judul,
    this.subjudul,
    this.teksAksi = 'Lihat Semua',
    this.onAksi,
  });

  /// Teks judul bagian utama.
  final String judul;

  /// Teks keterangan opsional di sisi kanan saat [onAksi] tidak dipakai.
  final String? subjudul;

  /// Label tombol aksi di sisi kanan (default: 'Lihat Semua').
  final String teksAksi;

  /// Callback opsional ketika tombol aksi ditekan.
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: WarnaAplikasi.primer,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: WarnaAplikasi.teksUtama,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (onAksi != null)
          TextButton(
            onPressed: onAksi,
            child: Text(teksAksi),
          )
        else if (subjudul != null)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              subjudul!,
              style: const TextStyle(
                fontSize: 12,
                color: WarnaAplikasi.teksSekunder,
              ),
            ),
          ),
      ],
    );
  }
}
