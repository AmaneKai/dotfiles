#!/bin/sh
# Copies the files under system/etc and system/usr into /etc and /usr,
# keeping numbered backups of anything replaced.
# On the Zephyrus G14 it leaves out the files made for the CF-SV7;
# elsewhere it leaves out the no-sleep files.
set -eu
cd "$(dirname "$0")"

files=$(find etc usr -type f)
if grep -qs GA401 /sys/class/dmi/id/product_name; then
    files=$(echo "$files" | grep -vE '/(70-synaptics|81-keyboard-jis)\.conf$')
else
    files=$(echo "$files" | grep -vE '/(10-nosleep|90-noblank)-g14\.conf$')
fi

for file in $files; do
    cmp -s "$file" "/$file" && continue
    sudo install -D -m644 --backup=numbered -v "$file" "/$file"
done
echo "done"
