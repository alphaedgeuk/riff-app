@echo off
echo Building Flutter web app for production...
echo Copying production environment configuration...

REM Copy production environment file to .env for build
copy /Y .env.production .env

echo Building app...
flutter build web --release --no-tree-shake-icons

echo.
echo Build complete! Files are in build\web
echo.
echo To deploy to Firebase, run: firebase deploy --only hosting
