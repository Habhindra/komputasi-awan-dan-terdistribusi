## Analisis

| Nama | NIM | Kontribusi |
|---|---|---|
| Habhindra Dzaky Alghifary | 103072400095 | Infrastruktur & Script Engineer |
| Rizqullah Izzul Ibad Gheaz | 103072400033 | Docker Specialist & QA |
| Efran Gustine Yulianto | 103072400046 | Analyst |

### 1. Mengapa Skenario Ini Termasuk IaaS (Bukan PaaS atau SaaS)
Simulasi server Linux kustom berbasis `ubuntu:22.04` dengan skrip `provision.sh` (`provision_2.sh`), `cron`, `tar`, dan `gzip` termasuk dalam model **Infrastructure as a Service (IaaS)** karena penyedia infrastruktur hanya menyediakan lapisan komputasi dan lingkungan dasar (direpresentasikan oleh base image `ubuntu:22.04` dan *entrypoint* startup), sedangkan **tim pengelola bertanggung jawab penuh atas instalasi paket pendukung (`cron`, `tar`, `gzip`, `procps`), pembuatan direktori log/arsip, penulisan skrip rotasi (`/usr/local/bin/run-log-rotate.sh`), konfigurasi jadwal cron (`/etc/cron.d/log-rotate-cron`), serta pengoperasian daemon `cron`**[cite: 14, 15, 17].

Perbedaan tanggung jawab utama antarmodel layanan cloud:
- **IaaS**: Tim mengelola OS/lingkungan runtime, utilitas sistem, penjadwalan tugas, dan skrip otomasi; penyedia infrastruktur menyediakan komputasi/virtualisasi dasar.
- **PaaS**: Penyedia platform mengelola OS, runtime, dan penjadwalan/orkestrasi layanan; pengguna cukup mengunggah dan menjalankan aplikasi.
- **SaaS**: Penyedia mengelola seluruh infrastruktur, runtime, dan aplikasi secara penuh; pengguna langsung memakai layanan yang tersedia.

### 2. Perbedaan Docker Container vs. VM Sungguhan dan Batas Simulasi Docker
Meskipun `Dockerfile` menggunakan base image penuh `ubuntu:22.04` dan `ENTRYPOINT ["./provision.sh"]` untuk meniru *user-data script* saat VM menyala[cite: 14], **Docker container bukan virtualisasi penuh**:
- **Isolasi Kernel**: VM sungguhan (melalui hypervisor) menjalankan **kernel OS tamu sendiri** secara terisolasi penuh dari host. Sebaliknya, Docker container **berbagi kernel dengan OS host** dan mengisolasi proses, sistem berkas, dan ruang nama menggunakan fitur kernel Linux (*namespaces* dan *cgroups*).
- **Overhead & Kecepatan**: Container tidak melakukan *boot* kernel terpisah sehingga lebih ringan dan cepat menyala dibanding VM penuh.
- **Kecocokan Use Case**: Container cocok untuk tugas otomasi terjadwal (*cron*/*batch*), *worker*, layanan mikro, dan pengujian portabel. VM sungguhan lebih sesuai untuk kebutuhan isolasi keamanan ketat di level kernel, sistem operasi yang berbeda dari host, atau manajemen infrastruktur virtualisasi penuh.

**Kapan simulasi Docker tidak cukup merepresentasikan IaaS asli**:
Simulasi Docker tidak cukup ketika aplikasi atau kebijakan perusahaan membutuhkan **kernel Linux kustom** (modul/parameter kernel tersendiri), **sistem operasi tamu dengan jenis kernel berbeda dari host**, isolasi batas virtualisasi hypervisor yang ketat antar-*tenant*, atau fitur infrastruktur tingkat VM seperti *virtual network/VPC*, *block volume* terpisah, dan *snapshot* VM.

### 3. Estimasi Kasar VM Cloud (AWS EC2 `t2.micro`) dan Biaya di Luar Free Tier
Untuk menjalankan skrip otomasi ringan seperti rotasi log terjadwal (`cron`, `tar`, `gzip`) pada skala kecil/pengujian, instance **AWS EC2 `t2.micro`** (1 vCPU, 1 GiB RAM) sudah mencukupi.

- **Batas Free Tier**: Pada skema *Free Tier* berbasis jam komputasi, AWS menyediakan kuota **750 jam/bulan** untuk instance `t2.micro` (cukup untuk 1 instance aktif penuh selama sebulan), ditambah kuota penyimpanan EBS tertentu sesuai ketentuan paket akun yang berlaku saat pendaftaran.
- **Biaya di luar Free Tier**: Tarif *On-Demand* Linux `t2.micro` pada region `us-east-1` berada di kisaran **$0,0116 per jam** (sekitar **~$8,47/bulan** untuk ~730 jam pemakaian penuh, bervariasi tergantung region). Biaya aktual di luar batas gratis dapat bertambah jika ada pemakaian penyimpanan EBS tambahan, *snapshot*, transfer data keluar (*data transfer out*), atau pajak.