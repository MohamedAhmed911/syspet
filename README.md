# SysPet - Khufu the Camel (CHANGE the name + faces to YOUR creature, register it with your TA)
Your computer has feelings: the pet's mood comes from real metrics read from /proc.

## Run (bash + git only)
    bash run.sh            # then open http://localhost:8080   (Ctrl+C stops everything)
Needs: bash, python3 (only to serve the page), and on Ubuntu/WSL/VM: ss, ps, df (already installed). Change settings in `config.env`.
Only bash and git are used (python3 just serves the page).
Git help: see GIT_GUIDE.md.

## Team (write real names)
| Part | Owner | Branch | Folder |
|---|---|---|---|
| Senses | NAME | senses | collector/ |
| Face + skeleton | NAME | face | web/, run.sh, config.env, README |
| Brain | NAME | brain | brain/ |
| Guard dog | NAME | guard-dog | guard/ |
Faces drawn by: NAME (happy, tired), NAME (hungry, feverish), NAME (scared, worried, sleeping). Edit them in the `M` table in web/index.html.

## How it fits
collector -> history.csv + status.json -> web page. brain reads history.csv -> prediction.txt. guard writes guard.flag + alerts.log. The collector reads both and picks the mood (scared > feverish > hungry > tired > worried > sleeping > happy).

## Make the pet change mood (demo)
Tired: `scripts/stress.sh cpu 120` | Hungry: `scripts/stress.sh disk 120 5G` or lower HUNGRY_DISK | Scared: `scripts/stress.sh scare 90` or `echo x >> /etc/hosts` | Worried: CPU stress ~2 min | Sleeping: idle 1 min.
Settings (INTERVAL, TIRED_CPU, HUNGRY_DISK, FEVER_TEMP, MAX_ZOMBIES...) are in config.env.

## Security (guard dog)
Checks: new listening ports, changed files (sha256sum of /etc/hosts and /etc/passwd), failed logins (/var/log/auth.log), unknown process above 80% CPU. The guard learns what is normal when it starts, so start it before you test.
## Known limits
Use Ubuntu, WSL or a VM. The brain is a straight-line trend: it misses sudden spikes. The guard's failed-login check needs /var/log/auth.log mounted.
