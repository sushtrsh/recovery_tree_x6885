#!/system/bin/sh
# [X6885] Do not let wpa_supplicant exit before the gen4m driver has created
# wlan0. OrangeFox starts this service from the same property action that
# powers Wi-Fi on, so the interface can appear a few seconds later.

i=0
while [ "$i" -lt 30 ]; do
    [ -d /sys/class/net/wlan0 ] && break
    sleep 1
    i=$((i + 1))
done

exec /system/bin/wpa_supplicant -Dnl80211 -iwlan0 \
    -O/tmp/recovery/sockets -c/vendor/etc/wifi/wpa_supplicant.conf
