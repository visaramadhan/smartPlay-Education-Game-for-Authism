# SmartPlay

SmartPlay adalah aplikasi Flutter pembelajaran interaktif untuk anak, dengan fitur materi belajar, mini game, coloring, aquarium, audio, serta backend sederhana untuk login, register, skor, dan riwayat aktivitas.

## Struktur Proyek

- `lib/` : kode utama aplikasi Flutter
- `assets/` : gambar, ikon, dan audio
- `server/` : backend Node.js + MongoDB
- `android/`, `web/`, `ios/`, `windows/`, `linux/`, `macos/` : konfigurasi platform Flutter

## Kebutuhan Software

Siapkan software berikut di laptop tujuan:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) versi stable
- Dart SDK bawaan Flutter
- [Git](https://git-scm.com/downloads)
- [Google Chrome](https://www.google.com/chrome/) untuk menjalankan versi web
- [Android Studio](https://developer.android.com/studio) untuk Android SDK, emulator, dan build APK
- Android SDK
- Android SDK Command-line Tools
- Android NDK `27.0.12077973`
- [Node.js LTS](https://nodejs.org/)
- npm bawaan Node.js

## Library Yang Digunakan

### Flutter

Dependency utama di `pubspec.yaml`:

- `provider`
- `shared_preferences`
- `audioplayers`
- `flutter_animate`
- `google_fonts`
- `http`

### Backend

Dependency utama di `server/package.json`:

- `express`
- `cors`
- `mongodb`

## Persiapan Folder

Sangat disarankan meletakkan project di folder tanpa spasi agar proses build Android lebih aman.

Contoh yang disarankan:

```text
C:\dev\smartPlay
```

Hindari contoh seperti:

```text
C:\Users\Nama Kamu\Documents\mobile app\smartPlay
```

## Cara Menjalankan Di Laptop Lain

### 1. Salin Project

Salin seluruh folder project `smartPlay` ke laptop lain, termasuk:

- folder `assets/`
- folder `lib/`
- folder `server/`
- file `pubspec.yaml`

### 2. Cek Flutter

Buka terminal di folder root project lalu jalankan:

```bash
flutter doctor
```

Jika ada komponen yang belum lengkap, selesaikan dulu sesuai petunjuk dari Flutter.

### 3. Install Dependency Flutter

Dari root project jalankan:

```bash
flutter pub get
```

### 4. Install Dependency Backend

Masuk ke folder backend:

```bash
cd server
npm install
```

### 5. Konfigurasi `.env` Backend

Backend sekarang membaca konfigurasi dari file `server/.env`.

File `.env` ini sengaja **tidak di-ignore**, jadi boleh ikut tersimpan bersama project.

Isi variabel yang dipakai:

```env
MONGODB_URI=isi-uri-mongodb-kamu
MONGODB_DB=smartplay
PORT=8080
CORS_ALLOWED_ORIGINS=http://localhost:3000,http://127.0.0.1:3000,http://localhost:5050,http://127.0.0.1:5050
CORS_ALLOWED_ORIGIN_REGEX=
```

Keterangan:

- `MONGODB_URI` : URI MongoDB Atlas atau MongoDB server kamu
- `MONGODB_DB` : nama database
- `PORT` : port backend lokal
- `CORS_ALLOWED_ORIGINS` : daftar origin frontend yang diizinkan, dipisah koma
- `CORS_ALLOWED_ORIGIN_REGEX` : opsional, dipakai jika ingin mengizinkan preview domain Vercel dengan pola regex

## Menjalankan Aplikasi Web

Dari root project jalankan:

```bash
flutter run -d chrome
```

Jika ada perubahan asset atau audio belum terbaca:

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

Lalu di browser lakukan:

- Hard refresh dengan `Ctrl + F5`
- Jika perlu, buka DevTools -> `Application` -> `Clear site data`

Catatan:

- Pada browser, audio biasanya baru aktif setelah ada interaksi pertama dari pengguna
- Jadi klik tombol/menu dulu jika background music atau efek suara belum terdengar saat halaman baru dibuka

## Menjalankan Aplikasi Android

### Kebutuhan Android

Pastikan Android Studio sudah menginstal:

- Android SDK
- Android SDK Platform
- Android SDK Build-Tools
- Android SDK Command-line Tools
- Android NDK `27.0.12077973`

### Jalankan di Emulator atau HP

Cek device yang tersedia:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

Jika ingin memilih device tertentu:

```bash
flutter run -d <device_id>
```

## Build APK Release

Jalankan perintah berikut dari root project:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Lokasi file hasil build:

```text
build\app\outputs\flutter-apk\app-release.apk
```

## Menjalankan Backend

Backend ada di folder `server/` dan berjalan di port `8080`.

Jalankan dengan:

```bash
cd server
npm start
```

Jika backend berhasil jalan, frontend akan bisa memakai fitur:

- register
- login
- simpan skor
- riwayat aktivitas

Backend sekarang memakai:

- `dotenv` untuk membaca `server/.env`
- allowlist CORS berbasis `CORS_ALLOWED_ORIGINS`
- regex opsional lewat `CORS_ALLOWED_ORIGIN_REGEX`

## Konfigurasi MongoDB

Backend membaca konfigurasi berikut:

- `MONGODB_URI`
- `MONGODB_DB`
- `PORT`

Jika ingin memakai database MongoDB milik sendiri, set environment variable sebelum menjalankan server.

Contoh di PowerShell:

```powershell
$env:MONGODB_URI="mongodb+srv://username:password@cluster.mongodb.net/smartplay?retryWrites=true&w=majority"
$env:MONGODB_DB="smartplay"
$env:PORT="8080"
npm start
```

Jika memakai file `.env`, kamu tidak perlu set environment variable manual lagi saat menjalankan lokal.

## CORS Yang Lebih Aman

Backend tidak lagi membuka akses ke semua origin.

CORS sekarang hanya mengizinkan:

- origin yang ada di `CORS_ALLOWED_ORIGINS`
- origin yang cocok dengan `CORS_ALLOWED_ORIGIN_REGEX`
- request tanpa origin seperti beberapa request server-to-server atau tool lokal

Contoh aman untuk lokal:

```env
CORS_ALLOWED_ORIGINS=http://localhost:5050,http://127.0.0.1:5050
CORS_ALLOWED_ORIGIN_REGEX=
```

Contoh jika ingin mengizinkan deployment production dan preview Vercel:

```env
CORS_ALLOWED_ORIGINS=https://smartplay-backend.vercel.app,https://smartplay-web.vercel.app
CORS_ALLOWED_ORIGIN_REGEX=^https://smartplay-web-[a-z0-9-]+\\.vercel\\.app$
```

Catatan:

- pakai exact origin di `CORS_ALLOWED_ORIGINS` untuk domain yang sudah pasti
- pakai regex hanya jika memang butuh preview deployment Vercel
- jangan gunakan regex yang terlalu longgar seperti mengizinkan semua `vercel.app`

## Alur Menjalankan Full Project

### Opsi 1: Jalankan Web + Backend

Terminal 1:

```bash
cd server
npm install
npm start
```

Terminal 2:

```bash
flutter pub get
flutter run -d chrome
```

### Opsi 2: Jalankan Android + Backend

Terminal 1:

```bash
cd server
npm start
```

Terminal 2:

```bash
flutter pub get
flutter run
```

## Troubleshooting

### 1. Audio Tidak Bunyi di Chrome

Coba langkah berikut:

- klik menu atau layar terlebih dahulu
- lakukan `Ctrl + F5`
- bersihkan cache browser melalui `Application -> Clear site data`
- jalankan ulang:

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

### 2. Asset Baru Tidak Muncul

Pastikan file benar-benar ada di folder `assets/`, lalu jalankan:

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

### 3. Login atau Register Gagal

Periksa hal berikut:

- backend `npm start` sedang berjalan
- port `8080` tidak dipakai aplikasi lain
- MongoDB URI valid
- laptop punya koneksi internet jika memakai MongoDB Atlas

### 4. Build APK Gagal

Periksa hal berikut:

- Android NDK `27.0.12077973` sudah terpasang
- project disimpan di folder tanpa spasi
- `flutter doctor` tidak menunjukkan error penting

### 5. Cek Kondisi Project

Gunakan perintah berikut:

```bash
flutter doctor -v
flutter analyze
```

## Ringkasan Perintah Penting

### Flutter

```bash
flutter pub get
flutter run -d chrome
flutter run
flutter build apk --release
flutter build web --release
flutter clean
flutter analyze
```

### Backend

```bash
cd server
npm install
npm start
```

### Vercel CLI

Install Vercel CLI:

```bash
npm install -g vercel
```

Login:

```bash
vercel login
```

Deploy dari folder backend:

```bash
cd server
vercel
```

Deploy production:

```bash
cd server
vercel --prod
```

Atau pakai script npm:

```bash
cd server
npm run vercel:deploy
npm run vercel:deploy:prod
```

## Deploy Backend Lewat Vercel CLI

Langkah lengkap:

1. Install Vercel CLI:

```bash
npm install -g vercel
```

2. Login ke Vercel:

```bash
vercel login
```

3. Masuk ke folder backend:

```bash
cd server
```

4. Pastikan file `.env` lokal sudah benar untuk testing lokal

5. Jalankan deploy pertama:

```bash
vercel
```

6. Saat diminta setup:

- pilih account Vercel kamu
- konfirmasi folder saat ini adalah project yang akan di-deploy
- gunakan konfigurasi yang terdeteksi

7. Tambahkan environment variable di Vercel Dashboard:

- `MONGODB_URI`
- `MONGODB_DB`
- jika perlu, `CORS_ALLOWED_ORIGINS`
- jika perlu, `CORS_ALLOWED_ORIGIN_REGEX`

8. Deploy production:

```bash
vercel --prod
```

9. Uji endpoint:

```text
https://nama-project-kamu.vercel.app/health
```

10. Jalankan Flutter dengan backend Vercel:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://nama-project-kamu.vercel.app
```

Atau build web release:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://nama-project-kamu.vercel.app
```

## Catatan Tambahan

- Frontend saat ini memakai API lokal `http://127.0.0.1:8080`
- Artinya backend dan aplikasi sebaiknya dijalankan pada laptop yang sama jika belum mengganti alamat API
- Jika ingin dipindah ke server online, ubah alamat base URL API pada kode aplikasi
