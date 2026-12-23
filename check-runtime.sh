#!/system/bin/sh
# Run after unlocking, from a computer: adb shell sh < check-runtime.sh > j13g-runtime.txt
exec 2>&1
echo "boot_completed=$(getprop sys.boot_completed)"
cpu=/sys/devices/system/cpu
power=/sys/class/power_supply
ls -ld /storage/emulated/0 /mnt/runtime/default/emulated/0
grep -E 'fuse|sdcardfs|/mnt/runtime|/storage/emulated' /proc/1/mountinfo /proc/self/mountinfo
ls -lZ "$cpu/cpufreq/interactive/boostpulse"
for node in "$cpu"/cpufreq/interactive/hispeed_freq "$cpu"/cpufreq/interactive/boostpulse_duration "$cpu"/cpu0/cpufreq/scaling_governor; do
    echo "$node"
    cat "$node"
done
dumpsys battery
echo 'uptime online cpu_kHz max_kHz gpu_raw battery health current_raw usb ac usb_state'
i=0
while [ "$i" -lt 150 ]; do
    read -r now rest < /proc/uptime
    read -r online < "$cpu/online" || online=NA
    read -r freq < "$cpu/cpu0/cpufreq/scaling_cur_freq" || freq=NA
    read -r max < "$cpu/cpu0/cpufreq/scaling_max_freq" || max=NA
    read -r gpu < /sys/module/mali/parameters/gpu_cur_freq || gpu=NA
    read -r status < "$power/battery/status" || status=NA
    read -r health < "$power/battery/health" || health=NA
    read -r current < "$power/battery/current_now" || current=NA
    read -r usb < "$power/usb/online" || usb=NA
    read -r ac < "$power/ac/online" || ac=NA
    read -r state < /sys/class/android_usb/android0/state || state=NA
    echo "$now $online $freq $max $gpu $status $health $current $usb $ac $state"
    i=$((i+1))
    sleep 0.1
done 2>/dev/null
dumpsys battery
logcat -b events -t 1000 -s battery_status:I battery_level:I
logcat -b main -t 1000 | grep -i boostpulse
if command -v timeout >/dev/null; then
    timeout 5 sm list-volumes all
else
    sm list-volumes all
fi
