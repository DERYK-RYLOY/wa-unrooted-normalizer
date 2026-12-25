#!/system/bin/sh
# WhatsApp Unrooted Normalizer - diagnostics
# Usage (root): su -c sh /data/adb/modules/wa_unrooted/wa_doctor.sh

MODDIR=/data/adb/modules/wa_unrooted
ok()   { echo "  [ OK ] $1"; }
warn() { echo "  [WARN] $1"; }
info() { echo "  [ -- ] $1"; }

echo "== WhatsApp Unrooted Normalizer: doctor =="
echo "Device : $(getprop ro.product.manufacturer) $(getprop ro.product.model) / Android $(getprop ro.build.version.release) (SDK $(getprop ro.build.version.sdk) / $(getprop ro.product.cpu.abi))"
echo "Magisk : $(magisk -v 2>/dev/null)"
echo

echo "-- Module state"
if [ -d "$MODDIR" ]; then
    ok "module directory present"
else
    warn "module directory missing"
fi
if [ -f "$MODDIR/disable" ]; then
    warn "module is disabled"
fi
if [ -f "$MODDIR/remove" ]; then
    warn "module is marked for removal on next boot"
fi
if [ -f "$MODDIR/custom.pif.prop" ]; then
    ok "custom.pif.prop present"
    grep -E '^# (Canary Released|Estimated Expiry):' "$MODDIR/custom.pif.prop" | sed 's/^/         /'
else
    warn "custom.pif.prop missing (PIF will not spoof)"
fi
echo

echo "-- Magisk switches"
ZYG=$(magisk --sqlite "SELECT value FROM settings WHERE key='zygisk'" 2>/dev/null | tr -d '[:space:]' | sed 's/^value=//')
case "$ZYG" in
    1) ok "Zygisk enabled in magisk.db" ;;
    *) warn "Zygisk switch is '${ZYG:-unset}' (expected 1)" ;;
esac
if magisk --denylist status >/dev/null 2>&1; then
    ok "DenyList enforced"
else
    warn "DenyList is NOT enforced"
fi
if getprop ro.dalvik.vm.native.bridge 2>/dev/null | grep -qi zygisk || pidof zygiskd64 >/dev/null 2>&1; then
    ok "Zygisk native bridge active"
else
    warn "Zygisk native bridge not active (reboot after installing?)"
fi
echo

echo "-- DenyList entries"
DENY=$(magisk --denylist ls 2>/dev/null)
printf '%s\n' "$DENY" | sed '/^$/d; s/^/  /'
for pkg in com.whatsapp com.whatsapp.w4b; do
    if pm path "$pkg" >/dev/null 2>&1; then
        if printf '%s\n' "$DENY" | grep -q "^$pkg|"; then
            ok "$pkg is on DenyList"
        else
            warn "$pkg is installed but NOT on DenyList (wait ~20s or reboot)"
        fi
    fi
done
echo

echo "-- WhatsApp packages"
for pkg in com.whatsapp com.whatsapp.w4b; do
    if pm path "$pkg" >/dev/null 2>&1; then
        ver=$(dumpsys package "$pkg" 2>/dev/null | grep -m1 'versionName=' | tr -d '[:space:]')
        ok "$pkg installed (${ver:-version unknown})"
    else
        info "$pkg not installed"
    fi
done
echo

echo "-- Boot-state properties"
check_prop() {
    val=$(getprop "$1")
    if [ "$val" = "$2" ]; then
        ok "$1 = $val"
    else
        warn "$1 = ${val:-<unset>} (expected $2)"
    fi
}
check_prop ro.boot.verifiedbootstate green
check_prop ro.boot.flash.locked 1
check_prop ro.boot.vbmeta.device_state locked
check_prop sys.oem_unlock_allowed 0
check_prop ro.debuggable 0
check_prop ro.secure 1
check_prop ro.adb.secure 1
check_prop ro.build.tags release-keys
echo

echo "-- PIF log (last lines)"
PIFLOG=$(logcat -d -s PIF 2>/dev/null | tail -n 12)
if [ -n "$PIFLOG" ]; then
    printf '%s\n' "$PIFLOG"
else
    echo "  (no PIF log lines; verboseLogs=0 in custom.pif.prop)"
fi
echo
echo "Done."
