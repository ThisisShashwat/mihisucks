@echo off
rem Starts the game, the QR code and the phone controllers. Closing the game stops all of it.
rem Needs uv and cloudflared. Another place for Godot:  play.bat "D:\Godot\godot.exe"
cd /d "%~dp0"
set GODOT=%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe
if not "%~1"=="" set GODOT=%~1
uv run phones/server.py "%GODOT%" --fullscreen
