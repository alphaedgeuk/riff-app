@echo off
echo Building Flutter web app for production...
echo Loading production environment configuration...

REM Read environment variables from .env.production and build dart-define flags
setlocal enabledelayedexpansion
set "DART_DEFINES="

for /f "usebackq tokens=1,* delims==" %%a in (".env.production") do (
  REM Skip empty lines and comments
  set "line=%%a"
  if not "!line!"=="" (
    if not "!line:~0,1!"=="#" (
      set "key=%%a"
      set "value=%%b"
      REM Remove leading/trailing whitespace
      for /f "tokens=* delims= " %%x in ("!key!") do set "key=%%x"
      for /f "tokens=* delims= " %%x in ("!value!") do set "value=%%x"
      REM Add to dart-define flags
      set "DART_DEFINES=!DART_DEFINES! --dart-define=!key!=!value!"
    )
  )
)

echo Building app with environment variables...
flutter build web --release --no-tree-shake-icons !DART_DEFINES!

echo.
echo Build complete! Files are in build\web
echo.
echo To deploy to Firebase, run: firebase deploy --only hosting
