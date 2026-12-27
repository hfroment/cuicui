mkdir -p /media/download.nas/Trash/Camera1 /media/download.nas/Trash/Camera2 /media/download.nas/Trash/Camera3 /media/download.nas/Trash/Camera4 /media/download.nas/Trash/Motion /media/download.nas/Trash/Tapo
#find /media/download.nas/jdownloader/*/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Camera_1/*/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Camera_2/*/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Camera_3/*/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Camera_4/*/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Motion/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Tapo/* -maxdepth 0 -type d -mtime +2
find /media/download.nas/Images/Camera_1/*/* -maxdepth 0 -type d -mtime +2 -exec mv {}  /media/download.nas/Trash/Camera1/ \;
find /media/download.nas/Images/Camera_2/*/* -maxdepth 0 -type d -mtime +2 -exec mv {}  /media/download.nas/Trash/Camera2/ \;
find /media/download.nas/Images/Camera_3/*/* -maxdepth 0 -type d -mtime +2 -exec mv {}  /media/download.nas/Trash/Camera3/ \;
find /media/download.nas/Images/Camera_4/*/* -maxdepth 0 -type d -mtime +2 -exec mv {}  /media/download.nas/Trash/Camera4/ \;
find /media/download.nas/Images/Motion/* -maxdepth 0 -type d -mtime +2 -exec mv {}  /media/download.nas/Trash/Motion/ \;
find /media/download.nas/Images/Tapo/* -mtime +2 -exec mv {}  /media/download.nas/Trash/Tapo/ \;
#cd /media/download.nas/Images/
#pid_drive=$(pidof drive)
#if test -z $pid_drive
#        then /usr/bin/drive push -no-prompt -quiet -ignore-name-clashes
#fi
