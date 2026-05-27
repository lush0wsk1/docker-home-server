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

  /usr/local/bin/immich-go upload from-google-photos \
    --server="$IMMICH_SERVER" \
    --api-key="$key" \
    --include-unmatched \
    --on-errors=continue \
    "$IMPORT_SOURCE/$subfolder" 2>&1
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
