# Blueprint Aplikasi Pedometer

## Ikhtisar

Aplikasi ini adalah Pedometer yang dirancang untuk membantu pengguna melacak langkah harian mereka, menetapkan target, dan melihat riwayat aktivitas. Aplikasi ini dibangun dengan Flutter dan dirancang agar intuitif dan memotivasi.

## Gaya, Desain, dan Fitur (Versi Saat Ini)

### **Desain & UI**
*   **Palet Warna**: Dominan biru dan ungu, menciptakan tampilan yang modern dan menenangkan.
*   **Tipografi**: Menggunakan `Google Fonts` (Poppins, Oswald, Roboto) untuk hierarki teks yang jelas dan mudah dibaca.
*   **Komponen**:
    *   Kartu dengan sudut membulat dan bayangan lembut (`Card`, `BoxDecoration`).
    *   Grafik lingkaran (`PieChart` dari `fl_chart`) untuk visualisasi progres langkah.
    *   Navigasi bawah (`BottomNavigationBar`) untuk akses mudah ke halaman utama.

### **Fitur Utama**
1.  **Halaman Beranda (`BerandaPage`)**:
    *   Menampilkan jumlah langkah saat ini dengan visual yang menarik.
    *   Menampilkan target langkah dan sisa langkah yang harus dicapai.
    *   **Integrasi Pedometer**: Menggunakan paket `pedometer` untuk melacak langkah secara real-time.
    *   **Simulasi Langkah**: Jika sensor pedometer tidak tersedia atau mengalami kesalahan, mode simulasi akan aktif, di mana langkah akan bertambah 1 setiap 3 detik.
    *   **Tombol Play/Pause Interaktif**: Tombol ini mengontrol aktivasi pedometer atau mode simulasi, dengan ikon dan warna yang berubah sesuai status (Play/Pause, hijau/merah).
    *   Menampilkan tanggal saat ini dalam format Indonesia.

2.  **Halaman Profil (`ProfilPage`)**:
    *   Menampilkan informasi dasar pengguna (nama, email, gambar profil).
    *   Menampilkan statistik fisik (tinggi, berat, umur).
    *   Menyediakan menu untuk "Edit Profil", "Notifikasi", dll.
    *   Tombol "Keluar" untuk kembali ke halaman awal.

3.  **Halaman Edit Profil (`EditProfilPage`)**:
    *   Formulir untuk mengubah data diri pengguna.

4.  **Halaman Pengaturan (`PengaturanPage`)**:
    *   Opsi untuk mengatur target langkah, notifikasi, dan lainnya.
    *   Tombol "Keluar" (Logout).

5.  **Halaman Laporan (`LaporanPage`)**:
    *   Menampilkan riwayat aktivitas langkah dalam bentuk grafik batang.

6.  **Navigasi**:
    *   Navigasi utama menggunakan `BottomNavigationBar`.
    *   Navigasi antar halaman menggunakan `MaterialPageRoute` dan `Navigator.pushReplacement`.
    *   Tombol kembali di `AppBar` untuk kembali ke halaman Beranda dari Profil dan Pengaturan.

## Rencana Perubahan: Menyimpan Data Profil Secara Lokal

**Tujuan**: Mengimplementasikan fungsionalitas untuk menyimpan data profil pengguna (nama, email, umur, tinggi, berat) secara lokal di perangkat.

**Langkah-langkah**:

1.  **Tambahkan Dependensi**:
    *   Tambahkan paket `shared_preferences` ke `pubspec.yaml` untuk penyimpanan data key-value lokal.

2.  **Buat Model Data**:
    *   Buat file `lib/user_profile.dart` yang berisi kelas `UserProfile` untuk membungkus semua data profil dalam satu objek.

