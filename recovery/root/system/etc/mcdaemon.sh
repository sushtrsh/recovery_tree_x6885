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

rm -rf "$DST"
mkdir -p "$DST"
cp -a "$SRC/." "$DST/" 2>>"$LOG"
if [ ! -f "$DST/020f0000000000000000000000000000.drbin" ]; then
  echo "== registry copy incomplete" >> "$LOG"
fi
setprop sys.fox.mcregistry.ready 1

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
