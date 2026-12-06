#!/usr/bin/env bash
# Menyiapkan AndroidManifest.xml untuk Ruang Kita:
#  - nama aplikasi di HP menjadi "Ruang Kita"
#  - izin INTERNET (wajib untuk APK rilis; tanpa ini aplikasi tidak bisa terhubung ke Supabase)
# Aman dijalankan berulang kali. Jalankan dari mana saja: bash tools/prepare_android.sh
set -euo pipefail
cd "$(dirname "$0")/.."

M=android/app/src/main/AndroidManifest.xml
if [ ! -f "$M" ]; then
  echo "AndroidManifest.xml tidak ditemukan. Jalankan skrip ini dari proyek Flutter (ruang_kita_app)." >&2
  exit 1
fi

sed -i 's/android:label="[^"]*"/android:label="Ruang Kita"/' "$M"

if ! grep -q 'android.permission.INTERNET' "$M"; then
  sed -i '0,/<application/s//<uses-permission android:name="android.permission.INTERNET"\/>\n    <application/' "$M"
fi

echo "Manifest siap:"
grep -n 'android:label\|permission.INTERNET' "$M"
