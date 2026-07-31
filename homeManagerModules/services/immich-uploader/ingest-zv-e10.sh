#!/usr/bin/env bash
set -e
set -o pipefail
set -x

MOUNT_FOLDER=/run/media/sophia/359C-8BAE
FIRST_JPG=$(find $MOUNT_FOLDER/DCIM/100MSDCF/ | { grep JPG || true; } | head -1)

if [ -z "${FIRST_JPG}" ]; then
    notify-send 'No pictures to import' 'There were no pictures present on the SD Card' -a "ZV-E10 Importer"
    exit 0
else
    notify-send 'Starting import...' 'Pictures were found on the SD Card' -a "ZV-E10 Importer"
fi

# magick convert the first image to be small and into /tmp/zv-e10-import.png.
magick "$FIRST_JPG" -resize 512x512 /tmp/zv-e10-import.png

immich upload --delete-duplicates --delete -r \
    "$MOUNT_FOLDER/DCIM" \
    "$MOUNT_FOLDER/PRIVATE/M4ROOT/CLIP"

notify-send -e -w 'Import done' 'Succesfully imported all photos and videos from the SD Card' -a "ZV-E10 Importer" -i /tmp/zv-e10-import.png
shred -uv /tmp/zv-e10-import.png
