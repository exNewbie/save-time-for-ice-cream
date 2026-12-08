#!/bin/bash
ALLOWED_LOCATIONS=("192.168.24.1" "192.168.26.1")

# Loop through ALLOWED_LOCATIONS and check if we can reach at least one of them.
# We're only ever on one network at a time, so a single successful ping is enough.
reachable=false
for location in "${ALLOWED_LOCATIONS[@]}"; do
    if ping -c 5 "$location" &> /dev/null; then
        echo "Ping to $location succeeded."
        reachable=true
        break
    else
        echo "Ping to $location failed."
    fi
done

if [ "$reachable" = false ]; then
    echo "None of the allowed locations are reachable. Exiting."
    exit 1
fi

# Check if minutes argument is provided
if [ $# -eq 1 ] && [[ $1 =~ ^[0-9]+$ ]]; then
    minutes=$1
    echo "Running for $minutes minutes..."
    end_time=$(($(date +%s) + minutes * 60))
    
    while [ $(date +%s) -lt $end_time ]; do
        echo -n "."
        ./keep-computer-active
        sleep 60
    done
    
    echo ""
    echo "Time limit of $minutes minutes reached. Exiting."
    exit 0
else
    # Original infinite loop behavior
    while [ true ]; do
        echo -n "."
        uv run keep-computer-active.py
        sleep 60
    done
fi
