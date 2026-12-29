# Armada Mobile (Flutter / Android)

Aplikasi Android untuk backend Laravel **Armada**, dengan alamat server yang dapat diatur manual dari dalam aplikasi.

## Fitur

- Atur & uji alamat host/URL backend (disimpan di `SharedPreferences`).
- Login memakai captcha (gambar diambil dari `/api/captcha`), token Sanctum disimpan otomatis.
- Dashboard ringkasan (total kendaraan, nilai jual, nilai beli, merek) + 5 kendaraan terbaru.
- CRUD kendaraan: daftar + pencarian, tambah, edit, hapus (dengan konfirmasi), unggah foto.
- Pencarian dengan filter: nomor polisi, nomor rangka, nomor mesin, pabrikan, dan halaman detail kendaraan.
- Scan plat nomor lewat kamera: OCR on-device (Google ML Kit) membaca teks pelat lalu mencocokkannya dengan nomor polisi kendaraan dan menampilkan detailnya.
- Pengaturan: info akun, ubah alamat server, logout.
- Semua alert/konfirmasi memakai dialog bergaya SweetAlert2.

## Menjalankan

```bash
cd mobile-app
flutter pub get
flutter run
```

Build APK release (ter-obfuscate, split per ABI, versi 26.12.2):

```bash
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 \
  --obfuscate --split-debug-info=./debug-info
```

APK hasil build ada di `build/app/outputs/flutter-apk/`:

- `app-armeabi-v7a-release.apk` (perangkat 32-bit)
- `app-arm64-v8a-release.apk` (perangkat 64-bit)

Simbol debug hasil obfuscate disimpan di `./debug-info/` (tidak ikut di-commit) untuk membaca stack trace:

```bash
flutter symbolize -i <stacktrace.txt> -d ./debug-info/app.android-arm64.symbols
```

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
