#!/bin/bash
# Create a timestamped, AES-256 encrypted backup of a folder.
# Usage: ./backup.sh [source_dir] [backup_dir]
# Set BACKUP_EMAIL to also send the encrypted file by email.

SOURCE_DIR="${1:-$HOME/Documents}"
BACKUP_DIR="${2:-$HOME/backup}"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: source folder '$SOURCE_DIR' does not exist."
    exit 1
fi

echo "SOURCE_DIR is: $SOURCE_DIR"
echo "BACKUP_DIR is: $BACKUP_DIR"

mkdir -p "$BACKUP_DIR" || exit 1

if ! tar -czf "$BACKUP_FILE" "$SOURCE_DIR"; then
    echo "Error: could not create the archive."
    exit 1
fi

# gpg asks for a passphrase
if ! gpg --symmetric --cipher-algo AES256 "$BACKUP_FILE"; then
    echo "Error: encryption failed. The unencrypted archive is still at $BACKUP_FILE"
    exit 1
fi

# Keep only the encrypted copy
rm -- "$BACKUP_FILE"

if [ -n "$BACKUP_EMAIL" ]; then
    if command -v mail &>/dev/null; then
        if echo "Encrypted backup attached." | mail -s "Backup File" -A "$BACKUP_FILE.gpg" "$BACKUP_EMAIL"; then
            echo "Backup email handed to the mail system."
        else
            echo "Email not sent: 'mail' reported an error."
        fi
    else
        echo "Email not sent: 'mail' command not found."
    fi
fi

echo "Encrypted backup saved: $BACKUP_FILE.gpg"
