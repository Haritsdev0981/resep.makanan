# Rangkuman Audit Final Assessment 2 DPPB

**Project:** Aplikasi Resep Masakan Nusantara (`submission_dicoding`)  
**Mata Kuliah:** Desain dan Pemrograman Perangkat Bergerak (DPPB)  
**Tanggal Audit:** 1 Desember 2026  
**Branch Rilis:** `release/final-assessment-harits` → `develop` → `master`  

---

## 1. Ringkasan Status Kelengkapan & Penilaian

| Kategori Penilaian | Bobot | Status Kelengkapan | Skor Estimasi Rubrik (1-4) |
| :--- | :---: | :--- | :---: |
| **Widget Dasar (Stateless & Stateful)** | 8% | **Terpenuhi Lengkap** | 4 / 4 (Sangat Baik) |
| **Layout & Adaptive Layout** | 8% | **Terpenuhi Lengkap** | 4 / 4 (Sangat Baik) |
| **Navigasi & Passing Data** | 8% | **Terpenuhi Lengkap** | 4 / 4 (Sangat Baik) |
| **Alert & Pemberitahuan** | 6% | **Terpenuhi Lengkap** | 4 / 4 (Sangat Baik) |
| **Ekspresi, Modularitas & Struktur Data** | 10% | **Terpenuhi Lengkap** | 4 / 4 (Sangat Baik) |
| **Total Tahap 1 (Project - CLO C)** | **40%** | **100% Kriteria Terpenuhi** | **40 / 40** |
| **Dokumen Kelompok, Git Flow & README (CLO A)** | 15% | **Lengkap (NIM Anggota Tinggal Diisi)** | 3.5–4 / 4 *(tinggal isi NIM di README)* |

---

## 2. Audit Riwayat Kontribusi & Git Flow Tim (CLO A)

Seluruh anggota kelompok telah berkontribusi aktif menggunakan akun GitHub masing-masing melalui alur *feature branch* dan *Pull Request* ke branch `develop`:

| Anggota | Akun GitHub | Issue Terkait | Pull Request (Merged ke `develop`) | Ringkasan Kontribusi |
| :--- | :--- | :--- | :--- | :--- |
| **Harits** | `@Haritsdev0981` | `#2`, `#3`, `#5`, `#11` | **PR #12**, **PR #14**, **PR #16** (+ Review & Merge semua PR) | Setup arsitektur & named routes (`main.dart`, `konstanta.dart`), model `Resep`, dataset `DataResep`, `HomeScreen`, audit & rilis final |
| **Aurel** | `@aureelnp` | `#4`, `#6`, `#10` | **PR #18**, **PR #19**, **PR #26** | `SplashScreen` (`Timer`), `LoginScreen` (form validasi & toggle password), `FormScreen` (5 controller & `Navigator.pop`), serta QA test & `overflow_test.dart` |
| **Ares** | `@alfarezi170107` (`alfarezi170107-ux`) | `#7`, `#8`, `#9` | **PR #22**, **PR #23**, **PR #24** | Reusable widgets (`KartuResep`, `TombolUtama`, `JudulBagian`), `DetailScreen` (`AlertDialog` & `SnackBar` undo), `KategoriScreen` (`GridView` adaptif & `BottomSheet`) |

---

## 3. Matriks Bukti Pemenuhan Kode terhadap Rubrik DPPB

### A. Widget Dasar (CLO C - 8%)
- **StatelessWidget buatan sendiri (minimal 2, tersedia 3+):**
  - `KartuResep` pada [`lib/widgets/kartu_resep.dart`](lib/widgets/kartu_resep.dart)
  - `TombolUtama` dan `JudulBagian` pada [`lib/widgets/tombol_utama.dart`](lib/widgets/tombol_utama.dart)
  - `AplikasiResep` pada [`lib/main.dart`](lib/main.dart)
- **StatefulWidget buatan sendiri (minimal 2, tersedia 6):**
  - `SplashScreen` ([`lib/screens/splash_screen.dart`](lib/screens/splash_screen.dart))
  - `LoginScreen` ([`lib/screens/login_screen.dart`](lib/screens/login_screen.dart))
  - `HomeScreen` ([`lib/screens/home_screen.dart`](lib/screens/home_screen.dart))
  - `DetailScreen` ([`lib/screens/detail_screen.dart`](lib/screens/detail_screen.dart))
  - `FormScreen` ([`lib/screens/form_screen.dart`](lib/screens/form_screen.dart))
  - `KategoriScreen` ([`lib/screens/kategori_screen.dart`](lib/screens/kategori_screen.dart))
