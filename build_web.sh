#!/bin/bash
echo "Building Flutter web app for production..."
echo "Loading production environment configuration..."

# Read environment variables from .env.production and build dart-define flags
DART_DEFINES=""
while IFS='=' read -r key value; do
  # Skip empty lines and comments
  if [[ -z "$key" ]] || [[ "$key" == \#* ]]; then
    continue
  fi

  # Remove leading/trailing whitespace
  key=$(echo "$key" | xargs)
  value=$(echo "$value" | xargs)

  # Add to dart-define flags
  DART_DEFINES="$DART_DEFINES --dart-define=$key=$value"
done < .env.production

echo "Building app with environment variables..."
flutter build web --release --no-tree-shake-icons $DART_DEFINES

echo ""
echo "Build complete! Files are in build/web"
echo ""
echo "To deploy to Firebase, run: firebase deploy --only hosting"
