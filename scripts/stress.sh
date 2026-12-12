#!/usr/bin/env bash
# Stress diary helper. Usage:  scripts/stress.sh cpu|disk|mem|scare [seconds]
# It runs ONE experiment, cleans up, and saves commands + times + matching history lines in evidence/stress-diary/
# You still must: take a screenshot of the pet changing mood (username@hostname visible) and put it in the same folder.
set -u
EXP=${1:-}; SECS=${2:-120}
OUT="evidence/stress-diary"; mkdir -p "$OUT"
FILE="$OUT/$(whoami)-$EXP-$(date +%Y%m%d-%H%M%S).md"
PIDS=()
cleanup() { for p in "${PIDS[@]:-}"; do kill "$p" 2>/dev/null; done; rm -f big.tmp; }
trap cleanup EXIT INT TERM

case "$EXP" in
  cpu)   CMD="yes > /dev/null &   (one per CPU core, for $SECS s, then kill)"
         for _ in $(seq "$(nproc)"); do yes > /dev/null & PIDS+=($!); done; sleep "$SECS" ;;
  disk)  SIZE=${3:-1G}; CMD="fallocate -l $SIZE big.tmp ; sleep $SECS ; rm big.tmp"
         fallocate -l "$SIZE" big.tmp || { echo "fallocate failed"; exit 1; }; sleep "$SECS" ;;
  mem)   MB=$(awk '/MemTotal/{printf "%d", $2/1024*0.5}' /proc/meminfo)
         CMD="python3: allocate ${MB} MB (50% of RAM) for $SECS s"
         python3 -c "import time; b=b'x'*($MB*1024*1024); time.sleep($SECS)" & PIDS+=($!); wait $! ;;
  scare) CMD="python3 -m http.server 4444 (a NEW listening port, the guard dog should notice) for $SECS s"
         python3 -m http.server 4444 >/dev/null 2>&1 & PIDS+=($!); sleep "$SECS" ;;
  *) echo "usage: $0 cpu|disk|mem|scare [seconds]"; exit 1 ;;
esac
END=$(date +%s); START=$((END-SECS))
hist() { cat data/history.csv 2>/dev/null; }
{
  echo "# Stress experiment: $EXP"
  echo "- User/host: $(whoami)@$(hostname)"
  echo "- Command: \`$CMD\`"
  echo "- Start: $(date -d @$START '+%F %T')   End: $(date -d @$END '+%F %T')"
  echo; echo "## Matching history lines (ts,cpu,mem,disk,load,temp,zombies,mood)"; echo '```'
  hist | awk -F, -v s="$((START-30))" -v e="$((END+30))" 'NR==1 || ($1>=s && $1<=e)'; echo '```'
  echo; echo "## Screenshot"; echo "(add the file name here: ![mood change](${EXP}.png))"
  echo; echo "## What I saw and the threshold I choose"; echo "(write it in YOUR words)"
} > "$FILE"
echo "Saved $FILE - now add your screenshot and notes."
