# Armada Mobile (Flutter / Android)

Aplikasi Android untuk backend Laravel **Armada**, dengan alamat server yang dapat diatur manual dari dalam aplikasi.

## Fitur

- Atur & uji alamat host/URL backend (disimpan di `SharedPreferences`).
- Login memakai captcha (gambar diambil dari `/api/captcha`), token Sanctum disimpan otomatis.
- Dashboard ringkasan (total kendaraan, nilai jual, nilai beli, merek) + 5 kendaraan terbaru.
- CRUD kendaraan: daftar + pencarian, tambah, edit, hapus (dengan konfirmasi), unggah foto.
- Pengaturan: info akun, ubah alamat server, logout.
- Semua alert/konfirmasi memakai dialog bergaya SweetAlert2.

## Menjalankan

```bash
cd mobile-app
flutter pub get
flutter run
```

Build APK:

```bash
flutter build apk --debug          # debug
flutter build apk --release        # release (tanda tangan masih debug key)
```

APK debug hasil build ada di `build/app/outputs/flutter-apk/app-debug.apk`.

## Alamat server

Saat pertama dibuka, isi alamat backend Laravel, misalnya:

- Emulator Android: `http://10.0.2.2:8000` (jalankan `php artisan serve --host=0.0.0.0 --port=8000` di project Laravel).
- Perangkat fisik: `http://<IP-LAN-komputer>:8000` (pastikan server listen di `0.0.0.0` dan firewall mengizinkan).

Aplikasi mengizinkan HTTP cleartext (`android:usesCleartextTraffic="true"`) agar bisa terhubung ke `artisan serve` di jaringan lokal.
Untuk foto kendaraan, pastikan `php artisan storage:link` sudah dijalankan di backend.

## Akun development

- Email: `admin@armada.test`
- No HP: `08123456789`
- Kata sandi: `admin123`
