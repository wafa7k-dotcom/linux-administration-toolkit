#!/bin/bash
# List the processes using the most memory for a given user.
# Usage: ./top_processes.sh <username> [number_of_processes]

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
  echo "Please enter a username as an argument."
  echo "Usage: $0 <username> [number_of_processes]"
  exit 1
fi

USERNAME=$1
PROCESS_COUNT=${2:-5}

# Check if the user exists on the system
if ! id -u "$USERNAME" &>/dev/null; then
  echo "User '$USERNAME' does not exist. Please check the username."
  exit 2
fi

if ! [[ "$PROCESS_COUNT" =~ ^[0-9]+$ ]]; then
  echo "Error: the number of processes must be an integer"
  exit 3
fi

echo "Top $PROCESS_COUNT memory-consuming processes for the user '$USERNAME':"
# No -e here: it would select every user's processes
ps -u "$USERNAME" -o pid,comm,%mem --sort=-%mem | head -n $((PROCESS_COUNT + 1))
