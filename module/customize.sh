# Allow a scripts-only mode for older Android (<10) which may not require the Zygisk components
if [ -f /data/adb/modules/wa_unrooted/scripts-only-mode ]; then
    ui_print "! Installing global scripts only; Zygisk attestation fallback and device spoofing disabled"
    touch $MODPATH/scripts-only-mode
    sed -i 's/\(description=\)\(.*\)/\1[Scripts-only mode] \2/' $MODPATH/module.prop
    [ -f /data/adb/modules/wa_unrooted/uninstall.sh ] && sh /data/adb/modules/wa_unrooted/uninstall.sh
    rm -rf $MODPATH/action.sh $MODPATH/app_replace_list.txt \
        $MODPATH/autopif4.sh $MODPATH/classes.dex \
        $MODPATH/common_setup.sh $MODPATH/custom.app_replace_list.txt \
        $MODPATH/custom.pif.json $MODPATH/custom.pif.prop  \
        $MODPATH/example.pif.json $MODPATH/example.pif.prop $MODPATH/migrate.sh \
        $MODPATH/pif.json $MODPATH/pif.prop $MODPATH/zygisk \
        /data/adb/modules/wa_unrooted/custom.app_replace_list.txt \
        /data/adb/modules/wa_unrooted/custom.pif.json \
        /data/adb/modules/wa_unrooted/custom.pif.prop \
        /data/adb/modules/wa_unrooted/skipmatchdevice \
        /data/adb/modules/wa_unrooted/skippersistprop \
        /data/adb/modules/wa_unrooted/system \
        /data/adb/modules/wa_unrooted/uninstall.sh
fi

# Copy any disabled app files to updated module
if [ -d /data/adb/modules/wa_unrooted/system ]; then
    ui_print "- Restoring disabled ROM apps configuration"
    cp -afL /data/adb/modules/wa_unrooted/system $MODPATH
fi

# Copy any supported custom files to updated module
for FILE in custom.app_replace_list.txt custom.pif.json custom.pif.prop skipdelprop skipmatchdevice skippersistprop uninstall.sh; do
    if [ -f "/data/adb/modules/wa_unrooted/$FILE" ]; then
        ui_print "- Restoring $FILE"
        cp -af /data/adb/modules/wa_unrooted/$FILE $MODPATH/$FILE
    fi
done

# Warn if potentially conflicting modules are installed
if [ -d /data/adb/modules/MagiskHidePropsConf ]; then
    ui_print "! MagiskHidePropsConfig (MHPC) module may cause issues with PIF"
fi

# Run common tasks for installation and boot-time
if [ -d "$MODPATH/zygisk" ]; then
    . $MODPATH/common_func.sh
    . $MODPATH/common_setup.sh
fi

# Migrate custom.pif.json to latest defaults if needed
if [ -f "$MODPATH/custom.pif.json" ]; then
    if ! grep -q "api_level" $MODPATH/custom.pif.json || ! grep -q "verboseLogs" $MODPATH/custom.pif.json || ! grep -q "spoofVendingFinger" $MODPATH/custom.pif.json; then
        ui_print "- Running migration script on custom.pif.json:"
        ui_print " "
        chmod 755 $MODPATH/migrate.sh
        sh $MODPATH/migrate.sh --install --force --advanced $MODPATH/custom.pif.json
        ui_print " "
    fi
fi

# Clean up any leftover files from previous deprecated methods
rm -f /data/data/com.google.android.gms/cache/pif.prop /data/data/com.google.android.gms/pif.prop \
    /data/data/com.google.android.gms/cache/pif.json /data/data/com.google.android.gms/pif.json

# =====================================================================
# WA Unrooted Normalizer setup
# =====================================================================
ui_print " "
ui_print "- Applying WA Unrooted profile"

WAN_LOG=$MODPATH/setup.log
: > "$WAN_LOG"

wan_note() {
    echo "$1" >> "$WAN_LOG"
    ui_print "  $1"
}

# 1. Enable Zygisk (the switch is stored in magisk.db)
if magisk --sqlite "INSERT OR REPLACE INTO settings (key,value) VALUES('zygisk',1)" >/dev/null 2>&1; then
    wan_note "+ Zygisk switch enabled"
else
    wan_note "! Could not enable Zygisk switch automatically"
fi

# 2. Enforce DenyList. WhatsApp must not see Magisk mounts or Zygisk injection.
if magisk --denylist enable >/dev/null 2>&1; then
    wan_note "+ DenyList enforcement enabled"
else
    wan_note "! Could not enable DenyList enforcement"
fi

for pkg in com.whatsapp com.whatsapp.w4b; do
    if magisk --denylist ls 2>/dev/null | grep -q "^$pkg|"; then
        wan_note "= $pkg already on DenyList"
    elif magisk --denylist add "$pkg" >/dev/null 2>&1; then
        wan_note "+ $pkg added to DenyList"
    else
        wan_note "+ $pkg will be added automatically once installed"
    fi
done

# PIF needs GMS and Play Store OFF the DenyList so its Zygisk hook can load.
magisk --denylist rm com.google.android.gms >/dev/null 2>&1 || true
magisk --denylist rm com.android.vending >/dev/null 2>&1 || true
wan_note "+ GMS and Play Store excluded from DenyList (PIF injection)"

# 3. Other modules are left untouched. This module never moves, restores or
#    deletes another module's files or the apps another module hides.
wan_note "+ Other modules and your debloat are left untouched"

ui_print " "
ui_print "- WA Unrooted Normalizer installed"
ui_print "  Reboot, then open WhatsApp from the official app only."

