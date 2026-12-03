@echo off
rem Serves the web version on this computer only. Close this window to stop it.
rem Keep the port the same: the browser stores your data per address.
cd /d "%~dp0"
if not exist "build\web\index.html" (
  echo Building the web version, this takes a few minutes...
  call C:\srclutterinlutter build web --release --no-web-resources-cdn --no-wasm-dry-run
)
start "" /min cmd /c "ping -n 3 127.0.0.1 >nul & start http://localhost:8123"
python -m http.server 8123 --bind 127.0.0.1 --directory build\web
pause
