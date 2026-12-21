#!/system/bin/sh

LOG=/tmp/touch_driver.log
COMPATIBLE=${TOUCH_COMPATIBLE:-/proc/device-tree/soc/spi1@11010000/touch@0/compatible}

if [ ! -r "$COMPATIBLE" ]; then
    echo "touch node unavailable" >> "$LOG"
    exit 0
fi

if grep -aq 'goodix,gt9886' "$COMPATIBLE"; then
    echo "loading gt9886" >> "$LOG"
    insmod /lib/modules/touch/gt9886.ko >> "$LOG" 2>&1
elif grep -aq 'goodix,gt9896s' "$COMPATIBLE"; then
    echo "loading gt9896s" >> "$LOG"
    insmod /lib/modules/touch/tui-common.ko >> "$LOG" 2>&1
    insmod /lib/modules/touch/gt9896s.ko >> "$LOG" 2>&1
else
    echo "no Goodix touch driver required" >> "$LOG"
fi
