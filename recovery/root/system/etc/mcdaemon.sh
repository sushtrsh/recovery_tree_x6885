#!/system/bin/sh
# Copy the stock Trustonic registry to tmpfs and run the TEE daemon.
LOG=/tmp/mcd.log
SRC=/vendor/app/mcRegistry
DST=/tmp/mcRegistry

i=0
while [ $i -lt 50 ] && [ ! -d "$SRC" ]; do
  i=$((i + 1))
  sleep 0.1 2>/dev/null || sleep 1
done

# If /vendor is still mounted this copies the real registry into /tmp, which
# stays accessible after /vendor is unmounted (see the
# /vendor/app/mcRegistry -> /tmp/mcRegistry ramdisk symlink).
copied=0
attempt=0
while [ $attempt -lt 10 ]; do
  attempt=$((attempt + 1))
  rm -rf "$DST"
  mkdir -p "$DST"
  if cp -a "$SRC/." "$DST/" 2>>"$LOG" && \
     [ -f "$DST/020f0000000000000000000000000000.drbin" ] && \
     [ -f "$DST/0706000000000000000000000000004d.tlbin" ]; then
    copied=1
    break
  fi
  echo "== registry copy incomplete (attempt $attempt)" >> "$LOG"
  sleep 0.2
done

if [ $copied -eq 1 ]; then
  echo "== registry copied (attempt $attempt)" >> "$LOG"
  setprop sys.fox.mcregistry.ready 1
else
  echo "== registry copy failed" >> "$LOG"
fi

# Pass only the trustlets that exist in this ROM's registry.
set -- --P1 /mnt/vendor/persist/mcRegistry
for f in "$DST"/*.drbin; do
  [ -f "$f" ] && set -- "$@" -r "$f"
done

attempt=0
while true; do
  attempt=$((attempt + 1))
  echo "== attempt $attempt $(date)" >> "$LOG"
  /vendor/bin/mcDriverDaemon "$@" >> "$LOG" 2>&1
  rc=$?
  echo "== daemon exited rc=$rc (attempt $attempt) $(date)" >> "$LOG"
  sleep 5
done
