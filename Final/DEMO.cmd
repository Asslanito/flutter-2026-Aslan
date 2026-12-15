@echo off
cd /d "%~dp0"
echo 1. Android emulator + Mockoon Desktop
echo 2. Android emulator offline demo
echo 3. USB Android phone + Mockoon Desktop
choice /c 123 /m "Choose a demo"
if errorlevel 3 (set "mode=usb") else if errorlevel 2 (set "mode=fake") else (set "mode=real")
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ".\tool\demo.ps1" -Mode %mode%
pause
