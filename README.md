# Sistem Informasi Peminjaman Buku - Perpustakaan UIN

Aplikasi Flutter untuk simulasi layanan katalog, peminjaman, persetujuan, pengembalian, dan pengelolaan koleksi buku perpustakaan. Aplikasi memiliki dua peran: Admin Perpustakaan dan Mahasiswa.

## Fitur Admin
- Dashboard ringkasan jumlah judul, stok eksemplar, transaksi, dan permintaan menunggu.
- CRUD katalog buku: tambah, edit, cari, dan hapus (buku dengan transaksi aktif tidak dapat dihapus).
- Informasi judul, penulis, kategori, tahun terbit, stok, deskripsi, serta unggah/ganti sampul buku. Jika sampul belum diunggah, katalog menampilkan sampul berisi judul dan penulis.
- Melihat seluruh permintaan dan riwayat transaksi.
- Filter transaksi berdasarkan status.
- Menyetujui atau menolak permintaan peminjaman.
- Konfirmasi pengembalian buku dan pengembalian stok secara otomatis.
- Laporan ringkas status peminjaman dan stok buku.

## Fitur Mahasiswa
- Registrasi akun mahasiswa dan login.
- Melihat katalog, mencari buku, dan memfilter kategori.
- Melihat detail singkat dan jumlah stok tersedia.
- Mengajukan peminjaman dengan memilih tanggal rencana pengembalian.
- Maksimal tiga peminjaman aktif/menunggu per mahasiswa.
- Tidak dapat mengajukan judul yang sama ketika masih dalam proses atau sedang dipinjam.
- Melihat status permintaan dan riwayat peminjaman.
- Membatalkan permintaan yang belum disetujui.
- Melihat ringkasan akun dan keluar.

## Akun demo
- Admin: `admin@gmail.com` / `admin123`
- Mahasiswa: `2317020018` / `mhs123`

## Menjalankan aplikasi
1. Ekstrak ZIP dan buka folder `aplikasi-inventory-uinib-main` di VS Code atau Android Studio.
2. Pastikan Flutter SDK terpasang dan perangkat Android/emulator atau Chrome tersedia.
3. Jalankan:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```
4. Untuk web: `flutter run -d chrome`.

## Catatan penyimpanan
Versi ini menggunakan state lokal di memori (`setState`) untuk demonstrasi. Data akun yang didaftarkan, buku yang diubah, dan transaksi akan kembali ke data awal ketika aplikasi ditutup/restart. Untuk pemakaian nyata atau beberapa perangkat, hubungkan aplikasi ke backend/API dan database (misalnya MySQL melalui REST API atau Firebase), serta tambahkan autentikasi dan otorisasi server.
