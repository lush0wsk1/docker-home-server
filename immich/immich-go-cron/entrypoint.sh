#!/bin/sh

CMD="/usr/local/bin/immich-go upload from-google-photos \
  --server=$IMMICH_SERVER \
  --api-key=$IMMICH_API_KEY \
  --include-unmatched \
  --on-errors=continue \
  $IMPORT_SOURCE"

if [ "$CRON_SCHEDULE" = "* * * * *" ]; then
  while true; do
    $CMD 2>&1
    sleep 30
  done
else
  echo "$CRON_SCHEDULE $CMD > /proc/1/fd/1 2>&1" | crontab -
  crond -f -d 8
fi
