#!/bin/sh
# The villages, towns and castles from the same places each time, to judge a change by:  sh tools/looks.sh home|city|castle|country|raids|north C:/folder [hour] [arguments of the game]
cd "$(dirname "$0")/.." || exit 1
S=$1; O=$2; H=${3:-11}; shift 2; [ $# -gt 0 ] && shift; mkdir -p "$O"
case $S in
home) A="water=home"; V="bryn_in:up,352,140,2:384,100,2;bryn_over:up,330,150,22:385,95,2;bryn_yard:up,378,118,1.8:372,76,3;dagny_over:up,470,186,20:500,128,2;dagny_street:up,482,140,1.8:512,132,2.6;torst:up,672,150,6:712,100,3;salt_over:up,20,-400,18:55,-446,2;salt_in:up,52,-420,1.8:40,-448,3;tang:up,868,708,5:855,680,2";;
city) A="water=south"; V="sea:up,0,470,10:4,180,20;quay:up,-40,374,1.9:10,362,5;gate:up,0,376,1.9:0,340,6;undergate:up,2,322,1.9:4,296,4;market:up,-16,302,2.2:14,286,3;great:up,-30,258,1.9:-50,240,4;great2:up,40,204,1.9:56,180,4;cloth:up,0,170,2:24,158,4;upper:up,86,176,1.9:88,148,4;roofs:up,60,300,34:-20,200,6;over:up,120,380,70:0,190,10";;
castle) A="water=south"; V="from_town:up,20,112,2:10,40,16;gate:up,58,44,1.9:30,42,8;yard:up,24,50,1.9:4,22,8;hall:up,4,66,2:4,30,7;keep:up,-6,46,2:14,20,10;over:up,70,110,60:4,40,8;west:up,-70,150,30:0,40,12;far:up,-250,300,25:0,60,40";;
country) A="water=south"; V="hum_over:up,-300,290,20:-330,236,2;hum_in:up,-302,240,1.8:-335,236,3;eple_over:up,330,292,20:304,240,2;eple_in:up,322,244,1.8:290,240,3;sild:up,-240,226,6:-256,190,3;tarw:up,212,230,6:228,192,3";;
raids) A="water=south"; V="vest_over:$(python tools/world/spot.py south Vesterborg 0 70 34):$(python tools/world/spot.py south Vesterborg 0 0 2);vest_in:$(python tools/world/spot.py south Vesterborg 0 22 1.9):$(python tools/world/spot.py south Vesterborg 0 -10 4);havre_over:up,800,-190,22:800,-245,2;havre_in:up,812,-222,1.9:796,-250,3;skarvik:up,-540,-478,14:-562,-520,2;alder:up,-770,420,14:-806,378,2;kirk:up,770,520,14:738,494,3;torg:up,500,-80,14:466,-106,3";;
north) A="water=north"; V="skug_over:$(python tools/world/spot.py north 0 0 70 30):$(python tools/world/spot.py north 0 0 0 3);skug_in:$(python tools/world/spot.py north 0 0 24 2):$(python tools/world/spot.py north 0 0 0 3)";;
esac
AT=$(echo "$V" | tr ';' '\n' | sed "s/^\([a-z0-9_]*\):/\1:$H:/" | tr '\n' ';' | sed 's/;$//')
W=${W:-3440} H=${HH:-1440} T=${T:-280} L=600 sh tools/run.sh $A bot=eyes out="$O" at="$AT" most=${MOST:-260} "$@"
