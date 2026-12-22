#!/system/bin/sh
# [X6885] MediaTek Wi-Fi bring-up.
#
# wlan_assistant (started as its own init service) provides the WMT Wi-Fi
# callback and writes NVRAM/calibration data through /dev/wmtWifi. Without it
# WIFI_write_on fails with "WMT turn on WIFI fail!" and mtk_wcn_wlan_probe is
# NULL.
#
# This service only requests WMT power-on and waits for the gen4m driver to
# create wlan0. Keeping it separate means a blocked WMT ioctl cannot prevent
# wlan_assistant from staying alive.

WMT=/dev/wmtWifi

i=0
while [ "$i" -lt 10 ]; do
    [ -c "$WMT" ] && break
    sleep 1
    i=$((i + 1))
done

if [ ! -c "$WMT" ]; then
    echo "[fox-wifi] $WMT did not appear" > /dev/kmsg
    exit 1
fi

# Let init finish starting wlan_assistant before the first power-on request.
sleep 2

i=0
while [ "$i" -lt 30 ]; do
    if [ -d /sys/class/net/wlan0 ]; then
        echo "[fox-wifi] wlan0 is ready" > /dev/kmsg
        exit 0
    fi
    echo 1 > "$WMT" 2>/dev/null
    sleep 1
    i=$((i + 1))
done

echo "[fox-wifi] wlan0 did not appear; keeping WMT powered" > /dev/kmsg
exit 0
