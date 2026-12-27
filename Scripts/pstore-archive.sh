#!/system/bin/sh
umask 077
dir=/data/adb/pstore
mkdir -p "$dir"
# The clock can read 1970 this early in boot: only the counter gives the age, never the date.
last=$(ls "$dir" | sed -n 's/^boot-0*\([0-9]*\)-.*/\1/p' | sort -n | tail -n 1)
dest="$dir/$(printf 'boot-%05d-%s' $((${last:-0} + 1)) "$(date +%Y%m%d-%H%M%S)")"
mkdir -p "$dest"
cp /sys/fs/pstore/* "$dest/" 2>/dev/null && rm -f /sys/fs/pstore/dmesg-ramoops-*
rmdir "$dest" 2>/dev/null
ls "$dir" | sort -r | tail -n +21 | while read -r old; do rm -rf "${dir:?}/${old:?}"; done
