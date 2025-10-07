#!/bin/bash
echo "Building Flutter web app for production..."
flutter build web --release --no-tree-shake-icons
echo ""
echo "Build complete! Files are in build/web"
echo ""
echo "To deploy to Firebase, run: firebase deploy --only hosting"
