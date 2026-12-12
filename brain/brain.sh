#!/bin/bash
# BRAIN: linear trend (least squares) on last 40 CPU samples -> predicts CPU in 30 min
DATA=${DATA:-/data}; N=${INTERVAL:-5}; TIRED=${TIRED_CPU:-70}
H=$DATA/history.csv
while true; do
  sleep "${BRAIN_EVERY:-15}"
  [ -f "$H" ] || continue
  tail -n 40 "$H" | grep -v '^ts' | awk -F, -v N="$N" -v T="$TIRED" '
    {x=NR-1; y=$2; n++; sx+=x; sy+=y; sxy+=x*y; sxx+=x*x}
    END{
      if(n<5){print "OK|not enough data yet"; exit}
      d=n*sxx-sx*sx; b=(d==0)?0:(n*sxy-sx*sy)/d; a=(sy-b*sx)/n
      steps=1800/N; p=a+b*(n-1+steps); if(p<0)p=0; if(p>100)p=100
      if(p>=T) printf "WORRY|trend %+.2f%%/sample, CPU may reach %d%% in 30 min\n", b, p
      else     printf "OK|trend %+.2f%%/sample, CPU should be about %d%% in 30 min\n", b, p
    }' > "$DATA/prediction.tmp" && mv "$DATA/prediction.tmp" "$DATA/prediction.txt"
  cat "$DATA/prediction.txt"
done
