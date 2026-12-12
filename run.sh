#!/bin/bash
# Starts everything: collector, brain, guard dog, web page. Stop with Ctrl+C.
cd "$(dirname "$0")"
set -a; . ./config.env; set +a
export DATA="$PWD/data"; mkdir -p "$DATA"
[ -e web/data ] || ln -s ../data web/data
PORT=${PORT:-8080}; pids=()
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory web >/dev/null 2>&1 & pids+=($!)
sleep 1   # the guard must learn the web port as NORMAL, so the server starts first
bash collector/collect.sh & pids+=($!)
bash brain/brain.sh >/dev/null & pids+=($!)
bash guard/guard.sh >> "$DATA/guard.log" 2>&1 & pids+=($!)
trap 'echo; echo "stopping..."; kill "${pids[@]}" 2>/dev/null; exit 0' INT TERM
echo "SysPet is running. Open http://localhost:$PORT   (Ctrl+C to stop)"
wait
