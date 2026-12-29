@echo off
cd /d "%~dp0"
python Anime\Roblox\build.py Frontier.rbxlx
if errorlevel 1 (
  pause
  exit /b 1
)
start "" "%~dp0Frontier.rbxlx"
