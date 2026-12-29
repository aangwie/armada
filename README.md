# Armada

**Armada** adalah aplikasi inventaris/manajemen kendaraan berbasis **Laravel 12** (web + REST API) dengan aplikasi Android **Flutter** (`mobile-app/`). Aplikasi ini membantu pemilik usaha kendaraan bekas/rental untuk mencatat data kendaraan lengkap dengan foto, memantau ringkasan inventaris, mencari kendaraan berdasarkan nomor polisi/rangka/mesin/pabrikan, hingga memindai plat nomor kendaraan langsung dari kamera HP.

- Repository: <https://github.com/aangwie/armada>
- Aplikasi Android terbaru: **v26.12.3** (lihat [Releases](https://github.com/aangwie/armada/releases))

## Kegunaan & Fitur

### Web (Laravel)
- **Login aman** dengan captcha bergambar (kode kedaluwarsa) dan identitas berupa nama pengguna, email, atau nomor HP.
- **Dashboard** berisi kartu statistik berwarna (total kendaraan, nilai jual, nilai beli, jumlah merek) dan daftar kendaraan terbaru.
- **Data Kendaraan**: tambah, lihat, ubah, hapus, unggah foto kendaraan, serta pencarian/pengurutan tabel.
- **Pengaturan**:
  - Profil akun (nama, nama pengguna, email, nomor HP) dan ganti kata sandi.
  - Upload **favicon** yang disimpan di database sebagai **base64**.
  - **Pemeliharaan sistem** dengan log terminal: tombol **symlink storage** (`public/storage`), **update dari GitHub** (`git pull`, composer, migrasi, clear cache), **migrasi database**, **seed database**, dan **clear cache**.
- Semua alert dan konfirmasi memakai **SweetAlert2**.
- Kredensial demo hanya ditampilkan saat `APP_ENV=local`/`development`.

### REST API (Laravel Sanctum)
| Method | Endpoint | Keterangan |
| --- | --- | --- |
| `GET` | `/api/app/version` | Info versi terbaru & tautan unduhan APK (publik; bisa diberi `?version=26.12.3&version_code=261203`) |
| `GET` | `/api/captcha` | Mengambil `captcha_id` dan gambar captcha (base64) |
| `POST` | `/api/login` | Login (`identifier`, `password`, `captcha_id`, `captcha`) → `access_token` |
| `GET` | `/api/kendaraan` | Daftar kendaraan (terpaginasi) |
| `POST` | `/api/kendaraan` | Tambah kendaraan (multipart, termasuk `foto`) |
| `GET` | `/api/kendaraan/{id}` | Detail kendaraan |
| `PUT` | `/api/kendaraan/{id}` | Ubah kendaraan |
| `DELETE` | `/api/kendaraan/{id}` | Hapus kendaraan |
| `POST` | `/api/logout` | Mencabut token aktif |

Semua endpoint `/api/*` kecuali `/api/app/version` dilindungi middleware `app.version`:
klien wajib mengirim header `X-App-Version` (mis. `26.12.3`) dan `X-App-Version-Code`
(mis. `261203`). Versi lebih lama dari `ARMADA_ANDROID_MIN_VERSION` (default `26.12.3`)
atau tanpa header versi ditolak dengan **HTTP 426 Upgrade Required** berisi informasi
versi terbaru dan URL unduhan APK.

### Android (`mobile-app/`)
- **Alamat server tetap** `https://armada.mufind.net` (hardcoded, tidak dapat diubah pengguna; input manual alamat server sudah dihapus).
- **Logo sepeda motor** (adaptive icon + splash screen), tanpa logo Flutter.
- **Auto-update**: saat dibuka aplikasi memeriksa `GET /api/app/version`, lalu menampilkan dialog pembaruan; APK diunduh langsung dari dalam aplikasi (sesuai ABI `arm64-v8a`/`armeabi-v7a`) dan dipasang lewat pemasang paket Android. Tombol **Periksa pembaruan** juga tersedia di Pengaturan.
- **Blokir versi lama**: server menolak klien versi lama (HTTP 426) dan aplikasi menampilkan dialog pembaruan wajib yang tidak dapat ditutup sampai diperbarui.
- Login captcha, dashboard ringkasan, dan navigasi drawer (Dashboard, Data Kendaraan, Pengaturan, Keluar).
- CRUD kendaraan lengkap dengan unggah foto.
- Pencarian dengan filter **Nomor Polisi**, **Nomor Rangka**, **Nomor Mesin**, dan **Pabrikan**, lalu membuka **halaman detail kendaraan**.
- **Scan plat nomor lewat kamera**: teks pada pelat dibaca (OCR on-device Google ML Kit), dicocokkan dengan nomor polisi kendaraan, dan hasilnya ditampilkan detailnya.
- Build release ter-obfuscate (`--obfuscate --split-debug-info`), split per ABI: `armeabi-v7a` dan `arm64-v8a`, dengan aturan ProGuard/R8 yang menjaga komponen ML Kit agar tidak force close.

## Persyaratan

**Web**
- PHP **8.2+** dengan ekstensi umum Laravel (`pdo_mysql`, `mbstring`, `openssl`, `fileinfo`, `gd`/`imagick`, `curl`, `zip`)
- Composer 2
- MySQL / MariaDB
- Node.js 18+ dan npm (untuk build aset Vite; aset hasil build juga sudah tersedia di `public/build`)

**Android (opsional, untuk build APK)**
- Flutter 3.50+ / Dart 3.14+
- Android SDK (compileSdk 36) & JDK 17

## Tutorial Instalasi (Lokal / Development)

1. **Clone repositori**
   ```bash
   git clone https://github.com/aangwie/armada.git
   cd armada
   ```

2. **Install dependensi PHP**
   ```bash
   composer install
   ```

3. **Siapkan environment**
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```
   Sesuaikan koneksi database di `.env`, contoh:
   ```env
   APP_ENV=local
   APP_DEBUG=true
   APP_URL=http://127.0.0.1:8000

   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=armada
   DB_USERNAME=root
   DB_PASSWORD=
   ```
   Buat database `armada` terlebih dahulu (mis. `CREATE DATABASE armada;`).

4. **Migrasi & isi data awal**
   ```bash
   php artisan migrate --force
   php artisan db:seed --force
   ```
   `db:seed` aman dijalankan walau database masih kosong — migrasi akan dijalankan otomatis, lalu akun admin dan 10 data kendaraan contoh dibuat.

5. **Tautkan folder gambar & build aset**
   ```bash
   php artisan storage:link
   npm install
   npm run build
   ```
   `public/build` sudah di-commit ke repositori, jadi `npm run build` cukup dijalankan ulang bila mengubah CSS/JS di `resources/`.

6. **Jalankan aplikasi**
   ```bash
   php artisan serve --host=0.0.0.0 --port=8000
   ```
   Buka <http://127.0.0.1:8000>.

### Akun development

Tersedia setelah `db:seed`:

| Identitas | Nilai |
| --- | --- |
| Nama pengguna | `admin` |
| Email | `admin@armada.test` |
| Nomor HP | `08123456789` |
| Kata sandi | `admin123` |

> Blok kredensial hanya tampil di halaman login saat `APP_ENV=local`/`development`. **Segera ganti kata sandi dan kredensial ini di hosting (`APP_ENV=production`, `APP_DEBUG=false`).**

## Menghubungkan Aplikasi Android

Aplikasi Android Armada sudah terhubung tetap ke backend produksi:

- **Base URL**: `https://armada.mufind.net` (hardcoded di `mobile-app/lib/config.dart`, tidak ada lagi input alamat server manual).
- Koneksi memakai HTTPS (`usesCleartextTraffic="false"`).

Download APK release dari halaman [Releases](https://github.com/aangwie/armada/releases) atau langsung dari dalam aplikasi (auto-update):
- `app-arm64-v8a-release.apk` untuk perangkat 64-bit (umumnya HP modern)
- `app-armeabi-v7a-release.apk` untuk perangkat 32-bit

> Versi **26.12.2 dan sebelumnya tidak dapat lagi terhubung** ke backend: server menolak klien lama dengan HTTP 426, dan aplikasi menampilkan dialog pembaruan wajib. Pengguna versi lama perlu memasang APK v26.12.3 secara manual satu kali dari halaman Releases; setelah itu pembaruan berikutnya otomatis dari dalam aplikasi.

### Build ulang Android

Setiap perbaikan di sisi Android, naikkan nomor versi di `mobile-app/pubspec.yaml` (format `versi+versionCode`) **dan** konstanta `kAppVersion`/`kAppVersionCode` di `mobile-app/lib/config.dart` (misalnya `26.12.3+261203` → `26.12.4+261204`), lalu:

```bash
cd mobile-app
flutter pub get
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 \
  --obfuscate --split-debug-info=./debug-info
```

APK hasil build berada di `mobile-app/build/app/outputs/flutter-apk/`. Simbol debug tersimpan di `mobile-app/debug-info/` (tidak ikut ke git) untuk membaca stack trace dengan `flutter symbolize`.

### Versi minimum & pembaruan (backend)

- `config/armada.php` / `.env`: `ARMADA_ANDROID_MIN_VERSION`, `ARMADA_ANDROID_MIN_VERSION_CODE`, `ARMADA_ANDROID_LATEST_VERSION`, `ARMADA_ANDROID_LATEST_VERSION_CODE`, `ARMADA_ANDROID_RELEASE_TAG`, `ARMADA_GITHUB_REPO`, `ARMADA_UPDATE_CACHE_TTL` (opsional `ARMADA_GITHUB_TOKEN` untuk menghindari rate limit GitHub API).
- `GET /api/app/version` mengambil rilis terbaru dari GitHub Releases (di-cache) dan otomatis fallback ke konfigurasi bila GitHub tidak dapat diakses.
- Middleware `EnsureAndroidAppVersion` (`app.version`) menolak klien dengan header `X-App-Version` lebih lama dari versi minimum atau tanpa header dengan HTTP 426 + JSON info pembaruan.
- Setelah **push** kode terbaru, jalankan **Pengaturan → Update dari GitHub** di hosting agar middleware dan endpoint pembaruan aktif.

## Instalasi di Hosting

1. Upload/clone kode ke hosting (disarankan lewat Git), lalu arahkan **document root** domain ke folder `public/`.
2. Atur `.env` produksi: `APP_ENV=production`, `APP_DEBUG=false`, `APP_URL=https://domainanda.com`, dan kredensial database hosting.
3. Beri izin tulis pada `storage/` dan `bootstrap/cache/`.
4. Jalankan perintah berikut di terminal hosting (atau SSH):
   ```bash
   composer install --no-dev --optimize-autoloader
   php artisan key:generate --force
   php artisan migrate --force
   php artisan db:seed --force
   php artisan storage:link
   php artisan optimize:clear
   ```
5. Aset frontend hasil build (`public/build`) sudah tersedia di repositori sehingga tidak wajib menjalankan Node.js di hosting. Jika ingin build ulang: `npm install && npm run build`.
6. Setelah login sebagai admin, buka **Pengaturan → Pemeliharaan sistem** untuk menjalankan:
   - **Buat symlink storage** — memastikan `public/storage` mengarah ke `storage/app/public` agar foto kendaraan tampil (path gambar).
   - **Update dari GitHub** — `git fetch/pull` dari `main`, `composer install` bila ada perubahan, migrasi, dan clear cache; seluruh output tampil di **Log terminal**.
   - **Migrasi database**, **Seed database**, dan **Clear cache** — masing-masing menampilkan log terminal.
   - **Favicon aplikasi** — upload favicon (disimpan sebagai base64 di tabel `settings`).

## Pengujian

```bash
# Tes web/API (PHPUnit)
php artisan test

# Tes & analisis aplikasi Android
cd mobile-app
flutter analyze
flutter test
```

## Struktur Proyek Penting

```
app/Http/Controllers/     LoginController, DashboardController, KendaraanController,
                          PengaturanController, SystemController, AppVersionController
app/Http/Middleware/      EnsureAndroidAppVersion (blokir klien Android lama)
app/Support/              LoginCaptcha, AppVersion
config/armada.php         Versi minimum/terbaru Android & sumber rilis GitHub
app/Models/               User, Kendaraan, Setting
database/migrations/      Skema users, kendaraan, settings, cache, jobs, token Sanctum
database/seeders/         DatabaseSeeder, MigrateSeeder, KendaraanSeeder
resources/views/          layout, login, dashboard, armada, pengaturan
resources/css|js/         Tailwind CSS v4, SweetAlert2, DataTables
routes/                   web.php, api.php, channels.php
public/build/             Hasil build Vite (di-commit ke repositori)
mobile-app/               Aplikasi Android Flutter (lihat mobile-app/README.md)
```

## Lisensi

Proyek ini dibangun di atas [Laravel](https://laravel.com) dan dirilis di bawah lisensi MIT.
