#!/bin/bash
# Run ONCE by the team leader, then push to GitHub/GitLab and share with the TA.
cd "$(dirname "$0")/.."
git init -b main
printf 'data/\nweb/data\n' > .gitignore
git add -A && git commit -m "Initial skeleton: project layout and docs"
for b in senses face brain guard-dog; do git branch $b; done
git branch
echo "Next: git remote add origin <your-repo-url> && git push -u origin --all"
