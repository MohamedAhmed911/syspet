#!/bin/bash
# SENSES: reads /proc, writes history.csv, status.json and alerts.log
DATA=${DATA:-/data}; N=${INTERVAL:-5}
TIRED=${TIRED_CPU:-70}        # tired if CPU % >= this
HUNGRY=${HUNGRY_DISK:-90}     # hungry if disk used % >= this
FEVER=${FEVER_TEMP:-80}       # feverish if temp (C) >= this
MAXZ=${MAX_ZOMBIES:-5}        # extra metric: zombie processes (used when no temp sensor)
SLEEPCPU=${SLEEP_CPU:-3}; SLEEPN=${SLEEP_N:-12}   # sleeping: cpu<3% for 12 samples
H=$DATA/history.csv
mkdir -p "$DATA"
[ -f "$H" ] || echo "ts,cpu,mem,disk,load,temp,zombies,mood" > "$H"
cpu_sample(){ read -r _ a b c d e f g h _ < /proc/stat; echo "$((a+b+c+d+e+f+g+h)) $((d+e))"; }
read -r t0 i0 < <(cpu_sample)
quiet=0; last=""
while true; do
  sleep "$N"
  read -r t1 i1 < <(cpu_sample)
  dt=$((t1-t0)); di=$((i1-i0)); t0=$t1; i0=$i1
  cpu=0; [ "$dt" -gt 0 ] && cpu=$(( 100*(dt-di)/dt ))
  mem=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d",100*(t-a)/t}' /proc/meminfo)
  disk=$(df / | awk 'NR==2{gsub("%","",$5);print $5}')
  load=$(cut -d' ' -f1 /proc/loadavg)
  temp=0; [ -r /sys/class/thermal/thermal_zone0/temp ] && temp=$(( $(cat /sys/class/thermal/thermal_zone0/temp)/1000 ))
  zom=$(ps -eo stat | grep -c '^Z')
  highload=$(awk -v l="$load" -v c="$(nproc)" 'BEGIN{print (l>c*1.5)?1:0}')
  [ "$cpu" -lt "$SLEEPCPU" ] && quiet=$((quiet+1)) || quiet=0
  now=$(date +%s); scared=""
  if [ -f "$DATA/guard.flag" ]; then
    IFS='|' read -r gts greason < "$DATA/guard.flag"
    [ $((now-gts)) -lt 60 ] && scared=$greason
  fi
  worry=""; [ -f "$DATA/prediction.txt" ] && IFS='|' read -r pk preason < "$DATA/prediction.txt" && [ "$pk" = WORRY ] && worry=$preason
  # priority: scared > feverish > hungry > tired > worried > sleeping > happy
  if   [ -n "$scared" ]; then mood=scared;   why="$scared"
  elif [ "$temp" -ge "$FEVER" ] || [ "$zom" -ge "$MAXZ" ]; then mood=feverish; why="temp=${temp}C zombies=$zom"
  elif [ "$disk" -ge "$HUNGRY" ]; then mood=hungry; why="disk ${disk}% full"
  elif [ "$cpu" -ge "$TIRED" ] || [ "$highload" = 1 ]; then mood=tired; why="cpu=${cpu}% load=$load"
  elif [ -n "$worry" ]; then mood=worried; why="$worry"
  elif [ "$quiet" -ge "$SLEEPN" ]; then mood=sleeping; why="idle for $((quiet*N))s"
  else mood=happy; why="all below warning levels"; fi
  echo "$now,$cpu,$mem,$disk,$load,$temp,$zom,$mood" >> "$H"
  printf '{"ts":%s,"cpu":%s,"mem":%s,"disk":%s,"load":%s,"temp":%s,"zombies":%s,"mood":"%s","why":"%s"}\n' \
    "$now" "$cpu" "$mem" "$disk" "$load" "$temp" "$zom" "$mood" "$why" > "$DATA/status.tmp" && mv "$DATA/status.tmp" "$DATA/status.json"
  if [ "$mood" != "$last" ]; then
    case $mood in happy|sleeping) ;; *) echo "$(date '+%F %T')|$mood|$why" >> "$DATA/alerts.log";; esac
    last=$mood
  fi
done
