#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Pilih SATU skenario di bawah (atau buat versi kalian sendiri, jelaskan di README.md):
#   1. Backup otomatis terjadwal
#   2. Log rotation & cleanup
#   3. Health check periodik
#
# Skenario yang di pilih : Skeaario 2. Log rotation & cleanup
#
# Skeleton ini memberi kerangka umum. Isi TODO sesuai skenario pilihan kelompok.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# TODO 1: implementasikan skenario otomasi yang kalian pilih di sini.
# Contoh skenario Backup:
#   SOURCE_DIR="/data/penting"
#   BACKUP_DIR="/data/backup"
#   mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"
#   cp -r "$SOURCE_DIR"/* "$BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S)/" 2>/dev/null || true
#   log "Backup selesai ke $BACKUP_DIR"
#
# Contoh skenario Log Rotation:
#   LOG_DIR="/var/log/aplikasi"
#   find "$LOG_DIR" -type f -mtime +7 -exec rm {} \;
#   log "Log lebih dari 7 hari dibersihkan"
#
# Contoh skenario Health Check:
#   while true; do
#     if ! curl -sf http://localhost:8000/health > /dev/null; then
#       log "PERINGATAN: service tidak merespons!"
#     else
#       log "Service sehat"
#     fi
#     sleep 30
#   done

APP_LOG_DIR="/var/log/aplikasi"
ARCHIVE_DIR="/var/log/aplikasi/archive"
AUTOMATION_LOG="/var/log/automation/log-rotate.log"

log "Mempersiapkan struktur direktori log aplikasi dan arsip..."
mkdir -p "$APP_LOG_DIR" "$ARCHIVE_DIR" "$(dirname "$AUTOMATION_LOG")"

log "Membuat dummy file log untuk pengujian rotasi..."
echo "[INFO] Application active log entry" > "$APP_LOG_DIR/app-current.log"
echo "[INFO] Old log entry 1" > "$APP_LOG_DIR/app-20261201.log"
echo "[INFO] Old log entry 2" > "$APP_LOG_DIR/system-20261201.log"
touch -d "10 minutes ago" "$APP_LOG_DIR/app-20261201.log" "$APP_LOG_DIR/system-20261201.log"

log "Membuat script eksekutor Log Rotation (/usr/local/bin/run-log-rotate.sh)..."
cat << 'EOF' > /usr/local/bin/run-log-rotate.sh
#!/bin/bash
set -euo pipefail

APP_LOG_DIR="/var/log/aplikasi"
ARCHIVE_DIR="/var/log/aplikasi/archive"
AUTOMATION_LOG="/var/log/automation/log-rotate.log"
TIMESTAMP=$(date +'%Y%m%d_%H%M%S')

FOUND_LOGS=$(find "$APP_LOG_DIR" -maxdepth 1 -type f -name "*.log" -mmin +5)

if [ -n "$FOUND_LOGS" ]; then
    ARCHIVE_FILE="${ARCHIVE_DIR}/log_archive_${TIMESTAMP}.tar.gz"
    tar -czf "$ARCHIVE_FILE" -C "$APP_LOG_DIR" $(echo "$FOUND_LOGS" | xargs -n1 basename)
    echo "$FOUND_LOGS" | xargs rm -f
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] SUCCESS: Log tua diarsip ke $ARCHIVE_FILE dan dibersihkan dari $APP_LOG_DIR" >> "$AUTOMATION_LOG"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: Tidak ada file log yang memenuhi kriteria rotasi." >> "$AUTOMATION_LOG"
fi
EOF

chmod +x /usr/local/bin/run-log-rotate.sh

log "Mengonfigurasi Cron Job untuk menjalankan Log Rotation otomatis tiap 1 menit..."
echo "* * * * * root /usr/local/bin/run-log-rotate.sh" > /etc/cron.d/log-rotate-cron
chmod 0644 /etc/cron.d/log-rotate-cron

log "Menjalankan eksekusi Log Rotation pertama kali..."
/usr/local/bin/run-log-rotate.sh

log "TODO: Log rotation & cleanup skenario  selesai"

log "Provisioning selesai"

# Jaga container tetap hidup agar bisa diamati (hapus baris ini jika skenario
# kalian memang dimaksudkan untuk exit setelah selesai, mis. one-shot backup).
tail -f /dev/null
