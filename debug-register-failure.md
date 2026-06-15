# [OPEN] Debug Session: register-failure

## Ringkasan Gejala
- Pengguna gagal melakukan register dari aplikasi SmartPlay.
- Fitur auth Flutter sudah terhubung ke backend lokal `http://127.0.0.1:8080`.
- Backend belum berhasil online karena koneksi ke MongoDB Atlas gagal.

## Hipotesis
1. Backend auth tidak berjalan di port `8080`, sehingga request register dari Flutter gagal sebelum mencapai API.
2. Backend berjalan, tetapi koneksi MongoDB Atlas gagal sehingga endpoint `/auth/register` mengembalikan error internal.
3. Host `127.0.0.1` tidak cocok untuk platform yang dipakai pengguna, sehingga Flutter tidak dapat menjangkau backend lokal.
4. Validasi input register di UI gagal dan menahan request sebelum dikirim ke backend.

## Bukti Awal
- Saat menjalankan backend Node, proses berhenti dengan error:
  - `Gagal terhubung ke MongoDB Atlas.`
  - `Error: queryTxt ETIMEOUT cluster0.vnkh9ov.mongodb.net`
- Saat mengecek `http://127.0.0.1:8080/health`, server tidak merespons karena proses backend belum berhasil start.
- Hasil validasi DNS:
  - `SRV` untuk `_mongodb._tcp.cluster0.vnkh9ov.mongodb.net` berhasil dan mengembalikan tiga host shard.
  - `TXT` untuk `cluster0.vnkh9ov.mongodb.net` timeout.
- Hasil uji koneksi langsung ke tiga host shard dengan URI `mongodb://...` berhasil (`ok`).

## Langkah Berikutnya
- Ganti backend ke URI `mongodb://` tiga-host agar tidak bergantung pada `TXT` record.
- Jalankan ulang backend, verifikasi `/health`, lalu uji register dari aplikasi.
- Jika backend berhasil online, verifikasi ulang register dari Flutter.
