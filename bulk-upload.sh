#!/bin/bash

set -u

# ==============================
# VALIDASI INPUT
# ==============================
if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <FILE_PATTERN> <REMOTE_DIR>"
  echo "Contoh:"
  echo "  $0 file.zip /public_html/wp-content/themes"
  echo "  $0 \"*.zip\" /public_html/wp-content/uploads"
  exit 1
fi

FILE_PATTERN="$1"
REMOTE_DIR="$2"
LOG_FILE="upload.log"

# ==============================
# LOAD ENV
# ==============================
if [ ! -f ".env-credftp" ]; then
  echo "[ERROR] File .env-credftp tidak ditemukan!"
  exit 1
fi

source .env-credftp

# ==============================
# VALIDASI FILE
# ==============================
MATCHED_FILES=( $FILE_PATTERN )

if [ ${#MATCHED_FILES[@]} -eq 0 ]; then
  echo "[ERROR] Tidak ada file yang cocok dengan pattern: $FILE_PATTERN"
  exit 1
fi

# ==============================
# START LOG
# ==============================
echo "===== START $(date) =====" >> $LOG_FILE
echo "[INFO] Files: ${MATCHED_FILES[*]}" | tee -a $LOG_FILE
echo "[INFO] Remote dir: $REMOTE_DIR" | tee -a $LOG_FILE

# ==============================
# LOOP FTP (PARALLEL)
# ==============================
for HOST in "${HOSTS[@]}"; do
  (
    set -- $HOST
    HOSTNAME=$1
    USER=$2
    PASS=$3

    echo "[INFO] Uploading ke $HOSTNAME..." | tee -a $LOG_FILE

    lftp -u "$USER","$PASS" "$HOSTNAME" <<EOF >> $LOG_FILE 2>&1
set ssl:verify-certificate no
cd $REMOTE_DIR || exit 1
mput $FILE_PATTERN
bye
EOF

    if [ $? -eq 0 ]; then
      echo "[SUCCESS] $HOSTNAME" | tee -a $LOG_FILE
    else
      echo "[FAILED] $HOSTNAME (kemungkinan folder tidak ada / permission issue)" | tee -a $LOG_FILE
    fi

  ) &
done

wait

# ==============================
# END LOG
# ==============================
echo "===== DONE $(date) =====" >> $LOG_FILE