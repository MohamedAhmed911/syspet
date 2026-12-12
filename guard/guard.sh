#!/bin/bash
# GUARD DOG: new listening ports, changed files, failed logins, unknown high-CPU process
DATA=${DATA:-/data}; WATCH=${WATCH_FILES:-/etc/hosts /etc/passwd}
ALLOW=${CPU_ALLOW:-"bash sleep yes python3"}; AUTH=${AUTH_LOG:-/var/log/auth.log}
mkdir -p "$DATA"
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
  bad=$(ps -eo comm,pcpu --sort=-pcpu | awk -v a=" $ALLOW " 'NR>1&&$2>80&&index(a," "$1" ")==0{print $1; exit}')
  [ -n "$bad" ] && flag "unknown process using >80% CPU: $bad"
done
