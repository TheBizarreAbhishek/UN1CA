LOG "- Patching vendor and odm for 64-bit only system (zygote64)"
sed -i "s/^ro.zygote=.*/ro.zygote=zygote64/" "$WORK_DIR/vendor/build.prop"
sed -i "s/^ro.vendor.product.cpu.abilist=.*/ro.vendor.product.cpu.abilist=arm64-v8a/" "$WORK_DIR/vendor/build.prop"
sed -i "s/^ro.vendor.product.cpu.abilist32=.*/ro.vendor.product.cpu.abilist32=/" "$WORK_DIR/vendor/build.prop"
sed -i "s/^ro.odm.product.cpu.abilist=.*/ro.odm.product.cpu.abilist=arm64-v8a/" "$WORK_DIR/odm/etc/build.prop"
sed -i "s/^ro.odm.product.cpu.abilist32=.*/ro.odm.product.cpu.abilist32=/" "$WORK_DIR/odm/etc/build.prop"

# Disable 32-bit-only media.omx HAL so 64-bit-only MediaPlayer uses Codec2 instead of hanging
if [ -f "$WORK_DIR/vendor/etc/init/android.hardware.media.omx@1.0-service.rc" ]; then
    sed -i "/^service vendor.media.omx /a \    disabled" "$WORK_DIR/vendor/etc/init/android.hardware.media.omx@1.0-service.rc"
fi
if [ -f "$WORK_DIR/vendor/etc/vintf/manifest.xml" ]; then
    python3 -c "
import re
p = '$WORK_DIR/vendor/etc/vintf/manifest.xml'
t = open(p).read()
t = re.sub(r'\s*<hal format=\"hidl\">\s*<name>android\.hardware\.media\.omx</name>.*?</hal>', '', t, flags=re.S)
open(p, 'w').write(t)
"
fi
