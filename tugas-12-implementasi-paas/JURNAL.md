# Jurnal Pengerjaan Tugas 12 — Implementasi PaaS

## Informasi Umum
- **Kelompok:** Kelompok PaperX
- **Platform PaaS:** PythonAnywhere (Paket Beginner / Gratis)
- **URL Publik:** https://baduyut.pythonanywhere.com
- **Endpoint Health Check:** https://baduyut.pythonanywhere.com/health
- **Tanggal Deployment:** 29–30 Desember 2026

## Langkah Konfigurasi & Deployment
1. **Persiapan Kode Aplikasi (`app.py`)**
   - Melengkapi template HTML di `app/app.py` untuk menampilkan nama kelompok (`Kelompok PaperX`), status aplikasi, waktu server (UTC), dan daftar anggota kelompok.
   - Menyesuaikan endpoint `/health` agar mengembalikan JSON status kesehatan service dengan nama `"PaperX PaaS Demo"`.
2. **Pembuatan Web App di PythonAnywhere**
   - Membuat akun gratis (Beginner) di PythonAnywhere tanpa memerlukan kartu kredit.
   - Membuat web app baru dengan konfigurasi manual menggunakan **Python 3.12** yang menghasilkan domain publik `baduyut.pythonanywhere.com`.
3. **Unggah Kode & Konfigurasi Direktori**
   - Melalui menu **Files** (`/home/baduyut`), membuat file `app.py` dan menyalin kode aplikasi Flask kelompok.
   - Pada tab **Web**, mengatur **Source code** ke `/home/baduyut` dan **Working directory** ke `/home/baduyut/`.
4. **Konfigurasi WSGI**
   - Mengedit file `/var/www/baduyut_pythonanywhere_com_wsgi.py` agar mengimpor objek `app` dari `/home/baduyut/app.py` sebagai `application`.
5. **Reload & Pengujian**
   - Menekan tombol **Reload baduyut.pythonanywhere.com** pada tab **Web**.
   - Memverifikasi server log (`baduyut.pythonanywhere.com.server.log`) untuk memastikan uWSGI 2.0.28 berjalan normal tanpa error.
   - Menguji halaman utama (`/`) dan endpoint `/health` melalui browser.

## Kendala & Solusi
1. **Kendala Verifikasi Kartu di Render**
   - *Masalah:* Saat mencoba *deploy* ke paket *Free* di Render, sistem tetap meminta verifikasi kartu pembayaran.
   - *Solusi:* Beralih ke **PythonAnywhere** (paket Beginner) yang tidak membutuhkan kartu kredit dan direkomendasikan dalam instruksi tugas.
2. **Folder `mysite` / `flask_app.py` Tidak Tersedia Otomatis**
   - *Masalah:* Setelah membuat web app di PythonAnywhere, folder default `mysite` tidak muncul di menu **Files** dan kolom *Source code* masih kosong.
   - *Solusi:* Membuat file `app.py` langsung di `/home/baduyut/`, mengisi *Source code* dengan `/home/baduyut`, dan mengarahkan file WSGI secara manual ke `from app import app as application`.
3. **Penyesuaian Variabel Template & Nama Service**
   - *Masalah:* Pada draf awal `app.py`, variabel di `HTML_TEMPLATE` sempat tidak sinkron dengan parameter `render_template_string` dan nama *service* di `/health` masih menggunakan nama proyek sebelumnya.
   - *Solusi:* Memperbaiki variabel menjadi `{{ nama_kelompok }}` dan mengubah `"service"` menjadi `"PaperX PaaS Demo"`.

## Bukti Dokumentasi (`bukti/`)
- `01-konfigurasi-pythonanywhere.png` — Dashboard tab Web PythonAnywhere (Python 3.12, Source code, WSGI, dan status aktif).
- `02-file-wsgi.png` — Isi konfigurasi `/var/www/baduyut_pythonanywhere_com_wsgi.py`.
- `03-daftar-file.png` — Daftar file di direktori `/home/baduyut` yang menunjukkan keberadaan `app.py`.
- `04-log-server.pdf` — Log server uWSGI 2.0.28 yang berjalan normal tanpa error.
- `05-app-live.png` — Tampilan halaman utama `https://baduyut.pythonanywhere.com/`.
- `06-endpoint-health.png` — Tampilan respons JSON dari `https://baduyut.pythonanywhere.com/health`.

## Pembagian Kerja Kelompok
- **Habhindra Dzaky Alghifary (103072400095):** Infrastruktur & PaaS Deployment
- **Rizqullah Izzul Ibad Gheaz (103072400033):** Application Developer & QA
- **Efran Gustine Yulianto (103072400046):** Analyst & Documentation
