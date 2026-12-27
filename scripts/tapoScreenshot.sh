#!/bin/bash

if [ "$#" -ne 2 ]; then
	echo "usage $0 IP cam_model"
	exit
fi

CAM_URL="rtsp://"$2:$2"@"$1"/stream1"
DIR=/media/download.nas/Images/Tapo/tapo_$1
mkdir -p $DIR
FILENAME=$DIR/tapo-`date +%Y%m%d-%H%M%S`_$1.jpg

ffmpeg -rtsp_transport tcp  -i $CAM_URL -f image2 -vframes 1 -pix_fmt yuvj420p $FILENAME >/dev/null 2>&1
