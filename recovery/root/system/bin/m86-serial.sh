#!/sbin/sh
# Read handset serial dynamically from Meizu PRO 5 "private" partition slot 0:
#   [0, 256)          = signature header
#   [256, 258)        = uint16 LE payload length (4..64)
#   [258, 258 + len)  = ASCII alphanumeric serial number
# Never hardcodes any device serial number; falls back cleanly to m86-twrp.

serial_value=""
for private_path in \
    /dev/block/platform/soc@0/15570000.ufs/by-name/private \
    /dev/block/platform/15570000.ufs/by-name/private \
    /dev/block/by-name/private \
    /dev/block/sda1; do
    if [ -r "$private_path" ]; then
        serial_len="$(/system/bin/od -An -tu2 -j 256 -N 2 "$private_path" 2>/dev/null | /system/bin/tr -d ' \t\n\r')"
        case "$serial_len" in
            ''|*[!0-9]*) serial_len=0 ;;
        esac
        if [ "$serial_len" -ge 4 ] && [ "$serial_len" -le 64 ]; then
            candidate="$(/system/bin/dd if="$private_path" bs=1 skip=258 count="$serial_len" 2>/dev/null)"
            case "$candidate" in
                ''|*[!A-Za-z0-9]*) candidate="" ;;
            esac
            if [ -n "$candidate" ]; then
                serial_value="$candidate"
                break
            fi
        fi
    fi
done

if [ -z "$serial_value" ]; then
    serial_value="m86-twrp"
fi

if [ -x /system/bin/resetprop ]; then
    /system/bin/resetprop ro.serialno "$serial_value"
    /system/bin/resetprop ro.boot.serialno "$serial_value"
else
    /system/bin/setprop ro.serialno "$serial_value"
    /system/bin/setprop ro.boot.serialno "$serial_value"
fi

if [ -w /config/usb_gadget/g1/strings/0x409/serialnumber ]; then
    printf '%s' "$serial_value" > /config/usb_gadget/g1/strings/0x409/serialnumber
fi

echo "m86-serial: usb_serial=${serial_value}" > /dev/kmsg 2>/dev/null || true
exit 0
