@echo off
cd /d "%~dp0server"
uv run fastapi dev dev_server.py
pause
