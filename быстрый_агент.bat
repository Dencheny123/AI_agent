@echo off
cd /d "%~dp0"
cd browser-use
.venv\Scripts\python.exe ./ai_agent_main.py
pause