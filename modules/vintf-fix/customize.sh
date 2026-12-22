#!/system/bin/sh
SKIPUNZIP=1
unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >&2
chmod 0755 "$MODPATH/post-fs-data.sh"
chmod 0644 "$MODPATH/module.prop" "$MODPATH/compatibility_matrix.6.xml"
