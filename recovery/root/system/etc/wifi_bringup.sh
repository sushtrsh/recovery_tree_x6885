#!/system/bin/sh
# [X6885] MediaTek Wi-Fi bring-up.
#
# wlan_assistant is the process that pushes NVRAM/calibration data into
# /dev/wmtWifi. Without that exchange the WMT wlan_probe callback stays NULL
# and every WIFI_write_on fails with "WMT turn on WIFI fail!".
#
# Run it from this service instead of a separate init service: this keeps the
# service alive while the assistant daemon runs, and retries the WMT power-on
# ioctl until the gen4m driver creates wlan0.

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

/vendor/bin/wlan_assistant &
assistant_pid=$!

# Give wlan_assistant a moment to open the device and send NVRAM before the
# first power-on attempt; the retry loop below covers slower devices.
sleep 2

i=0
while [ "$i" -lt 30 ]; do
    if [ -d /sys/class/net/wlan0 ]; then
        echo "[fox-wifi] wlan0 is ready" > /dev/kmsg
        break
    fi
    echo 1 > "$WMT" 2>/dev/null
    sleep 1
    i=$((i + 1))
done

# Keep the service (and therefore wlan_assistant) alive. init restarts this
# service if the daemon exits unexpectedly.
wait "$assistant_pid"
