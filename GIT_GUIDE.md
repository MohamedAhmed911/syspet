# Git guide (bash + git only)
Rules from the project: one repo per team, one branch per part (senses, face, brain, guard-dog), merge into main with a pull request that ANOTHER member reviews, at least 15 meaningful commits over at least 3 weeks. Never one huge commit at the end, never commit straight to main.

## Setup (team leader, once)
    bash scripts/git_setup.sh
    git remote add origin <repo-url> && git push -u origin --all     # then share the repo with your TA
## Every member
    git clone <repo-url> && cd syspet
    git checkout senses            # your own branch (senses / face / brain / guard-dog)
    # edit a file, test it, then:
    git add -A && git commit -m "senses: read memory from /proc/meminfo"
    git push -u origin senses
    # on GitHub/GitLab: Open Pull Request senses -> main, a teammate reviews and merges
    git checkout main && git pull   # get the merged work
## Good commit messages (one small step each)
senses: first CPU reading | senses: add disk and memory | senses: write CSV header | brain: moving average | brain: trend prediction | guard: new port check | guard: file hash check | face: add happy and tired faces | face: show last 5 alerts | face: SVG chart | docs: thresholds from stress diary | evidence: stress diary of NAME ...
Make each commit when you really finish that step, spread over 3 weeks.
