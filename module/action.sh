#!/system/bin/sh
# Magisk Action button: refresh the Play Integrity fingerprint and restart GMS.
MODPATH="${0%/*}"
export USER=root
sh "$MODPATH/autopif4.sh" -s
RC=$?

# Re-apply WhatsApp DenyList entries in case a package was installed since boot.
for pkg in com.whatsapp com.whatsapp.w4b; do
  magisk --denylist add "$pkg" >/dev/null 2>&1 || true
done

if [ "$RC" = "0" ]; then
  sh "$MODPATH/killpi.sh" 2>/dev/null || true
  echo ""
  echo "WA Unrooted Normalizer: fingerprint refreshed. Re-check WhatsApp."
else
  echo ""
  echo "Fingerprint refresh failed (rc=$RC). Keeping current custom.pif.prop."
fi
exit "$RC"
