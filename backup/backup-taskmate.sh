#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/var/backups/taskmate"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
SQLITE_SRC="/var/www/html/ftp-files/TaskMate/taskmate.sqlite3"
LOG_FILE="/var/log/taskmate-backup.log"

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

echo "[$(date -Is)] Starting backup..." >> "$LOG_FILE"

# 1. Atomic backup of TaskMate SQLite database
if [ -f "$SQLITE_SRC" ]; then
    python3 - <<PY
import sqlite3
src = sqlite3.connect('$SQLITE_SRC')
dst = sqlite3.connect('$BACKUP_DIR/taskmate_sqlite_${TIMESTAMP}.sqlite3')
src.backup(dst)
dst.close()
src.close()
PY
    gzip -f "$BACKUP_DIR/taskmate_sqlite_${TIMESTAMP}.sqlite3"
    echo "[$(date -Is)] SQLite backup OK: taskmate_sqlite_${TIMESTAMP}.sqlite3.gz" >> "$LOG_FILE"
fi

# 2. Backup of MySQL taskmateDB (legacy UTS database)
if mysqldump --single-transaction taskmateDB > "$BACKUP_DIR/taskmateDB_mysql_${TIMESTAMP}.sql" 2>/dev/null; then
    gzip -f "$BACKUP_DIR/taskmateDB_mysql_${TIMESTAMP}.sql"
    echo "[$(date -Is)] MySQL backup OK: taskmateDB_mysql_${TIMESTAMP}.sql.gz" >> "$LOG_FILE"
else
    rm -f "$BACKUP_DIR/taskmateDB_mysql_${TIMESTAMP}.sql"
    echo "[$(date -Is)] MySQL backup skipped or failed" >> "$LOG_FILE"
fi

# 3. Retention: remove backups older than 14 days
find "$BACKUP_DIR" -type f -name "*.gz" -mtime +14 -delete
echo "[$(date -Is)] Backup complete." >> "$LOG_FILE"
