#!/system/bin/sh
MODDIR=${0%/*}
SRC="$MODDIR/compatibility_matrix.6.xml"
DST="/system/etc/vintf/compatibility_matrix.6.xml"
LOG=/data/local/tmp/vintffix.log
echo "start $(date)" >> "$LOG"
if [ -f "$SRC" ] && [ -f "$DST" ]; then
  mount --bind "$SRC" "$DST" 2>> "$LOG"
  echo "bind rc=$?" >> "$LOG"
  grep -A1 'CONFIG_SYSVIPC' "$DST" | tail -1 >> "$LOG" 2>&1
else
  echo "missing src or dst" >> "$LOG"
fi
