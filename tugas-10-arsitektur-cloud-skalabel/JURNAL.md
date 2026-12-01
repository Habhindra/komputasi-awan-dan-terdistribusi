# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance

- **Konfigurasi Nginx & Docker Compose:**
  - Pada skenario horizontal (`docker-compose.yml` dan `nginx/nginx.conf`), Nginx (`nginx:alpine` di port `8080:80`) bertindak sebagai *reverse proxy* dan *load balancer* menggunakan blok `upstream app_backend` (default *round-robin*) ke port `8000` pada instance aplikasi (`app1`, `app2`, `app3`, lalu ditambah `app4` saat *scale-up*).
  - Setiap instance menjalankan `python3 app.py` (`ThreadingHTTPServer` dengan jeda simulasi `time.sleep(0.05)` per request `GET /`) dan membaca variabel lingkungan `INSTANCE_ID` serta `PORT=8000`.
  - Pada skenario *vertical scaling* (`docker-compose.vertical.yml` dan `nginx/nginx.vertical.conf`), Nginx mengarahkan lalu lintas ke satu instance besar (`app1` dengan `INSTANCE_ID=app1_large`) yang dibatasi `cpus: "2.0"` dan `memory: 1G` melalui `deploy.resources.limits`.
- **Kendala saat konfigurasi upstream & pengujian:**
  - Saat melakukan *scale-up* ke 4 instance, blok `upstream app_backend` pada `nginx/nginx.conf` dan daftar `depends_on` pada `docker-compose.yml` perlu diperbarui agar menyertakan `app4:8000` dan `app4` sebelum *container* dijalankan ulang.
  - Pada pengujian *failover* saat `app2` dihentikan (`02_failover_stop_app2.txt` dan `02_nginx_failover_log.txt`), beban 1.500 request (concurrency 30) selesai dalam `7.07 detik` dengan distribusi `app1: 560 request`, `app3: 560 request`, dan `app2: 380 request` (tercatat sebelum `app2` berhenti/saat transisi *failover*), sementara log Nginx menunjukkan respons `200` terus mengalir selama pengujian berlangsung.

## Hasil Load Test Horizontal (3 instance)

- **Status container (`01_docker_ps_3_instance.txt` / `fase_a_docker_ps.txt`):** `app1-1`, `app2-1`, `app3-1` (`python3 app.py`) dan `nginx-1` (`nginx:alpine`, `0.0.0.0:8080->80/tcp`) berstatus `Up`.
- **Distribusi request per instance (`01_horizontal_3_instance.txt` — 300 request, concurrency 30, durasi `4.69 detik`):**
  - `app1`: 100 request (33,33%)
  - `app2`: 100 request (33,33%)
  - `app3`: 100 request (33,33%)
  - *(Catatan fase awal `fase_a_load_test_awal.txt`: 300 request, concurrency 30, selesai dalam `1.16 detik` dengan distribusi `app1: 100`, `app2: 100`, `app3: 100`.)*

## Hasil Setelah Scale-up (4 instance)

- **Status container (`03_docker_ps_4_instance.txt`):** Bertambah `app4-1` bersama `app1-1`, `app2-1`, `app3-1`, dan `nginx-1` dalam status `Up`.
- **Distribusi request per instance (`03_horizontal_4_instance.txt` — 300 request, concurrency 30, durasi `1.60 detik`):**
  - `app1`: 75 request (25,00%)
  - `app2`: 75 request (25,00%)
  - `app3`: 75 request (25,00%)
  - `app4`: 75 request (25,00%)
  - Dibandingkan kondisi 3 instance pada pengujian utama (`4.69 detik`, 100 request/instance), penambahan instance ke-4 membagi beban lebih merata menjadi 75 request per instance dan mempercepat waktu penyelesaian pengujian.

## Hasil Vertical Scaling (1 instance besar)

- **Konfigurasi & resource (`docker-compose.vertical.yml` & `04_docker_stats_vertical.txt`):** Satu instance `app1` (`INSTANCE_ID=app1_large`) dengan limit `cpus: "2.0"` dan `memory: 1G` (`MEM USAGE / LIMIT` tercatat `18.05MiB / 1GiB` atau `1.76%`, `CPU %` `0.02%`; `nginx-1` tercatat `6.043MiB / 2.773GiB` atau `0.21%`, `CPU %` `0.00%`).
- **Hasil load test (`04_vertical_scaling.txt` — 300 request, concurrency 30, durasi `1.32 detik`):**
  - `app1_large`: 300 request (100,00%)
- **Latensi/kegagalan dibanding horizontal:** Untuk beban 300 request dengan concurrency 30, total waktu selesai `1.32 detik` sedikit lebih cepat dibanding horizontal 4 instance (`1.60 detik`) dan jauh lebih cepat dari `01_horizontal_3_instance.txt` (`4.69 detik`), tanpa kegagalan pada uji 300 request ini. Namun seluruh beban ditumpukan pada satu *instance* (`app1_large`), sehingga tetap menjadi *single point of failure* jika *instance* tersebut down atau kehabisan kapasitas saat lonjakan trafik jauh lebih besar.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

## Log Penggunaan AI (Level 2)

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 02-12-2026 | Gemini | Menanyakan poin perbandingan horizontal scaling, vertical scaling, scale-up, serta failover untuk tugas 10 | Memberikan poin-poin utama perbandingan antar skenario, catatan saat failover, dan perbedaan simulasi manual dengan auto-scaling di cloud | Diverifikasi kembali berdasarkan data pada file di folder `bukti/` dan `nginx/`, lalu dirangkai ulang dengan bahasa sendiri sesuai hasil pengujian |