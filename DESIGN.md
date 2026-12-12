# DESIGN.md (replace with YOUR numbers after the stress diary)
Creature: Khufu the Camel (rename it). Personality: calm, speaks in short sentences (write your own habit).
A. Log: CSV with header `ts,cpu,mem,disk,load,temp,zombies,mood`. ts = unix seconds. CSV because awk -F, and JS split(",") read it directly.
B. Thresholds: tired CPU>=70% or load>1.5x cores; hungry disk>=90% used; feverish temp>=80C; sleeping CPU<3% for 12 samples (60 s); scared = guard event in last 60 s; worried = brain predicts CPU>=70% in 30 min.
C. Personality: (write 2 lines)
D. Extra metric: zombie processes (>=5 -> feverish). Used because a VM has no temperature sensor.
E. Report: SVG line chart (CPU, memory, disk) + table of time spent in each mood, last hour.
Brain: least-squares line through last 40 CPU samples, extended 30 minutes ahead. Fits slow trends; weak against sudden spikes.
