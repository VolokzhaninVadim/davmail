#!/bin/bash
# Инкрементальный синк Exchange -> Nextcloud (календарь work)
# Лог: ~/davmail/sync_work_calendar.log
# Защита от параллельных запусков
exec 9>/tmp/ews_sync.lock
flock -n 9 || { echo "sync already running, skip"; exit 0; }
cd $HOME/davmail
timeout 1700 docker run --rm --name ews-caldav-sync-cron \
  -v $HOME/davmail/config_ews_caldav_sync/config.toml:/app/config.toml \
  -v $HOME/davmail/config_ews_caldav_sync/syncstate.txt:/app/syncstate.txt \
  -v $HOME/davmail/ews_calendar_sync_ntlm.py:/app/ews_calendar_sync.py \
  --entrypoint python3 ghcr.io/mhthies/ews-caldav-sync:latest ews_calendar_sync.py \
  >> $HOME/davmail/sync_work_calendar.log 2>&1
rc=$?
echo "$(date "+%F %T") exit=$rc" >> $HOME/davmail/sync_work_calendar.log
exit $rc
