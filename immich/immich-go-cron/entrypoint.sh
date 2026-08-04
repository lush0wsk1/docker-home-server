#!/bin/sh

cat > /run_import.sh << 'SCRIPT'
#!/bin/sh

if [ -z "$IMMICH_API_KEYS" ]; then
  echo "IMMICH_API_KEYS is not set" >&2
  exit 1
fi

OLD_IFS="$IFS"; IFS=","
for entry in $IMMICH_API_KEYS; do
  [ -z "$entry" ] && continue
  key="${entry%%:*}"
  subfolder="${entry#*:}"
  [ "$subfolder" = "$key" ] && subfolder=""

  if [ -z "$subfolder" ]; then
    echo "Skipping entry '$entry': missing subfolder (expected format key:subfolder)" >&2
    continue
  fi

  source_dir="$IMPORT_SOURCE/$subfolder"

  if [ ! -d "$source_dir" ]; then
    echo "Skipping entry '$entry': subfolder '$subfolder' does not exist under $IMPORT_SOURCE" >&2
    continue
  fi

  # Point immich-go directly at the takeout zip archives when present.
  # Pointing it at the folder makes it treat the folder as an already-extracted
  # takeout, silently ignoring any *.zip files inside. All takeout parts must be
  # imported in a single run so JSON metadata spread across parts is matched.
  if ls "$source_dir"/*.zip >/dev/null 2>&1; then
    /usr/local/bin/immich-go upload from-google-photos \
      --server="$IMMICH_SERVER" \
      --api-key="$key" \
      --include-unmatched \
      --on-errors=continue \
      "$source_dir"/*.zip 2>&1
  else
    /usr/local/bin/immich-go upload from-google-photos \
      --server="$IMMICH_SERVER" \
      --api-key="$key" \
      --include-unmatched \
      --on-errors=continue \
      "$source_dir" 2>&1
  fi
done
IFS="$OLD_IFS"
SCRIPT
chmod +x /run_import.sh

if [ "$CRON_SCHEDULE" = "* * * * *" ]; then
  while true; do
    /run_import.sh
    sleep 30
  done
else
  echo "$CRON_SCHEDULE /run_import.sh > /proc/1/fd/1 2>&1" | crontab -
  crond -f -d 8
fi
