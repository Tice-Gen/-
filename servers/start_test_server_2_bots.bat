@echo off
setlocal
set GODOT_EXE=C:\Users\IBM\Desktop\Godot_v4.6.2-stable_win64.exe
for %%I in ("%~dp0..") do set PROJECT_DIR=%%~fI
"%GODOT_EXE%" --headless --path "%PROJECT_DIR%" -- --auto-host=7002 --bots=2
