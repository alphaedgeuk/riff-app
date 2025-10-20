#!/bin/bash
# Helper script to read .env file and generate --dart-define flags

if [ ! -f "$1" ]; then
  echo "Error: Environment file $1 not found"
  exit 1
fi

# Read the .env file and generate --dart-define flags
while IFS='=' read -r key value; do
  # Skip empty lines and comments
  if [[ -z "$key" ]] || [[ "$key" == \#* ]]; then
    continue
  fi

  # Remove leading/trailing whitespace
  key=$(echo "$key" | xargs)
  value=$(echo "$value" | xargs)

  # Output the --dart-define flag
  echo "--dart-define=$key=$value"
done < "$1"
