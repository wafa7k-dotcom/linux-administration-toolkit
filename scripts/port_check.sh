#!/bin/bash
# Check whether a local port is listening, using netstat or ss.
# Usage: ./port_check.sh <port_number>

#Validate user input format:

if [ $# -ne 1 ]; then
    echo "Usage: $0 <port_number>"
    exit 1
fi

#Validate user input if an integer or not and check the range:

if [[ ! $1 =~ ^[0-9]+$ ]] || [ "$1" -lt 1 ] || [ "$1" -gt 65535 ]; then
    echo "Error: Please enter a valid port number between 1 and 65535."
    exit 1
fi

#check if a given port is open or closed using either netstat or ss
port=$1
 # Check if netstat is available, if yes check port
if command -v netstat &>/dev/null; then
     if netstat -tuln | grep -q ":$port "; then
         echo "Port $port is OPEN."
     else
         echo "Port $port is CLOSED."
     fi
#if netstat not availabe, check ss if available check port 
elif command -v ss &>/dev/null; then
     if ss -tuln | grep -q ":$port "; then
         echo "Port $port is OPEN."
     else
         echo "Port $port is CLOSED."
     fi
else
     echo "Error: Neither netstat nor ss command is available."
     exit 1
fi

