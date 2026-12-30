## Anggota Kelompok

| Nama | NIM | Kontribusi |
| ----- | ----- | ----- |
| Habhindra Dzaky Alghifary | 103072400095 | Infrastruktur & PaaS Deployment |
| Rizqullah Izzul Ibad Gheaz | 103072400033 | Application Developer & QA |
| Efran Gustine Yulianto | 103072400046 | Analyst & Documentation |

## Informasi Deployment

- **Platform PaaS:** PythonAnywhere (Free Beginner Account)
- **URL Publik Aplikasi:** https://baduyut.pythonanywhere.com
- **Endpoint Health Check:** https://baduyut.pythonanywhere.com/health
- **Versi Runtime:** Python 3.12 (uWSGI 2.0.28)

### Bukti Deployment
- Konfigurasi Dashboard Web: `bukti/01-konfigurasi-pythonanywhere.png`
- Konfigurasi WSGI: `bukti/02-file-wsgi.png`
- Daftar File di `/home/baduyut`: `bukti/03-daftar-file.png`
- Log Server uWSGI: `bukti/04-log-server.pdf`
- Tampilan Aplikasi Aktif: `bukti/05-app-live.png`
- Tampilan Endpoint `/health`: `bukti/06-endpoint-health.png`

## 1. Perbandingan Tanggung Jawab: PaaS vs. IaaS

Pada **Tugas 11 (IaaS)**, kami mengelola sendiri lingkungan Linux kustom (`ubuntu:22.04`), instalasi paket sistem (`cron`, `tar`, `gzip`), skrip otomasi, hingga konfigurasi layanan secara manual. Sebaliknya, pada **Tugas 12 (PaaS)** menggunakan **PythonAnywhere**, sebagian besar lapisan infrastruktur ditangani otomatis oleh penyedia platform.

| Komponen / Lapisan | IaaS (Tugas 11 - VM / Kontainer Kustom) | PaaS (Tugas 12 - PythonAnywhere) | Penanggung Jawab di PaaS |
| --- | --- | --- | --- |
| **Patching OS & Kernel** | Dikelola & diperbarui manual (`apt update/upgrade`) | Dikelola otomatis oleh platform (Linux Ubuntu 22.04) | Penyedia PaaS |
| **Web Server / WSGI** | Konfigurasi manual web server / reverse proxy | Otomatis disediakan via **uWSGI 2.0.28** | Penyedia PaaS |
| **Konfigurasi Port & Routing** | Buka port firewall & atur routing manual | Diarahkan otomatis via UNIX socket ke domain publik | Penyedia PaaS |
| **TLS / HTTPS** | Pasang & perbarui sertifikat SSL manual | Sertifikat SSL/TLS otomatis aktif pada domain | Penyedia PaaS |
| **Kode Aplikasi & WSGI** | Dikelola sendiri | Dikelola sendiri (`app.py`, file WSGI) | Developer (Kelompok) |
| **Data & Konfigurasi Env** | Dikelola sendiri | Dikelola sendiri di direktori `/home/baduyut` | Developer (Kelompok) |

Dengan model *Shared Responsibility* pada PaaS, fokus utama tim kami cukup pada **kode aplikasi (`app.py`) dan file WSGI**, sementara operasional sistem operasi, web server uWSGI, jaringan, hingga keamanan infrastruktur dasar sepenuhnya menjadi tanggung jawab penyedia platform.

## 2. Mengapa Skenario Ini Termasuk PaaS (Bukan IaaS atau SaaS)

Implementasi web *service* Flask menggunakan **PythonAnywhere** termasuk model **Platform as a Service (PaaS)** karena:
- **PaaS:** Penyedia platform menyediakan *runtime* Python 3.12, server uWSGI, routing HTTPS, dan domain publik secara otomatis. Tim kami cukup mengunggah kode (`app.py`) dan mengatur *pointer* WSGI.
- **Perbedaannya dengan IaaS:** Tim tidak perlu membuat atau mengonfigurasi VM, *operating system*, *firewall*, maupun *daemon* sistem secara manual.
- **Perbedaannya dengan SaaS:** Tim masih membangun, memodifikasi, dan men-*deploy* kode aplikasi sendiri, bukan sekadar memakai aplikasi jadi yang disediakan vendor.

## 3. Kasus Penggunaan Library Sistem Operasi Khusus

Jika suatu aplikasi membutuhkan **library sistem operasi khusus**—seperti driver GPU/CUDA, modul kernel kustom, atau dependensi C tingkat rendah yang tidak tersedia pada *environment* standar PaaS—proses *build* dan *deployment* di PaaS biasanya akan gagal karena pengguna tidak memiliki hak akses `root` untuk menginstal paket OS secara bebas.

Dalam kondisi tersebut, pendekatan **IaaS atau kontainer kustom (Tugas 11)** lebih tepat digunakan karena memberikan kontrol penuh atas sistem operasi, `Dockerfile`, dan dependensi tingkat sistem sehingga seluruh paket atau driver khusus dapat dipasang sesuai kebutuhan aplikasi.
