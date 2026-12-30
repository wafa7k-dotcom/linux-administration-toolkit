#!/bin/bash
# Extract authentication log entries for one user.
# Usage: sudo ./user_activity.sh   (reading /var/log/auth.log needs root)

# Prompt for username
read -r -p "Enter username: " urname

if [ -z "$urname" ]; then
  echo "Username cannot be empty"
  exit 1
fi

# Check if the user exists
if ! id "$urname" &>/dev/null; then
  echo "Error: User '$urname' does not exist on this system"
  exit 1
fi

if [ ! -r /var/log/auth.log ]; then
  echo "Error: /var/log/auth.log is missing or not readable (try sudo)"
  exit 1
fi

output=~/ActivitiesLog.txt
echo "Extracting logs for user: $urname"

# Collect matching lines first, so an empty result is detected correctly
entries=$(grep -h -w -F -- "$urname" /var/log/auth.log* 2>/dev/null | sort)

if [ -n "$entries" ]; then
  {
    echo "Authentication logs for user $urname"
    echo "$entries"
  } > "$output"
  echo "Success: logs saved in $output."
else
  echo "Fail: no matching log entries found for user $urname."
  exit 1
fi
