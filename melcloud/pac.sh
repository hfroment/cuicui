#!/bin/bash

## Melcloud2Domoticz version 4.0.0
## Many thanks to albert[at]hakvoort[.]co, Giljam Val and Gr8jen 
## Version by andrehj 

## Debug mode to trace process
#McDebug=On
McDebug=Off
#Pausing=On
Pausing=Off

if [ "$McDebug" = On ] ; then echo 'DEBUG: Debug mode On'; fi
if [ "$Pausing" = On ] ; then echo 'DEBUG: Pausing mode On'; fi
if [ "$McDebug" = On ] ; then echo 'DEBUG: Setting various variables'; fi

USERNAME=herve.froment@free.fr
PASSWORD=el2243Pep*

## Script folder without trailing slash
FOLDER=/home/flea/melcloud

## Melcloud device names (only works if names are without spaces!)
HP1="Chauffage"     #Name of A2W heatpump in Melcloud, between double quotes
AC1="xxxx"  #Name of first airconditioner (A2A heatpump) in Melcloud, between double quotes
AC2="xxxx"   #Name of second airconditioner (A2A heatpump) in Melcloud, between double quotes

## Path
CAT=/bin/cat     #path must be /bin/cat or this script has to be modified! (variable $cat does not always work)
CURL=/usr/bin/curl
JQ=/usr/bin/jq
PIDOF=/bin/pidof

#Set DHW to 0 if you're not using DHW, otherwise put 1 there
DHW=0

## Default settings if nothing received, for failsafe only
DOperationModeZone1=0
DSetTemperatureZone1=20
DSetHeatFlowTemperatureZone1=25
DSetCoolFlowTemperatureZone1=18
DSetTankWaterTemperatureDHW=47
DSetTankWaterTemperatureLegionella=53
DForcedHotWaterMode=false
DEcoHotWater=true
DForcedHotWaterMode=false
DTemperatureIncrementOverride=0

###########################################################################
#                   No changes are needed here below                      #
###########################################################################

###########################################################################
#                          Function declarations                          #
###########################################################################

# Login on MelCloud, validate credentials and return Session ContextKey
login(){
  if [ "$Pausing" = On ] ; then read -p "0 Press enter to resume ..."; fi
  if [ "$McDebug" = On ] ; then echo "DEBUG: Testing MelCloud login and get session key" > /dev/tty; fi
  $CURL -s -o $FOLDER/.session 'https://app.melcloud.com/Mitsubishi.Wifi.Client/Login/ClientLogin' \
    -H 'Cookie: policyaccepted=true; gsScrollPos-189=' \
    -H 'Origin: https://app.melcloud.com' \
    -H 'Accept-Encoding: gzip, deflate, br' \
    -H 'Accept-Language: nl-NL,nl;q=0.9,en-NL;q=0.8,en;q=0.7,en-US;q=0.6,de;q=0.5' \
    -H 'Content-Type: application/json; charset=UTF-8' \
    -H 'Accept: application/json, text/javascript, */*; q=0.01' \
    -H 'Referer: https://app.melcloud.com/' -H 'X-Requested-With: XMLHttpRequest' \
    -H 'Connection: keep-alive' --data-binary '{"Email":'"\"$USERNAME\""',"Password":'"\"$PASSWORD\""',"Language":7,"AppVersion":"1.17.3.1","Persist":true,"CaptchaResponse":null}' --compressed ;
    LOGINCHECK=`/bin/cat $FOLDER/.session | $JQ '.ErrorId'`
    if [ "$LOGINCHECK" = "1" ]; then
        echo "----------------------------------"
        echo "|Wrong Melcloud login credentials|"
        echo "---------------------------------"
        exit
   fi
   if [ "$Pausing" = On ] ; then read -p "1 Press enter to resume ..."; fi
   SESSION=`cat $FOLDER/.session | $JQ '."LoginData"."ContextKey"' -r`
   if [ "$McDebug" = On ] ; then echo "DEBUG: New session key within login function is OK and is $SESSION" > /dev/tty; fi 
   echo "$SESSION"
   ## Writing session key to file
   # Retrieving date & time
   DateTime=$(date +"%Y-%m-%d %T")
   # Write data to file:
   echo "$DateTime New session key is $SESSION" >> $FOLDER/melcloudstatus.log
   if [ "$Pausing" = On ] ; then read -p "2 Press enter to resume ..."; fi
}