3.  **Buat Penyedia Data (Provider)**:
    *   Buat file `lib/user_profile_provider.dart` yang berisi kelas `UserProfileProvider` yang menggunakan `ChangeNotifier`.
    *   Provider ini akan bertanggung jawab untuk:
        *   **`_saveProfile()`**: Menyimpan objek `UserProfile` ke `SharedPreferences`.
        *   **`_loadProfile()`**: Memuat data `UserProfile` dari `SharedPreferences` saat aplikasi dimulai.
        *   **`updateProfile()`**: Memperbarui data profil di state, menyimpannya ke `SharedPreferences`, dan memberi tahu UI tentang perubahan melalui `notifyListeners()`.

4.  **Integrasikan Provider**:
    *   Perbarui `lib/main.dart` untuk menyediakan `UserProfileProvider` ke seluruh aplikasi menggunakan `ChangeNotifierProvider`.

5.  **Perbarui Halaman Edit Profil (`lib/edit_profil.dart`)**:
    *   Gunakan `TextEditingController` untuk setiap bidang input (nama, email, dll.).
    *   Saat halaman dimuat, isi controller dengan data yang ada dari `UserProfileProvider`.
    *   Tambahkan tombol "Simpan".
    *   Saat tombol "Simpan" ditekan:
        *   Buat objek `UserProfile` baru dari data di controller.
        *   Panggil `Provider.of<UserProfileProvider>(context, listen: false).updateProfile(...)`.
        *   Kembali ke halaman Profil.

6.  **Perbarui Halaman Profil (`lib/profil.dart`)**:
    *   Gunakan `Consumer<UserProfileProvider>` untuk mendapatkan data profil terbaru.
    *   Ganti semua teks statis (seperti "Pengguna Baru", "170 cm") dengan data dinamis dari `UserProfileProvider`.

## Ringkasan Implementasi: Pedometer dan Simulasi Langkah

*   **Pembaruan `lib/main.dart`**:
    *   Fungsi `main()` sekarang memastikan `WidgetsFlutterBinding.ensureInitialized();` dipanggil sebelum `runApp` untuk inisialisasi plugin yang tepat.
    *   Setup `ChangeNotifierProvider` untuk `ThemeProvider` telah dihapus karena manajemen tema diasumsikan ditangani di level yang lebih tinggi atau di tempat lain.

*   **Pembaruan `lib/beranda.dart`**:
    *   **Integrasi Pedometer**: Logika lengkap untuk mendengarkan `stepCountStream` dan `pedestrianStatusStream` dari paket `pedometer` telah ditambahkan.
    *   **Penanganan Izin**: Menggunakan `permission_handler` untuk meminta dan mengelola izin `activityRecognition`. Dialog akan muncul jika izin ditolak secara permanen.
    *   **Mode Simulasi Fallback**: Implementasi timer (`Timer.periodic`) untuk menambahkan 1 langkah setiap 3 detik jika pedometer asli tidak aktif, tidak tersedia, atau mengalami kesalahan. Langkah disimulasikan dimulai dari 0 saat aktivasi.
    *   **Logika Tombol Play/Pause**: Tombol pada UI sekarang mengaktifkan (`_startPedometer()`) atau menonaktifkan (`_stopPedometer()`) pelacakan langkah (baik pedometer asli maupun simulasi), dengan perubahan ikon dan warna yang sesuai.
    *   **Pembaruan UI Dinamis**: Tampilan langkah saat ini, progres lingkaran, dan status pedometer diperbarui secara real-time berdasarkan data dari pedometer atau mode simulasi.
    *   **Pesan Status**: Pesan informatif ditampilkan di UI untuk menunjukkan status pedometer (aktif, tidak aktif, atau dalam mode simulasi).
    *   **Manajemen Status**: Variabel state seperti `_isPedometerActive`, `_isSimulatingSteps`, `_currentSteps`, `_simulatedSteps`, `_initialPedometerSteps` ditambahkan dan dikelola dengan cermat untuk memastikan fungsionalitas yang benar.
    *   **Penanganan Error**: Aliran pedometer kini mencakup penanganan error yang akan memicu mode simulasi jika sensor pedometer gagal.