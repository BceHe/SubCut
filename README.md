# SubCut

**SubCut - Smart Subscription Tracker** adalah aplikasi Flutter local-first
untuk membantu pengguna mencatat langganan berulang, melihat perkiraan biaya,
dan mengingat tanggal tagihan.

Dokumen ini menjadi ringkasan proyek sekaligus brief untuk AI/agen yang akan
membuat presentasi PowerPoint. Gunakan bagian **Status fitur saat ini** sebagai
sumber fakta; jangan menyajikan fitur rencana sebagai fitur yang sudah aktif.

## Ringkasan untuk presentasi

- **Masalah:** biaya langganan kecil yang tersebar mudah terlupakan, termasuk
  tanggal tagihan dan total pengeluaran bulanan.
- **Pengguna sasaran:** mahasiswa dan pekerja yang memakai beberapa layanan
  berlangganan dan ingin mengelola pengeluarannya.
- **Solusi:** satu aplikasi untuk mencatat langganan, memperkirakan burn rate,
  membandingkan biaya dengan anggaran, mencatat pembayaran, serta melihat
  pengingat dan alat bantu ekstraksi data.
- **Nilai utama:** visibilitas pengeluaran dan pengelolaan lokal tanpa integrasi
  kredensial atau API perbankan.
- **Platform utama demo:** Android. Tampilan web dapat dipakai untuk demo UI,
  tetapi penyimpanan web saat ini bersifat sementara di memori.

## Status fitur saat ini

| Fitur | Status dan batasan |
| --- | --- |
| Profil lokal | Pengguna memasukkan nama tampilan yang disimpan secara lokal. |
| Langganan | Tambah, lihat, edit, dan hapus (soft delete) langganan. Data mencakup nama, kategori, biaya, siklus, tanggal jatuh tempo, dan status uji coba. |
| Dashboard | Menampilkan perkiraan biaya bulanan/tahunan, daftar langganan aktif, grafik biaya, dan perbandingan terhadap anggaran bulanan. |
| Anggaran | Anggaran disimpan per bulan dan dibandingkan dengan burn rate langganan aktif. |
| Riwayat pembayaran | Pengguna dapat mencatat pembayaran manual per bulan. |
| Parser notifikasi | Teks transaksi dapat dimasukkan melalui alur simulasi untuk mengekstrak merchant dan nominal. Ini **bukan** listener notifikasi bank yang berjalan otomatis di latar belakang. |
| OCR invoice | ML Kit membaca teks invoice di perangkat dan membantu mengisi nama, nominal, serta tanggal. Pengguna tetap perlu memeriksa hasil ekstraksi. |
| Pengingat | Aplikasi menjadwalkan pengingat lokal H-3 dan H-1 pukul 09.00 saat menyimpan langganan. Uji pengiriman notifikasi pada perangkat Android sebelum demo. |
| Shortcut pembatalan | Membuka halaman eksternal untuk layanan yang dikenali; layanan lain diarahkan ke halaman langganan Google Play. Aplikasi tidak membatalkan layanan secara otomatis. |
| Penyimpanan | Android/iOS memakai SQLite terenkripsi SQLCipher dengan kunci di secure storage. Implementasi web memakai penyimpanan memori, bukan persistensi lintas sesi. |

### Batasan dan klaim yang tidak boleh dibuat

- Tidak ada koneksi langsung ke bank, sinkronisasi cloud, atau pembayaran
  langganan dari dalam aplikasi.
- Parser notifikasi adalah simulasi input manual; jangan menyebutnya sebagai
  integrasi notification listener otomatis.
- OCR adalah bantuan ekstraksi teks, bukan jaminan akurasi. Belum ada hasil
  pengukuran akurasi resmi; jangan mencantumkan angka akurasi tanpa data uji.
- Pengingat harus didemonstrasikan dan diverifikasi pada perangkat Android;
  jangan mengklaim notifikasi sudah tervalidasi di semua platform.
- Aplikasi menyediakan shortcut pembatalan, bukan pembatalan satu sentuhan
  yang menyelesaikan proses atas nama pengguna.
- Jangan menampilkan data finansial pribadi atau mengarang hasil pengujian,
  statistik pengguna, penghematan, atau dampak bisnis.

## Teknologi dan alur data

- **Aplikasi:** Flutter dan Dart, dengan struktur folder feature-first.
- **Database mobile:** SQLite melalui `sqflite_sqlcipher`; kunci database
  disimpan melalui `flutter_secure_storage`.
- **OCR:** Google ML Kit Text Recognition, diproses di perangkat.
- **Pengingat:** `flutter_local_notifications` dan `timezone`.
- **Gambar:** `image_picker` untuk kamera atau galeri.
- **Tautan eksternal:** `url_launcher`.
- **Backend:** tidak ada backend aplikasi untuk alur inti.

Alur ringkas: pengguna memasukkan atau memindai informasi -> aplikasi
menampilkan/mengonfirmasi data -> langganan disimpan lokal -> dashboard
menghitung perkiraan biaya -> pengingat lokal dijadwalkan.