- **Form Input & `TextEditingController`:**
  - `LoginScreen`: `_usernameController` dan `_passwordController` untuk validasi login terhadap `AkunDemo`.
  - `FormScreen`: 5 controller (`_namaController`, `_deskripsiController`, `_durasiController`, `_bahanController`, `_langkahController`) untuk membentuk objek `Resep` baru.
  - `HomeScreen`: `_cariController` untuk pencarian real-time.
- **Perubahan Tampilan dengan `setState()`:**
  - Toggle visibilitas password (`_sandiTersembunyi`) di `LoginScreen`.
  - Pencarian real-time, filter kategori, toggle favorit, tambah & hapus resep di `HomeScreen`.
  - Tombol `"Mulai Masak"` → `"Sedang Dimasak"`, tab filter Bahan/Langkah, dan favorit di `DetailScreen`.
  - Pemilihan kategori & state map pada `KategoriScreen`.
- **Custom Reusable Widgets (dipakai di lebih dari 1 screen):**
  - `KartuResep` dipakai ulang di `HomeScreen` (horizontal list) dan `KategoriScreen` (grid vertikal).
  - `TombolUtama` dipakai ulang di `LoginScreen`, `FormScreen`, `DetailScreen`, `HomeScreen`, dan `KategoriScreen`.
  - `JudulBagian` dipakai ulang di `HomeScreen`, `DetailScreen`, dan `KategoriScreen`.

### B. Layout & Adaptive Layout (CLO C - 8%)
- **Kombinasi Layout Lengkap:**
  - `Row`, `Column`, `Expanded`, `Wrap`, `CustomScrollView`, `SliverAppBar`, `Stack` (overlay kategori dan ikon favorit pada `KartuResep` serta header `DetailScreen`), `ListView.separated`, `ListView.builder`, dan `GridView.builder`.
- **Adaptive Layout (`LayoutBuilder`):**
  - `LoginScreen`: membatasi lebar kartu form maksimal `420px` pada layar lebar (`>= 600px`).
  - `FormScreen`: membatasi lebar form maksimal `640px` pada layar lebar.
  - `HomeScreen`: menghitung padding responsif serta `lebarKartu` dan `tinggiKartu` adaptif agar aman di orientasi lanskap maupun tablet.
  - `DetailScreen`: menyesuaikan `tinggiHeader` saat mode lanskap (`maxHeight < 480`) dan membatasi lebar konten `760px`.
  - `KategoriScreen`: `GridView.builder` adaptif (`< 600px` → 1 kolom, `600px–899px` → 2 kolom, `>= 900px` → 3 kolom).

### C. Navigasi & Passing Data (CLO C - 8%)
- **Named Routes di `MaterialApp`:** Didaftarkan terpusat pada [`lib/main.dart`](lib/main.dart) dengan konstanta pada class `Rute` di [`lib/utils/konstanta.dart`](lib/utils/konstanta.dart) (`/`, `/login`, `/home`, `/detail`, `/form`, `/kategori`).
- **`Navigator.pushReplacementNamed`:** Digunakan pada `SplashScreen` → `LoginScreen` dan `LoginScreen` → `HomeScreen` agar pengguna tidak dapat kembali ke layar sebelumnya.
- **Passing Data Dua Arah:**
  - *Forward (`arguments`)*: mengirim `username` ke `HomeScreen`, objek `Resep` ke `DetailScreen`, dan `Map<String, List<Resep>>` ke `KategoriScreen`.
  - *Backward (`Navigator.pop(context, data)`)*: `FormScreen` mengembalikan objek `Resep` baru ke `HomeScreen`; `DetailScreen` mengembalikan nilai `true` jika resep dihapus; `KategoriScreen` mengembalikan daftar resep terbaru dan `BottomSheet` mengembalikan string kategori pilihan.

### D. Alert & Pemberitahuan (CLO C - 6%)
- **`SnackBar` (termasuk `SnackBarAction`):**
  - Error login tidak cocok di `LoginScreen` dan form tidak valid di `FormScreen`.
  - Notifikasi sukses tambah resep di `HomeScreen`.
  - Konfirmasi toggle favorit & hapus resep dengan tombol aksi **`BATAL`** (undo) di `HomeScreen` dan `KategoriScreen`.
