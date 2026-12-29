#!/usr/bin/env bash
# Writes every platform icon from the 1024 px masters in this folder.
# Needs ImageMagick. Run it again after changing a master.
set -euo pipefail
cd "$(dirname "$0")/../.."
src=design/icon
size() { convert "$1" -resize "$2x$2" -strip "$3"; }

res=apps/customer/android/app/src/main/res
for entry in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
  IFS=: read -r density legacy adaptive <<<"$entry"
  mkdir -p "$res/mipmap-$density"
  size $src/customer.png "$legacy" "$res/mipmap-$density/ic_launcher.png"
  size $src/foreground.png "$adaptive" "$res/mipmap-$density/ic_launcher_foreground.png"
done
mkdir -p "$res/mipmap-anydpi-v26"
cat > "$res/mipmap-anydpi-v26/ic_launcher.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
XML
cat > "$res/values/ic_launcher_background.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#1AA7EC</color>
</resources>
XML

# iOS icons must have no alpha channel. Keep the pixel size each file already has.
for file in apps/customer/ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png; do
  px=$(identify -format '%w' "$file")
  convert $src/customer.png -resize "${px}x${px}" -alpha off -strip "$file"
done

for app in customer admin; do
  web=apps/$app/web
  size $src/$app.png 32 $web/favicon.png
  size $src/$app.png 180 $web/icons/apple-touch-icon.png
  for px in 192 512; do
    size $src/$app.png $px $web/icons/Icon-$px.png
    size $src/maskable-$app.png $px $web/icons/Icon-maskable-$px.png
  done
done
