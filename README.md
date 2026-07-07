# LAPORAN UJIAN AKHIR SEMESTER (UAS)
## Mata Kuliah: Praktikum Pemrograman Mobile
**Semester Genap 2025/2026**

---

### IDENTITAS MAHASISWA
- **Nama Lengkap**: [Isi Nama Anda di Sini]
- **NIM**: [Isi NIM Anda di Sini]
- **Kelas**: [Isi Kelas Anda di Sini]
- **Tahun Akademik**: 2025/2026

---

## DAFTAR FITUR & DESAIN YANG DIIMPLEMENTASIKAN

Aplikasi **BinaMart** ini mengonsumsi REST API Supabase + Express secara penuh dengan fitur-fitur premium berikut:

### 1. Modul Autentikasi & Profil (Soal 1)
- **Halaman Register**: Input Nama Lengkap, Email, Password dengan validasi data lengkap, email valid, serta password minimal 6 karakter.
- **Halaman Login**: Autentikasi token Bearer JWT dengan penyimpanan lokal aman (`SharedPreferences`) dan fitur *auto-login* instan jika token masih aktif.
- **Halaman Profil**: Menampilkan data pengguna dari `/auth/profile`, fitur pembaruan Nama Lengkap & Nomor Telepon via method `PUT`, serta tombol Logout terintegrasi.

### 2. Modul Katalog Produk (Soal 2)
- **Daftar Produk**: Tampilan GridView responsif yang menampilkan gambar produk, judul, harga dengan format Rupiah (Contoh: `Rp 8.500.000`), kategori, rating, serta pagination otomatis (*infinite scroll*).
- **Pencarian & Filter**: Bar pencarian real-time berdasarkan query nama (`?search=`), filter horizontal kategori berbasis chip dinamis (`/categories`), serta pengurutan (*sorting*) berdasarkan termurah, termahal, atau produk terbaru (`?sort=price_asc|price_desc|newest`).
- **Detail Produk**: Gambar resolusi tinggi, deskripsi detail, informasi sisa stok, rating rata-rata, daftar ulasan lengkap (`/reviews`), tombol "Tambah ke Keranjang", dan formulir pengiriman ulasan baru (bintang 1-5 + komentar teks) bagi user terautentikasi.

### 3. Modul Keranjang Belanja & Fitur Self-Healing (Soal 3)
- **Halaman Keranjang**: Menampilkan daftar item belanja aktif beserta gambar, nama produk, harga satuan, kuantitas, subtotal, dan Grand Total yang terhitung otomatis.
- **Floating Card Summary**: Desain panel ringkasan belanja melayang (*Floating Card* di atas Bottom Navigation Bar) yang menyelesaikan masalah tumpang tindih elemen (*overlap*) secara premium.
- **Robust API Parser**: Parsing terintegrasi untuk membaca detail produk dari respon API berbentuk objek tunggal (`product`) maupun jamak (`products`).
- **Self-Healing Cart Updates**: Penambahan/pengurangan kuantitas cerdas dengan skema *multi-endpoint fallback*:
  1. Mencoba request root `PUT /cart` dengan body `product_id` dan `quantity`.
  2. Jika tidak didukung, fallback otomatis ke `PUT /cart/:id`.
  3. Jika masih ditolak, fallback terakhir ke `PATCH /cart/:id`.
- **Empty State**: Ilustrasi interaktif jika keranjang kosong dengan tombol cepat untuk mulai berbelanja.

### 4. Modul Checkout & Sukses Transaksi Premium (Soal 4)
- **Halaman Checkout**: Ringkasan lengkap belanjaan, input Alamat Pengiriman (wajib, minimal 10 karakter), input Catatan Tambahan (opsional), serta tombol konfirmasi pesanan dengan dialog peringatan sebelum checkout (`POST /orders`).
- **Success Screen (Ticket Stub Design)**:
  * Dilengkapi dekorasi setengah lingkaran di bagian kanan dan kiri (*ticket cutout cuts*) memberi efek robekan tiket belanja fisik yang unik.
  * Fitur **Salin Kode (Copy to Clipboard)** sekali ketuk dengan notifikasi *snackbar* konfirmasi sukses.
  * Indikator centang hijau di dalam tumpukan lingkaran bercahaya (*glowing multi-layered check rings*).
  * Parsing tangguh untuk mengekstrak ID pesanan secara mendalam dari objek `data['order']['id']`.

