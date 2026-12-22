#!/bin/sh
# Copies the files under system/etc into /etc, keeping numbered backups of anything replaced.
set -eu
cd "$(dirname "$0")"

sudo cp -r --backup=numbered -v etc/. /etc/
echo "done"
