MODPATH="${0%/*}"
. $MODPATH/common_func.sh

# Conditional sensitive properties

# Magisk Recovery Mode
resetprop_if_match ro.boot.mode recovery unknown
resetprop_if_match ro.bootmode recovery unknown
resetprop_if_match vendor.boot.mode recovery unknown

# SELinux
resetprop_if_diff ro.boot.selinux enforcing
# use delete since it can be 0 or 1 for enforcing depending on OEM
if ! $SKIPDELPROP; then
    delprop_if_exist ro.build.selinux
fi
# use toybox to protect stat access time reading
if [ "$(toybox cat /sys/fs/selinux/enforce)" = "0" ]; then
    chmod 640 /sys/fs/selinux/enforce
    chmod 440 /sys/fs/selinux/policy
fi

# Conditional late sensitive properties

# must be set after boot_completed for various OEMs
{
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done

# SafetyNet/Play Integrity + OEM
# avoid bootloop on some Xiaomi devices
resetprop_if_diff ro.secureboot.lockstate locked
# avoid breaking Realme fingerprint scanners
resetprop_if_diff ro.boot.flash.locked 1
resetprop_if_diff ro.boot.realme.lockstate 1
# avoid breaking Oppo fingerprint scanners
resetprop_if_diff ro.boot.vbmeta.device_state locked
# avoid breaking OnePlus display modes/fingerprint scanners
resetprop_if_diff vendor.boot.verifiedbootstate green
# avoid breaking OnePlus/Oppo fingerprint scanners on OOS/ColorOS 12+
resetprop_if_diff ro.boot.verifiedbootstate green
resetprop_if_diff ro.boot.veritymode enforcing
resetprop_if_diff vendor.boot.vbmeta.device_state locked

# Other
resetprop_if_diff sys.oem_unlock_allowed 0

# Compact property area to hide modifications on supported root solutions
resetprop --compact >/dev/null 2>&1 || true

}&

# WA Unrooted Normalizer: Magisk only accepts DenyList entries for installed
# packages. Watch for WhatsApp installs for up to 15 minutes after boot, then
# exit so no polling loop runs forever. post-fs-data.sh re-adds installed
# packages on every boot.
(
    interval=5
    elapsed=0
    limit=900
    while [ "$elapsed" -lt "$limit" ]; do
        denylist="$(magisk --denylist ls 2>/dev/null)"
        pending=0
        for pkg in com.whatsapp com.whatsapp.w4b; do
            if printf '%s\n' "$denylist" | grep -q "^$pkg|"; then
                continue
            fi
            if magisk --denylist add "$pkg" >/dev/null 2>&1; then
                log -t WA_Unrooted "$pkg added to DenyList" 2>/dev/null
            else
                pending=1
            fi
        done
        [ "$pending" = 0 ] && break
        sleep "$interval"
        elapsed=$((elapsed + interval))
        if [ "$interval" -lt 15 ]; then
            interval=$((interval + 5))
        fi
    done
) &