### 5. Modul Riwayat Pesanan dengan Visual Stepper (Soal 4)
- **Riwayat Pesanan**: Menampilkan daftar pesanan lengkap dengan 8 karakter pertama UUID pesanan, tanggal transaksi, total harga yang ter-parsing otomatis dari field `total_amount` / `total_price` dari API.
- **Visual Stepper & Kategori**:
  * Menampilkan deretan **Horizontal Filter Chips** ("Semua", "Menunggu", "Diproses", "Dikirim", "Selesai", "Batal") untuk memfilter transaksi.
  * Dilengkapi *Linear Progress Indicator* berwarna dinamis sesuai statusnya (Menunggu: Oranye 25%, Diproses: Biru 50%, Dikirim: Ungu 75%, Selesai: Hijau 100%, Batal: Garis Abu-Abu) langsung pada setiap kartu pesanan.
- **Detail Pesanan**: Status pesanan, alamat, catatan opsional, tanggal, daftar tabel item yang dipesan beserta subtotal, serta grand total pembayaran.

### 6. Modul Admin Panel (Soal 5 - Opsi A)
- **Halaman Statistik**: Visualisasi kartu informasi total produk, pesanan masuk, total omset pendapatan (format Rupiah), total user terdaftar, dan rekapitulasi jumlah pesanan berdasarkan status.
- **Produk Terlaris**: Ranked list 10 produk terlaris berdasarkan total kuantitas unit terjual.
- **Manajemen Pesanan**: List semua transaksi order masuk, filter tab status pesanan, tombol pembaruan status, dan validasi transisi status (misalnya status *delivered* atau *cancelled* tidak dapat diubah lagi).

---

## SCREENSHOT APLIKASI
*(Sertakan minimal 5 screenshot halaman utama aplikasi Anda di bawah ini)*

| 1. Splash & Login Screen | 2. Katalog & Filter Chip | 3. Detail Produk & Ulasan |
| :---: | :---: | :---: |
| ![Login Screen](release/screenshots/login.png) | ![Home Catalog](release/screenshots/catalog.png) | ![Product Detail](release/screenshots/detail.png) |

| 4. Keranjang Belanja | 5. Riwayat Pesanan Customer | 6. Admin Dashboard Stats |
| :---: | :---: | :---: |
| ![Shopping Cart](release/screenshots/cart.png) | ![Order History](release/screenshots/history.png) | ![Admin Dashboard](release/screenshots/admin.png) |

*Catatan: Pastikan Anda menaruh file screenshot pada folder `release/screenshots/` sebelum melakukan git push.*

---

## CARA MENJALANKAN APLIKASI

### Prasyarat
- Flutter SDK terbaru (versi >= 3.12.0)
- Dart SDK terbaru
- Android Studio / VS Code dengan plugin Flutter terinstal
- Emulator Android / Device fisik untuk testing

### Langkah Pemasangan
1. **Clone Repository**:
   ```bash
   git clone <URL_REPOSITORY_ANDA>
   cd uas_pemrograman_mobile
   ```

2. **Dapatkan Dependensi**:
   ```bash
   flutter pub get
   ```

3. **Jalankan Aplikasi**:
   - Untuk mode Development:
     ```bash
     flutter run
     ```
   - Untuk memilih device tertentu:
     ```bash
     flutter devices
     ```
     ```bash
     flutter run -d <DEVICE_ID>
     ```

---

## PANDUAN BUILD APK RELEASE

Untuk mengompilasi aplikasi menjadi file APK mandiri (release), jalankan perintah berikut di terminal proyek:

```bash
flutter build apk --release
```

File APK hasil kompilasi akan berada di direktori:
`build/app/outputs/flutter-apk/app-release.apk`

Salin file APK tersebut ke folder `/release` di root direktori proyek ini sebelum mengumpulkan ke GitHub:
```bash
mkdir release
copy build\app\outputs\flutter-apk\app-release.apk release\BinaMart.apk
```
