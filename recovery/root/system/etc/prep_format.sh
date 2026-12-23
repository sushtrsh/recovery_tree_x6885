#!/system/bin/sh
# [X6885] Release /vendor before Format Data so Check_Pending_Merges can unmap
# the super dynamic partitions. Triggered by init on twrp.prep_format=1.
LOG=/tmp/prep_format.log
echo "== prep_format $(date)" >> "$LOG"

pkill -f mcdaemon.sh
pkill mcDriverDaemon
pkill wmt_launcher
pkill wlan_assistant
pkill wmt_loader
pkill wpa_supplicant
pkill -f wifi_bringup.sh
sleep 1

if grep -q " /vendor " /proc/mounts; then
  i=0
  while [ $i -lt 10 ]; do
    umount /vendor >> "$LOG" 2>&1 && break
    i=$((i + 1))
    [ $i -lt 10 ] && sleep 1
  done
fi

if grep -q " /vendor " /proc/mounts; then
  echo "/vendor still mounted" >> "$LOG"
else
  echo "/vendor released" >> "$LOG"
fi
setprop twrp.prep_format.done 1
