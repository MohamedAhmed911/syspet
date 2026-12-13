#!/bin/bash
# SysPet FIX - put this file inside the syspet folder and run:   bash fix.sh
# Use it INSTEAD of run.sh. It changes NO other file. It fixes the "always scared" problem
# (the guard dog was reporting its own ps command) so the face changes with the mood again.
#   bash fix.sh          start SysPet (old history is deleted)
#   bash fix.sh demo     start SysPet and show the faces changing by itself (about 2 minutes)
#   bash fix.sh keep     start SysPet and keep the old history
cd "$(dirname "$0")"
set -a; . ./config.env; set +a
export DATA="$PWD/data"
[ "$1" = keep ] || rm -rf "$DATA"     # old history is full of fake "scared" lines
mkdir -p "$DATA"

# ---- the fixed guard dog (written to data/guard_fixed.sh) ----
cat > "$DATA/guard_fixed.sh" <<'GUARDEOF'
#!/bin/bash
# GUARD DOG: new listening ports, changed files, failed logins, unknown high-CPU process
DATA=${DATA:-/data}; WATCH=${WATCH_FILES:-/etc/hosts /etc/passwd $DATA/canary.txt}
ALLOW=${CPU_ALLOW:-"bash sleep yes ps awk sort grep sed cut paste tail head df ss date cat nproc"}; MINAGE=${MIN_AGE:-15}; lastbad=""; AUTH=${AUTH_LOG:-/var/log/auth.log}
mkdir -p "$DATA"
[ -f "$DATA/canary.txt" ] || echo "do not touch" > "$DATA/canary.txt"   # test file for the demo
ports(){ ss -tuln 2>/dev/null | awk 'NR>1{print $5}' | sort -u; }
ports > "$DATA/ports.base"; sha256sum $WATCH 2>/dev/null > "$DATA/hash.base"
fails0=$(grep -c "Failed password" "$AUTH" 2>/dev/null || echo 0)
flag(){ echo "$(date +%s)|$1" > "$DATA/guard.flag"; echo "$(date '+%F %T')|guard|$1" >> "$DATA/alerts.log"; echo "ALERT: $1"; }
while true; do
  sleep "${GUARD_EVERY:-10}"
  new=$(comm -13 "$DATA/ports.base" <(ports)); if [ -n "$new" ]; then flag "new listening port: $(echo $new)"; ports > "$DATA/ports.base"; fi
  if ! sha256sum -c --quiet "$DATA/hash.base" >/dev/null 2>&1; then flag "watched file changed"; sha256sum $WATCH > "$DATA/hash.base"; fi
  f=$(grep -c "Failed password" "$AUTH" 2>/dev/null || echo 0)
  if [ "$f" -gt "$fails0" ]; then flag "$((f-fails0)) failed login(s)"; fails0=$f; fi
  # only processes running for at least MINAGE seconds count: our own short-lived tools (ps, awk...) show a fake 100% CPU
  bad=$(ps -eo comm,pcpu,etimes --sort=-pcpu | awk -v a=" $ALLOW " -v m="$MINAGE" 'NR>1&&$2>80&&$3>=m&&index(a," "$1" ")==0{print $1; exit}')
  if [ -n "$bad" ]; then
    if [ "$bad" != "$lastbad" ]; then flag "unknown process using >80% CPU: $bad"; else echo "$(date +%s)|unknown process using >80% CPU: $bad" > "$DATA/guard.flag"; fi
    lastbad=$bad
  else lastbad=""; fi
done
GUARDEOF

pids=()
bash collector/collect.sh & pids+=($!)
bash brain/brain.sh >/dev/null & pids+=($!)
bash "$DATA/guard_fixed.sh" >> "$DATA/guard.log" 2>&1 & pids+=($!)

if [ "$1" = demo ]; then
  (
    sleep 10; echo "[demo] 1/3 CPU stress for 30 s  -> the face should become TIRED (-_-)z"
    for i in $(seq "$(nproc)"); do timeout 30 yes > /dev/null & done; wait
    sleep 10; echo "[demo] 2/3 a watched file changes -> the face should become SCARED (O_O)!"
    echo "intruder $(date +%s)" >> "$DATA/canary.txt"
    sleep 65; echo "[demo] 3/3 done. Leave the machine idle for 1 minute -> SLEEPING (u_u)"
  ) & pids+=($!)
fi

trap 'echo; echo "stopping..."; kill "${pids[@]}" 2>/dev/null; exit 0' INT TERM
echo "SysPet (fixed) is running. Open this file in your browser:  file://$PWD/web/index.html   (Ctrl+C to stop)"
xdg-open "$PWD/web/index.html" >/dev/null 2>&1 || true
wait