- **`AlertDialog`:**
  - Dialog konfirmasi hapus resep (*"Hapus Resep?"*) dengan tombol `"Batal"` dan `"Hapus"` di `DetailScreen`.
- **`BottomSheet`:**
  - `showModalBottomSheet<String>` untuk filter kategori cepat di `HomeScreen` dan `KategoriScreen`.
- **Validasi Input Ketat:** Pesan error spesifik di `LoginScreen` dan `FormScreen` (cek kosong, panjang karakter, rentang angka 1–600 menit).

### E. Ekspresi, Modularitas & Struktur Data (CLO B & C - 10%)
- **Modularitas:** Pemisahan layer bersih di `lib/`: `models/`, `data/`, `widgets/`, `screens/`, `utils/`.
- **Struktur Data Linear:** `List<Resep>` pada `DataResep.daftar` dan `_semuaResep`.
- **Struktur Data Non-Linear & Bersarang:** `Map<String, List<Resep>>` pada `DataResep.perKategori()` dan relasi bersarang `List<String> bahan` & `List<String> langkah` di dalam model `Resep` ([`lib/models/resep.dart`](lib/models/resep.dart)), lengkap dengan method `copyWith`.
- **In-Memory Data:** Seluruh data disimpan di memori tanpa database eksternal/API ([`lib/data/data_resep.dart`](lib/data/data_resep.dart)), sesuai ruang lingkup assessment DPPB.

---

## 4. Hasil Verifikasi Kualitas Kode, Pengujian & Build APK

| Jenis Pemeriksaan | Perintah | Hasil |
| :--- | :--- | :--- |
| **Static Analysis & Lint** | `flutter analyze` | **No issues found!** (0 error, 0 warning) |
| **Automated Tests** | `flutter test` | **51 / 51 tests passed!** |
| **Build APK Debug** | `flutter build apk --debug` | **Berhasil** (`build/app/outputs/flutter-apk/app-debug.apk`) |

### Cakupan 9 File Pengujian Otomatis (`51` Test Cases):
- [`test/widget_test.dart`](test/widget_test.dart) (8 test: arsitektur named routes, E2E login → home, pencarian dinamis)
- [`test/resep_model_test.dart`](test/resep_model_test.dart) (5 test: model `Resep`, `copyWith`, linear list, non-linear map, `reset`)
- [`test/login_test.dart`](test/login_test.dart) (6 test: timer splash screen, validasi login, toggle sandi, SnackBar error, login sukses)
- [`test/reusable_widgets_test.dart`](test/reusable_widgets_test.dart) (5 test: `KartuResep`, `TombolUtama`, `JudulBagian`)
- [`test/home_screen_test.dart`](test/home_screen_test.dart) (7 test: greeting, search, empty state, filter chip, favorit counter, FAB)
- [`test/form_test.dart`](test/form_test.dart) (4 test: render 5 controller + 2 dropdown, validasi field, batas karakter/durasi, pop data ke HomeScreen)
- [`test/detail_screen_test.dart`](test/detail_screen_test.dart) (5 test: detail metadata, toggle favorit, mulai masak, tab filter, AlertDialog + SnackBar BATAL undo, landscape)
- [`test/kategori_screen_test.dart`](test/kategori_screen_test.dart) (5 test: non-linear map filter, `LayoutBuilder` 1/2/3 kolom, `BottomSheet`, landscape)
- [`test/overflow_test.dart`](test/overflow_test.dart) (6 test: uji ketahanan seluruh 6 screen terhadap *RenderFlex overflow* di ukuran ponsel sempit `320x568`, landscape `844x390`, tablet portrait `800x1280`, dan tablet landscape `1280x800`)

---

## 5. Catatan Akhir Sebelum Presentasi / Pengumpulan

1. **Lengkapi NIM pada `README.md`:** Kolom NIM di tabel tim pada [`README.md`](README.md) saat ini masih bertuliskan `(diisi)`. Lengkapi NIM masing-masing anggota (`Harits`, `Aurel`, `Ares`) sebelum dikumpulkan kepada dosen.
2. **Demo APK Android:** File hasil build tersedia di `build/app/outputs/flutter-apk/app-debug.apk` untuk langsung diinstal pada emulator atau perangkat Android saat presentasi.
3. **Kredensial Demo Saat Presentasi:** Username `ares`, Password `ares123`.
