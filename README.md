# LAPORAN UJIAN AKHIR SEMESTER (UAS)
## Mata Kuliah: Praktikum Pemrograman Mobile
**Semester Genap 2025/2026**

---

### IDENTITAS MAHASISWA
- **Nama Lengkap**: Arief Prasetya Nugraha
- **NIM**: 2306014
- **Kelas**: A
- **Tahun Akademik**: 2025/2026

---

## DAFTAR FITUR & DESAIN YANG DIIMPLEMENTASIKAN

Aplikasi **BinaMart** ini mengonsumsi REST API Supabase + Express secara penuh dengan fitur-fitur berikut:

### 1. Autentikasi & Profil
- **Halaman Register**: Input Nama Lengkap, Email, Password dengan validasi data lengkap, email valid, serta password minimal 6 karakter.
- **Halaman Login**: Autentikasi token Bearer JWT dengan penyimpanan lokal aman (`SharedPreferences`) dan fitur *auto-login* instan jika token masih aktif.
- **Halaman Profil**: Menampilkan data pengguna dari `/auth/profile`, fitur pembaruan Nama Lengkap & Nomor Telepon via method `PUT`, serta tombol Logout terintegrasi.

### 2. Katalog Produk
- **Daftar Produk**: Tampilan GridView responsif yang menampilkan gambar produk, judul, harga dengan format Rupiah (Contoh: `Rp 8.500.000`), kategori, rating, serta pagination otomatis (*infinite scroll*).
- **Pencarian & Filter**: Bar pencarian real-time berdasarkan query nama (`?search=`), filter horizontal kategori berbasis chip dinamis (`/categories`), serta pengurutan (*sorting*) berdasarkan termurah, termahal, atau produk terbaru (`?sort=price_asc|price_desc|newest`).
- **Detail Produk**: Gambar resolusi tinggi, deskripsi detail, informasi sisa stok, rating rata-rata, daftar ulasan lengkap (`/reviews`), tombol "Tambah ke Keranjang", dan formulir pengiriman ulasan baru (bintang 1-5 + komentar teks) bagi user terautentikasi.

### 3. Keranjang Belanja & Fitur Self-Healing
- **Halaman Keranjang**: Menampilkan daftar item belanja aktif beserta gambar, nama produk, harga satuan, kuantitas, subtotal, dan Grand Total yang terhitung otomatis.
- **Floating Card Summary**: Desain panel ringkasan belanja melayang (*Floating Card* di atas Bottom Navigation Bar) yang menyelesaikan masalah tumpang tindih elemen (*overlap*) secara premium.
- **Robust API Parser**: Parsing terintegrasi untuk membaca detail produk dari respon API berbentuk objek tunggal (`product`) maupun jamak (`products`).
- **Self-Healing Cart Updates**: Penambahan/pengurangan kuantitas cerdas dengan skema *multi-endpoint fallback*:
  1. Mencoba request root `PUT /cart` dengan body `product_id` dan `quantity`.
  2. Jika tidak didukung, fallback otomatis ke `PUT /cart/:id`.
  3. Jika masih ditolak, fallback terakhir ke `PATCH /cart/:id`.
- **Empty State**: Ilustrasi interaktif jika keranjang kosong dengan tombol cepat untuk mulai berbelanja.

### 4. Checkout & Sukses Transaksi 
- **Halaman Checkout**: Ringkasan lengkap belanjaan, input Alamat Pengiriman (wajib, minimal 10 karakter), input Catatan Tambahan (opsional), serta tombol konfirmasi pesanan dengan dialog peringatan sebelum checkout (`POST /orders`).
- **Success Screen (Ticket Stub Design)**:
  * Dilengkapi dekorasi setengah lingkaran di bagian kanan dan kiri (*ticket cutout cuts*) memberi efek robekan tiket belanja fisik yang unik.
  * Fitur **Salin Kode (Copy to Clipboard)** sekali ketuk dengan notifikasi *snackbar* konfirmasi sukses.
  * Indikator centang hijau di dalam tumpukan lingkaran bercahaya (*glowing multi-layered check rings*).
  * Parsing tangguh untuk mengekstrak ID pesanan secara mendalam dari objek `data['order']['id']`.

### 5. Riwayat Pesanan
- **Riwayat Pesanan**: Menampilkan daftar pesanan lengkap dengan 8 karakter pertama UUID pesanan, tanggal transaksi, total harga yang ter-parsing otomatis dari field `total_amount` / `total_price` dari API.
- **Visual Stepper & Kategori**:
  * Menampilkan deretan **Horizontal Filter Chips** ("Semua", "Menunggu", "Diproses", "Dikirim", "Selesai", "Batal") untuk memfilter transaksi.
  * Dilengkapi *Linear Progress Indicator* berwarna dinamis sesuai statusnya (Menunggu: Oranye 25%, Diproses: Biru 50%, Dikirim: Ungu 75%, Selesai: Hijau 100%, Batal: Garis Abu-Abu) langsung pada setiap kartu pesanan.
- **Detail Pesanan**: Status pesanan, alamat, catatan opsional, tanggal, daftar tabel item yang dipesan beserta subtotal, serta grand total pembayaran.

### 6. Admin Panel
- **Halaman Statistik**: Visualisasi kartu informasi total produk, pesanan masuk, total omset pendapatan (format Rupiah), total user terdaftar, dan rekapitulasi jumlah pesanan berdasarkan status.
- **Produk Terlaris**: Ranked list 10 produk terlaris berdasarkan total kuantitas unit terjual.
- **Manajemen Pesanan**: List semua transaksi order masuk, filter tab status pesanan, tombol pembaruan status, dan validasi transisi status (misalnya status *delivered* atau *cancelled* tidak dapat diubah lagi).

---

## SCREENSHOT APLIKASI

| 1. Splash & Login Screen | 2. Katalog & Filter Chip | 3. Detail Produk & Ulasan |
| :---: | :---: | :---: |
| <img src="https://github.com/user-attachments/assets/c37e7be8-80b0-4ebb-8527-bff748ce3b82" width="300"/> | <img src="https://github.com/user-attachments/assets/44adf374-15f6-48f5-b54d-9703c66f8680" width="300"/> | <img src="https://github.com/user-attachments/assets/0ac72f4b-4c3f-44b6-a211-c95cdfde1e04" width="300" />
 |

| 4. Keranjang Belanja | 5. Riwayat Pesanan Customer | 6. Admin Dashboard Stats |
| :---: | :---: | :---: |
| <img src="https://github.com/user-attachments/assets/4339ecf5-8b7e-41e2-b9df-20b3602e2897" width="300"/>
 | <img src="https://github.com/user-attachments/assets/08555d6f-ba84-474f-a078-247ed419f055" width="300" />
 | <img src="https://github.com/user-attachments/assets/207e0bb6-bc4d-4795-9531-50fb39629148" width="300" />
 |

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
   git clone https://github.com/arief-sys/tb-praktikum-mobile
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
