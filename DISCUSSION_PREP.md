# Discussion prep (25 min). Everyone must be able to explain EVERY line below.
Demo: `bash run.sh`, open :8080, `scripts/stress.sh cpu 120` -> tired, `scripts/stress.sh scare 90` -> scared.
Live change: new mood = one `elif` in collector/collect.sh + one entry in `M` in web/index.html. Log interval = INTERVAL in config.env (restart run.sh). New alert = new check in guard.sh calling `flag "text"`. Sleep after midnight = `elif [ "$(date +%H)" -lt 6 ]; then mood=sleeping` in the mood chain.
Explain-a-line:
- `read -r _ a b c d e f g h _ < /proc/stat` reads CPU time counters; cpu% = 100*(total delta - idle delta)/total delta.
- `awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{...100*(t-a)/t}'` memory used %.
- `df / | awk 'NR==2{gsub("%","",$5);print $5}'` disk used %.
- `printf ... > status.tmp && mv status.tmp status.json` atomic write: the page never reads half a file.
- `[ "$mood" != "$last" ]` alert only when the mood changes (no spam).
- brain: slope b=(n*Sxy-Sx*Sy)/(n*Sxx-Sx^2); prediction = a + b*(n-1+1800/N).
- guard: `comm -13 old new` = lines only in new = new listening ports; `sha256sum -c` detects changed files.
- run.sh: starts the web server first, then collector, brain, guard; `trap` stops them all on Ctrl+C.
Git: one branch per part, >=15 commits over >=3 weeks, pull requests reviewed by another member. Do not commit everything at once.