## Get Data for all Devices and write it to .deviceid
getData(){
if [ "$McDebug" = On ] ; then echo "DEBUG: Get data from MelCloud and write it to .deviceid" > /dev/tty; fi
if [ "$McDebug" = On ] ; then echo "Session key when logging into Melcloud is $1" > /dev/tty; fi
$CURL -s -o $FOLDER/.deviceid 'https://app.melcloud.com/Mitsubishi.Wifi.Client/User/ListDevices' \
  -H 'X-MitsContextKey: '"$1"'' \
  -H 'Accept-Encoding: gzip, deflate, br' \
  -H 'Accept-Language: nl-NL,nl;q=0.9,en-NL;q=0.8,en;q=0.7,en-US;q=0.6,de;q=0.5' \
  -H 'Accept: application/json, text/javascript, */*; q=0.01' \
  -H 'Referer: https://app.melcloud.com/' \
  -H 'X-Requested-With: XMLHttpRequest' \
  -H 'Cookie: policyaccepted=true; gsScrollPos-189=' \
  -H 'Connection: keep-alive' --compressed
}

###########################################################################
#                       End function declarations                         #
###########################################################################

echo "-----------------------"
echo "Melcloud2Domoticz 4.0.0"
echo "-----------------------"

## Check required apps availability
if [ "$McDebug" = On ] ; then echo 'DEBUG: Checking apps/paths'; fi
if [ ! -f $JQ ]; then
    echo "jq package is missing, check https://stedolan.github.io/jq/ or for Debian/Ubuntu -> apt-get install jq"
    exit
fi
if [ ! -f $CURL ]; then
    echo "curl is missing, or wrong path"
    exit
fi
if [ ! -f $CAT ]; then
    echo "cat is missing, or wrong path"
    exit
fi
if [ ! -f $PIDOF ]; then
    echo "pidof is missing, or wrong path"
    exit
fi

# check if we are the only local instance
if [ "$McDebug" = On ] ; then echo 'DEBUG: Checking instance'; fi
if [ "`$PIDOF -x $(basename $0) -o %PPID`" ]; then
        echo "This script is already running with PID `$PIDOF -x $(basename $0) -o %PPID`"
        echo "$DateTime, exit due to not being only instance of script" >> $FOLDER/melcloudstatus.log
        exit
fi

# Retrieving date & time, setting Data folder and initial variables
DateTime=$(date +"%Y-%m-%d %T")
SEND2MELCLOUD=0
DATA="/bin/cat $FOLDER/.deviceid"

# Check if the .session exists and is not empty
if [ "$McDebug" = On ] ; then echo 'DEBUG: Check if the .session exists and is not empty'; fi
if [ ! -s "${FOLDER}/.session" ]; then
  if [ "$McDebug" = On ] ; then echo 'DEBUG: .session not present, logging in into Melcloud'; fi
  SESSION=$(login)
  if [ "$McDebug" = On ] ; then echo "DEBUG: New session key within main program after login is $SESSION"; fi
else
  if [ "$McDebug" = On ] ; then echo 'DEBUG: .session present, retrieving session key from it'; fi
  SESSION=`cat $FOLDER/.session | $JQ '."LoginData"."ContextKey"' -r`
fi
if [ "$McDebug" = On ] ; then echo "DEBUG: Session key within main program is $SESSION"; fi
if [ "$Pausing" = On ] ; then read -p "3 Press enter to resume, after this point getData is run ..."; fi

## Get Data for all Devices and write it to .deviceid
getData $SESSION

## Check if data output is fine
/bin/cat $FOLDER/.deviceid | $JQ -e . >/dev/null 2>&1
if [ ${PIPESTATUS[1]} != 0 ]; then
        echo "Retrieved Data in .deviceid is not json compatible, session expired?....logging in again...."
        echo "$DateTime, .deviceid not json compatible, logging in again" >> $FOLDER/melcloudstatus.log
        SESSION=$(login)
        if [ "$McDebug" = On ] ; then echo "DEBUG: Sessionkey after new login is $SESSION"; fi
        if [ "$Pausing" = On ] ; then read -p "4 Press enter to resume ..."; fi
        getData $SESSION
        if [ "$Pausing" = On ] ; then read -p "5 Press enter to resume ..."; fi
         ## Check if data output is fine
        /bin/cat $FOLDER/.deviceid | $JQ -e . >/dev/null 2>&1
        if [ ${PIPESTATUS[1]} != 0 ]; then
                echo "Retrieved Data is still not json compatible, something went wrong...Help...."
                if [ "$Pausing" = On ] ; then read -p "6 Press enter to resume ..."; fi
                exit
        fi
fi


mosquitto_pub -h 192.168.1.166 -t melcloud/chauffage -f $FOLDER/.deviceid
