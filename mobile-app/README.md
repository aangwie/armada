# Armada Mobile (Flutter / Android)

Aplikasi Android untuk backend Laravel **Armada** di `https://armada.mufind.net` (alamat server tetap / hardcoded).

## Fitur

- **Alamat server tetap** `https://armada.mufind.net` (lihat `lib/config.dart`); input alamat server manual sudah dihapus. Koneksi hanya lewat HTTPS.
- **Logo sepeda motor** (adaptive icon + legacy launcher + splash screen), tanpa logo Flutter.
- **Auto-update langsung dari aplikasi**:
  - Saat aplikasi dibuka, aplikasi memanggil `GET /api/app/version` lalu menampilkan dialog bila ada versi lebih baru.
  - APK diunduh langsung dari dalam aplikasi (dengan progres) sesuai ABI perangkat (`arm64-v8a` / `armeabi-v7a`), lalu dipasang lewat pemasang paket Android.
  - Tombol **Periksa pembaruan** tersedia di halaman Pengaturan.
  - Bila server menolak versi lama (HTTP 426), muncul dialog **Pembaruan wajib** yang tidak dapat ditutup sebelum aplikasi diperbarui.
- Semua permintaan API mengirim header `X-App-Version`, `X-App-Version-Code`, dan `X-App-Platform: android`.
- Login memakai captcha (gambar diambil dari `/api/captcha`), token Sanctum disimpan otomatis.
- Dashboard ringkasan (total kendaraan, nilai jual, nilai beli, merek) + 5 kendaraan terbaru.
- CRUD kendaraan: daftar + pencarian, tambah, edit, hapus (dengan konfirmasi), unggah foto.
- Pencarian dengan filter: nomor polisi, nomor rangka, nomor mesin, pabrikan, dan halaman detail kendaraan.
- Scan plat nomor lewat kamera: OCR on-device (Google ML Kit) membaca teks pelat lalu mencocokkannya dengan nomor polisi kendaraan dan menampilkan detailnya.
- Pengaturan: info akun, info server tetap, versi aplikasi, periksa pembaruan, logout.
- Semua alert/konfirmasi memakai dialog bergaya SweetAlert2.
- Aturan R8/ProGuard menjaga komponen ML Kit/Firebase agar build release tidak force close.

## Menjalankan

```bash
cd mobile-app
flutter pub get
flutter run
```

Build APK release (ter-obfuscate, split per ABI, versi 26.12.3):

```bash
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 \
  --obfuscate --split-debug-info=./debug-info
```

APK hasil build ada di `build/app/outputs/flutter-apk/`:

- `app-armeabi-v7a-release.apk` (perangkat 32-bit, versionCode `262203`)
- `app-arm64-v8a-release.apk` (perangkat 64-bit, versionCode `263203`)

Simbol debug hasil obfuscate disimpan di `./debug-info/` (tidak ikut di-commit) untuk membaca stack trace:

```bash
flutter symbolize -i <stacktrace.txt> -d ./debug-info/app.android-arm64.symbols
```

## Versi & pembaruan

- Naikkan versi di `pubspec.yaml` (`version: 26.12.3+261203`) **dan** di `lib/config.dart` (`kAppVersion`, `kAppVersionCode`) setiap kali merilis build baru.
- Endpoint pembaruan: `GET /api/app/version?version=26.12.3&version_code=261203` → JSON berisi `latest_version`, `latest_version_code`, `min_version`, `release_notes`, `apk` per ABI (`arm64-v8a`, `armeabi-v7a`), dsb.
- Rilis dianggap tersedia dari **GitHub Releases** (`aangwie/armada`); aset APK harus bernama `app-arm64-v8a-release.apk` dan `app-armeabi-v7a-release.apk` agar terdeteksi.
- Versi lama (≤ 26.12.2) ditolak server dengan HTTP 426 `upgrade_required`.

## Izin Android

- `INTERNET`, `CAMERA`, `REQUEST_INSTALL_PACKAGES` (pemasangan APK pembaruan).
- `android:usesCleartextTraffic="false"` (hanya HTTPS ke `https://armada.mufind.net`).
- Untuk keperluan pengembangan lokal dengan backend HTTP, ubah sementara `kBaseUrl` di `lib/config.dart` dan aktifkan cleartext di `AndroidManifest.xml`.

## Akun development

Hanya untuk backend lokal (`APP_ENV=local`/`development`):

- Email: `admin@armada.test`
- No HP: `08123456789`
- Kata sandi: `admin123`
