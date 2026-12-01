## Analisis
**Kelompok:** PaperRex

| Nama | NIM | Kontribusi |
|---|---|---|
| Habhindra Dzaky Alghifary | 103072400095 | Setup Infrastruktur & Load Tester |
| Rizqullah Izzul Ibad Gheaz | 103072400033 | Eksekusi Skenario Uji & Pengumpulan Bukti |
| Efran Gustine Yulianto | 103072400046 | Penulisan Analisis, Jurnal & Finalisasi Repo |

### 1. Bukti Distribusi Beban (Load Test Horizontal)
Berdasarkan hasil pengujian `load_test.py` (300 request, concurrency 30) melalui Nginx (`http://localhost:8080/`):
- **Horizontal 3 instance (`app1`–`app3`):**
  - Fase awal (`fase_a_load_test_awal.txt`, selesai dalam `1.16 detik`): `app1` = 100 request (33,33%), `app2` = 100 request (33,33%), `app3` = 100 request (33,33%).
  - Pengujian utama (`01_horizontal_3_instance.txt`, selesai dalam `4.69 detik`): `app1` = 100 request (33,33%), `app2` = 100 request (33,33%), `app3` = 100 request (33,33%).
- **Scale-up ke 4 instance (`app1`–`app4`, `03_horizontal_4_instance.txt`, selesai dalam `1.60 detik`):**
  - `app1` = 75 request (25,00%), `app2` = 75 request (25,00%), `app3` = 75 request (25,00%), `app4` = 75 request (25,00%).

### 2. Perbandingan Horizontal Scaling (3–4 Instance) vs Vertical Scaling (1 Instance Besar)
- **Kecepatan pada uji 300 request:** Vertical scaling (`04_vertical_scaling.txt`, `app1_large` dengan limit `cpus: "2.0"` dan `memory: 1G`) selesai dalam `1.32 detik`, sedikit lebih cepat dari horizontal 4 instance (`1.60 detik`) dan lebih cepat dari uji utama horizontal 3 instance (`4.69 detik`).
- **Ketangguhan untuk *thundering herd* (TicketGo):** **Horizontal scaling lebih tangguh** untuk lonjakan trafik besar seperti penjualan tiket TicketGo karena beban terbagi ke beberapa instance (misalnya 75 request per instance pada 4 node) dan tidak bergantung pada satu proses/node tunggal. Jika satu instance bermasalah atau dihentikan (seperti saat `app2` dihentikan pada uji 1.500 request di `02_failover_stop_app2.txt` dan `02_nginx_failover_log.txt`, selesai dalam `7.07 detik` dengan `app1`: 560, `app3`: 560, `app2`: 380), instance lain tetap melayani permintaan, sedangkan vertical scaling tetap memiliki *single point of failure* dan batas kapasitas satu mesin.

### 3. Keterbatasan Simulasi Dibanding Auto-Scaling Cloud Nyata
- **Manual vs Otomatis Berbasis Metrik:** Pada simulasi Docker Compose ini, penambahan instance (`app4`) dan pembaruan daftar backend di `nginx/nginx.conf` serta `depends_on` di `docker-compose.yml` dilakukan secara manual dan statis. Pada layanan cloud sungguhan seperti *AWS Auto Scaling Group*, penambahan (*scale-out*) maupun pengurangan (*scale-in*) instance berjalan otomatis berdasarkan metrik real-time (seperti utilisasi CPU, memori, atau jumlah request/RPS) tanpa intervensi manual.
- **Komponen yang dibutuhkan untuk otomatisasi:**
  - **Metric collector:** Mengumpulkan metrik beban secara berkala dari tiap instance (CPU, memori, latensi, jumlah request).
  - **Auto-scaler:** Menilai metrik terhadap ambang batas (*threshold*) untuk memicu penambahan atau pengurangan instance secara otomatis.
  - **Health check & service discovery dinamis:** Memeriksa kesehatan instance agar node yang gagal tidak menerima trafik, serta memperbarui daftar backend load balancer secara otomatis saat instance baru aktif atau dihapus.