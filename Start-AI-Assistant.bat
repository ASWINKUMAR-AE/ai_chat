@echo off
title DeskDive + Ollama Local AI Assistant (F:\ Only)
if not exist "F:\AI-Workspace\Scripts\Start-AI-Assistant.ps1" (
    echo [ERROR] F:\AI-Workspace not found. Please ensure drive F: is connected.
    pause
    exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "F:\AI-Workspace\Scripts\Start-AI-Assistant.ps1"
if errorlevel 1 (
    echo.
    echo [ERROR] Startup failed. Review messages above.
    pause
)
