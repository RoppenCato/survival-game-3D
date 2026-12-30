#!/bin/sh
# The longer tests, those that look for trouble (odd orders, winter, sea, rites, saves, menus), three at a time; a line for each, and every fault:
#   (while Robin plays something on the same computer:  N=2 W=480 H=270 nice -n 10 sh tools/qaall.sh ...)
#   SLOW=2 gives each twice its time, when several work on the computer.
#   sh tools/qaall.sh C:/folder [three words of the lines below, to run only those that hold them]
here=$(cd "$(dirname "$0")" && pwd); out=$1; shift; mkdir -p "$out"; export here out
one() { set -- $1; b=$1; p=$2; t=$3; shift 3; g="$*"; n=$b-$(echo "$p" | cut -c1-24 | tr ',' '_')$(echo "$g" | sed -n 's/.*place=\([a-z]*\).*/-\1/p'); mkdir -p "$out/$n"
  [ "$p" = . ] && o= || o="only=$p"; L=2000 T=$((t * ${SLOW:-1} + 20)) sh "$here/run.sh" $g bot=$b $o out="$out/$n" most=$((t * ${SLOW:-1})) > "$out/$n.txt" 2>&1
  r=$(grep -a '^BOT' "$out/$n.txt" | tail -1); echo "$b $p: ${r:-did not come to its end}"; grep -a '!!\|SCRIPT ERROR' "$out/$n.txt" | cut -c1-260 | head -12; }
if [ "$1" = --one ]; then one "$2"; exit; fi
grep -E "${1:-.}" <<'L' | tr '\n' '\0' | xargs -0 -P ${N:-3} -n 1 sh "$here/qaall.sh" "$out" --one
qa_whole . 420
qa_chain load,hours,fall,order 260
qa_winter load,under,boat,ship 200
qa_winter spring,carried,heaps,arrows 200
qa_winter fall,pier,launch,stranded 200
qa_sea quit,drift,struck,end 200
qa_sea fallen,old,aground 200
qa_rite fall,sleep,away,struck 200
qa_rite all,poor,year 200
qa_rite load,load_after 200
qa_rite beasts 420
qa_scene village 200 beat=even
qa_scene village 200 beat=uneven seed=2
qa_scene own,brief 200 beat=even
qa_scene own,brief 200 beat=uneven beast=wolf season=winter seed=5
qa_scene goon,mash 200
qa_scene pause,wolves 200
qa_scene places 300
qa_scene twice 300 beat=uneven
qa_scene saved 200
rite_look rules 200
qa_mid panels,types,aboard,bed 200
qa_mid cave,wolves,swim,lights,close 200
cave_beasts . 160
heard cavern,critters 200
qa_round cave,cave_heap,cave_fall,cave_load 240
qa_round village,boat,build,panels 240
qa_round beasts,heaps,days,fire 240
qa_round talk,seasons,loads 240
qa_odd reload,struck,poured,graves,saved,spit,beside 240
qa_odd supper,held,full,rite,lessons,endkeys 240
qa_odd cast,make,apart,won,bear,hearth,tables 240
qa_ch1 load,struck,words,full 200
qa_build . 200
yard_test . 200
build_odd . 170
yard_play . 200 ground=build
yard_house small,two,ell,uneven 260 ground=build
yard_house hall,turf,rock,pier,pond 260 ground=build
playb arnor 160
playb house 160
playb row 160
ui_test hud,bag,chest,shop,wrong 160
ui_test map,mini,book,menu,title,build 160
vitals_look . 110
camp_test camp,after 160
camp_test house,old 100
ui_begin . 120
saved all 120
glow_test . 100
trade_test . 260
world . 200
fight_test blows,parry,bow 200
fight_test boar,pack 260
fight_test still 300
fight_test men 300
fight_test bear 200
fight_test crash 200
fight_test points 320
draw_test ways 200
draw_test things,bows,ground,shot,leap,near 260
two_haul rules 160
two_haul still 120
two_haul through 230
arms_test shields,throws,leaps 200
arms_test ripe,cross,all 200
spin . 90
gifts_test all 90
runes_test rules,combat,utility,gathering 300
runes_test odd,places 500
runes_afield . 200 ground=raid place=skarvik hour=12 crew=3
runes_afield boat 90
runes_cairn cairn,again 300
runes_saves . 90
runes_board . 90
tasks_test deal,whole,altar,arnor,drawn 140
lore_words . 160
feats_test . 160
book_test . 120
book_test pages,links,fog,none 120 water=south
playb paint 160
playb feel 160
play_cooking . 160
play_arena . 160
waters . 480
pace_test . 100
follow . 100
lakes . 100
eye_moves chop,up,back 160
shield_moves gaits,work 160
footing . 200
raid_town gate,low 200 ground=raid place=torgnes hour=0.5 crew=6
raid_town dog 100 ground=raid place=alderholt hour=0.5
raid_town horn,fire 240 ground=raid place=havrestad hour=13 crew=4
raid_town church,hill 300 ground=raid place=kirkholm hour=13
raid_town tower,jarl,streets,two 400 ground=raid place=vesterborg hour=13 crew=6
raid_town line,breaks 260 ground=raid place=vesterborg hour=13
raid_melee fight 250 ground=raid place=torgnes hour=13 crew=0
raid_melee signs 120 ground=raid place=torgnes hour=13 crew=6
raid_town purse 100 ground=raid place=skarvik hour=0.5
raid_crew . 260 ground=raid place=skarvik hour=17 crew=5
raid_rope . 170 chapter=2
sides_test . 170
numbers_test light,heavy,open,sweep,shield,arrow,fire,others,choice,fight 150
numbers_test trolls 120
numbers_raid . 150 ground=raid place=skarvik hour=17 crew=5
raid_glide . 60 ground=raid place=vesterborg hour=13 crew=0
raid_over . 300 ground=raid place=vesterborg hour=0.5
raid_water . 200 ground=raid place=vesterborg hour=0.5
raid_loose . 200 chapter=2 water=south
raid_alone . 300 chapter=2 water=south
walls . 560 water=south stairs=5
raid_half . 300 chapter=2
raid_saved . 160 chapter=2 place=vesterborg
raid_saved . 160 chapter=2 place=kirkholm
gates_test . 260 ground=raid place=vesterborg
report_odd . 120 nowords=1
raid_start . 160
L
