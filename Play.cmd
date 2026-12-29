@echo off
cd /d "%~dp0"
python Story.py --anime
if errorlevel 1 pause
