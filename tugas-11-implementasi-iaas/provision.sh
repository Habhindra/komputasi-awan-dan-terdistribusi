#!/bin/bash
set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

APP_LOG_DIR="/var/log/aplikasi"
ARCHIVE_DIR="/var/log/aplikasi/archive"
AUTOMATION_LOG="/var/log/automation/log-rotate.log"

log "Mempersiapkan struktur direktori log aplikasi dan arsip..."
mkdir -p "$APP_LOG_DIR" "$ARCHIVE_DIR" "$(dirname "$AUTOMATION_LOG")"
touch "$AUTOMATION_LOG"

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

mapfile -t FOUND_LOGS < <(find "$APP_LOG_DIR" -maxdepth 1 -type f -name "*.log" -mmin +5 | sort)

if [ "${#FOUND_LOGS[@]}" -gt 0 ]; then
    ARCHIVE_FILE="${ARCHIVE_DIR}/log_archive_${TIMESTAMP}.tar.gz"
    BASENAMES=()
    for f in "${FOUND_LOGS[@]}"; do
        BASENAMES+=("$(basename "$f")")
    done

    tar -czf "$ARCHIVE_FILE" -C "$APP_LOG_DIR" "${BASENAMES[@]}"
    rm -f "${FOUND_LOGS[@]}"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] SUCCESS: Log tua diarsip ke $ARCHIVE_FILE dan dibersihkan dari $APP_LOG_DIR" >> "$AUTOMATION_LOG"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: Tidak ada file log yang memenuhi kriteria rotasi." >> "$AUTOMATION_LOG"
fi
EOF

chmod +x /usr/local/bin/run-log-rotate.sh

log "Mengonfigurasi Cron Job untuk menjalankan Log Rotation otomatis tiap 1 menit..."
cat << 'EOF' > /etc/cron.d/log-rotate-cron
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
* * * * * root /usr/local/bin/run-log-rotate.sh >> /var/log/automation/cron-runner.log 2>&1
EOF
chmod 0644 /etc/cron.d/log-rotate-cron

log "Menjalankan daemon cron..."
service cron start

log "Menjalankan eksekusi Log Rotation pertama kali..."
/usr/local/bin/run-log-rotate.sh

log "Skenario Log rotation & cleanup selesai diinisialisasi"
log "Provisioning selesai"

tail -f /dev/null