@echo off
cd /d "%~dp0server"
uv run fastapi dev app/main.py
pause
