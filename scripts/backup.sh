#!/bin/bash
 
# Backup Jeedom
cp -a /var/www/html/backup/* /media/flea.nas/Sauvegarde/Domotique/jeedom
tar -czf /media/flea.nas/Sauvegarde/cuicui3.tgz /etc /home/flea /var/spool/cron

# Delete backups older than 10 days
/usr/bin/find /media/flea.nas/Sauvegarde/Domotique/Domoticz_backup/database/ -name '*.db' -mtime +10 -delete
/usr/bin/find /media/flea.nas/Sauvegarde/Domotique/Domoticz_backup/scripts/ -name '*.tar.gz' -mtime +10 -delete
/usr/bin/find /media/flea.nas/Sauvegarde/Domotique/Domoticz_backup/www/ -name '*.tar.gz' -mtime +10 -delete
/usr/bin/find /media/flea.nas/Sauvegarde/Domotique/jeedom -name '*.tar.gz' -mtime +10 -delete

TIMESTAMP=`/bin/date +%Y%m%d%H%M%S`
# influxdb
influxd backup -portable -database domoticz /media/flea.nas/Sauvegarde/InfluxDb/domoticz_$TIMESTAMP
/usr/bin/find /media/flea.nas/Sauvegarde/InfluxDb -mtime +10 -delete