## Menjalankan aplikasi

Prasyarat: Flutter SDK yang memenuhi batas di `pubspec.yaml`; Android emulator
atau perangkat direkomendasikan untuk demo fitur mobile.

```powershell
flutter pub get
flutter run
```

Jalankan di web untuk demo UI:

```powershell
flutter run -d chrome
```

Web tidak memakai database SQLite dan data langganan/riwayat/anggaran pada
implementasi saat ini tidak bertahan setelah aplikasi dimulai ulang.

## Pemeriksaan dan pengujian

```powershell
flutter analyze
flutter test
```

Tes persistensi native memerlukan perangkat Android/iOS yang terhubung:

```powershell
flutter test integration_test/subscription_persistence_test.dart -d <device-id>
```

Tes OCR membutuhkan perangkat Android/iOS dan memakai gambar invoice sintetis:

```powershell
flutter test integration_test/ocr_service_test.dart -d <device-id>
```

Jalankan pemeriksaan kamera, OCR, dan notifikasi pada perangkat yang sesuai;
tes unit/widget saja tidak membuktikan perilaku plugin native tersebut.

## Skenario demo yang disarankan

1. Masukkan nama profil dan tetapkan anggaran bulanan.
2. Tambahkan langganan bulanan dan tahunan; tunjukkan perkiraan biaya bulanan
   dan tahunan di dashboard.
3. Tunjukkan grafik kategori/langganan dan perbandingan terhadap anggaran.
4. Edit langganan, lalu tunjukkan perubahan pada dashboard.
5. Catat pembayaran manual atau masukkan teks contoh pada simulasi notifikasi;
   jelaskan bahwa parser tidak membaca notifikasi secara otomatis.
6. Pindai invoice contoh dan periksa hasil OCR sebelum menyimpan.
7. Tunjukkan tanggal jatuh tempo dan pengingat lokal; pastikan notifikasi
   benar-benar tampil pada perangkat demo.
8. Tunjukkan shortcut pembatalan eksternal dan jelaskan bahwa pengguna
   menyelesaikan pembatalan di situs/kanal layanan.
9. Tutup dan buka kembali aplikasi untuk memeriksa persistensi data mobile.

Gunakan data contoh yang dibuat khusus untuk demo, bukan data akun atau transaksi
pribadi.

## Brief untuk AI/agen pembuat PowerPoint

Buat presentasi proyek dalam **Bahasa Indonesia**, sekitar **8-10 slide**,
untuk audiens kelas/dosen. Ceritakan masalah, solusi, cara kerja, dan demo
SubCut secara jelas. Gunakan bahasa sederhana, kalimat pendek, dan paling
banyak 3-5 poin ringkas per slide. Tambahkan catatan pembicara singkat bila
berguna.

Urutan slide yang disarankan:

1. **Judul** - SubCut, Smart Subscription Tracker, nama tim/anggota sebagai
   placeholder yang harus diisi pengguna.
2. **Masalah** - langganan tersebar, tanggal tagihan terlupa, dan sulit melihat
   total pengeluaran.
3. **Pengguna dan kebutuhan** - siapa yang dibantu dan kebutuhan mengelola
   langganan secara praktis.
4. **Solusi** - alur SubCut dari pencatatan sampai ringkasan biaya.
5. **Fitur utama** - dashboard, CRUD langganan, anggaran, dan riwayat.
6. **Cara kerja/arsitektur** - Flutter, SQLite terenkripsi pada mobile, OCR
   lokal, dan notifikasi terjadwal; sertakan diagram alur sederhana.
7. **Privasi dan batasan** - data inti disimpan lokal; tidak ada integrasi bank
   atau cloud; parser notifikasi masih simulasi.
8. **Demo aplikasi** - gunakan screenshot aktual dari aplikasi atau placeholder
   berlabel jelas; jangan membuat screenshot seolah-olah berasal dari aplikasi.
9. **Pengujian dan status** - bedakan tes otomatis yang lulus dari fitur native
   yang masih perlu diuji pada perangkat.
10. **Kesimpulan dan pengembangan berikutnya** - manfaat yang dituju dan ide
    masa depan yang diberi label sebagai rencana, bukan kemampuan saat ini.

Arahan visual: gaya modern dan bersih, palet teal/biru dengan latar terang,
gunakan ilustrasi kalender, kartu langganan, dan grafik sederhana. Pastikan
teks terbaca dan grafik tidak menyiratkan angka atau hasil yang tidak tersedia.
Tandai dengan jelas mana implementasi sekarang, demo simulasi, dan rencana
pengembangan.

## Referensi proyek

- [HowToRun.md](./HowToRun.md) - instruksi menjalankan aplikasi dan alur demo.
- [MVP.md](./MVP.md) - user story dan kriteria MVP.
- [Architecture.md](./Architecture.md) - detail arsitektur dan penyimpanan.
